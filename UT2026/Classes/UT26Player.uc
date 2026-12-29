//==============================================================================
//  Player controller with bunny hopping: a jump pressed in the air within
//  BunnyHopWindow seconds of landing makes you jump again as you land, keeping
//  your horizontal speed (and skipping the stock 90% speed cut when landing
//  from a dodge). No press, or one outside the window, lands as normal.
//
//  Stock jumps only register on the move the key is pressed, and an air press
//  that isn't a double jump just fails, so the press is remembered here
//  instead. The window counts down in move time (ProcessMove's DeltaTime),
//  which the client and the server's replay of its moves share. Landing calls
//  NotifyLanded before Pawn.Landed, mid-physics, so the hop itself happens at
//  the start of the next move, restoring the velocity saved at touchdown.
//
//  Hops never lose speed, and two things can add to it:
//  - Ramp boost: the landing velocity is projected onto the floor (the part
//    into the floor, along HitNormal, removed, as ramps work in Quake). On
//    flat floor that leaves exactly the horizontal velocity. Landing on a
//    slope while moving down it turns part of the fall into speed along the
//    slope; if that horizontal velocity is faster, the hop takes
//    BunnyHopRampBoost (a fraction) of the way to it. Moving up a slope, the
//    projected velocity points up instead: the hop keeps its horizontal speed
//    and BunnyHopRampBoost of that upward speed is added to the jump.
//  - Fall boost: landing faster (3D) than your own legs go (FallBoostMinSpeed,
//    scaled with GroundSpeed for the adrenaline bonus), BunnyHopFallBoost of
//    the fall speed beyond what your own jumps land with on level ground
//    (OwnJumpFallSpeed, plus FallBoostSlack: physics adds gravity a frame at a
//    time, so a landing comes in up to a frame's worth faster than the exact
//    figure, ~12 at 80 fps, which on flat floor grew every double-jump hop)
//    is added along your direction of travel, wherever the
//    fall came from (drops, jump pads, knockback). It's scaled by how much of
//    the landing runs along the floor (the projected speed over the full
//    speed): nothing for a fall straight into it, nearly all for a shallow one.
//
//  Multiple wall dodges: stock allows one dodge per jump (after a dodge,
//  DoubleClickDir stays DCLICK_Active until you walk again, and PlayerInput
//  ignores double-taps meanwhile). With bMultiWallDodge, DoubleClickDir is set
//  to DCLICK_Done after each dodge, as stock does on a dodge landing, so
//  PlayerInput accepts the next double-tap 0.35s later, still in the air; the
//  dodge landing slowdown is still applied (bDodgeLandingPending).
//
//  Wall dodge speed: a dodge sets your speed in its direction to the dodge's
//  (DodgeSpeedFactor * GroundSpeed) and keeps all of it across (xPawn.PerformDodge),
//  so a side wall dodge while running along the wall stacks the two: 850 along
//  it comes out at about 1076, and bunny hopping keeps that. Without
//  bWallDodgeSpeed, a wall dodge's horizontal speed is cut back, its new
//  direction kept, to the faster of what you had going in and the dodge's own.
//  "Going in" is your fastest in the air over the last WallDodgeInWindow:
//  flying into the wall stops the part of your speed aimed at it before you
//  dodge off it, so your speed that instant is too low.
//
//  bNoCombos (adrenaline speed mode): combo requests are ignored, so entering a
//  combo sequence at full adrenaline doesn't flash the combo's name, and there's
//  no "Adrenaline!" announcement at 100. (Combo actors themselves are blocked by
//  UT2026Mutator for everyone.)
//
//  Team-coloured kill feed: in team games, the names in each kill feed line
//  (any xDeathMessage, or a subclass such as another mod's) are coloured red or
//  blue by team (ColourKillFeedLine), by inline colour codes put into the line
//  just added to the HUD's chat area. Done here, after the message has made its
//  line, so it works with whatever death message class the game uses.
//==============================================================================

class UT26Player extends xPlayer;

var float BunnyHopWindow;	// seconds; 0 disables. Set by UT2026Mutator.
var float BunnyHopRampBoost;	// fraction of a slope landing's speed gain applied on a hop
var float BunnyHopFallBoost;	// fraction of a drop's fall speed added on a hop
var float FallBoostMinSpeed;	// landing speed (3D, at stock ground speed) the fall boost needs
var float FallBoostSlack;	// fall speed past your own jumps' that still counts as theirs
var bool bMultiWallDodge;	// any number of wall dodges before landing
var bool bWallDodgeSpeed;	// wall dodges stack the dodge's speed on yours (stock); off caps it
var float WallDodgeInSpeed;	// fastest horizontal speed in the air lately, for the cap
var float WallDodgeInTime;	// when it was
var float WallDodgeInWindow;	// how far back it looks, seconds
var float BunnyHopTimeLeft;	// remaining window for a buffered air jump press
var bool bBunnyHopPending;	// landed with a buffered press; hop on the next move
var vector BunnyHopVelocity;	// horizontal velocity at touchdown; Z is extra jump speed
var bool bDodgeLandingPending;	// dodged this flight, but DoubleClickDir was reset for more wall dodges
var bool bNoCombos;		// server-side; set by UT2026Mutator
var float MaxAdrenaline;	// AdrenalineMax, for the owning client's HUD bar (AdrenalineMax isn't replicated); 0 for stock
var color TeamNameColor[2];  // kill feed names, red and blue team
var bool bKeepTeleportPitch;    // set by UT2026Mutator (bKeepTeleportAim)
var rotator LastViewRotation;   // the view as of this frame's start, for ClientSetRotation
var float LastTeleportTime;     // when a teleporter last set the view here
var float TeleportCorrectTime;  // the server's call for the same teleport comes within this

replication
{
    // the owning client predicts its own movement, so it needs the settings too
    reliable if ( bNetOwner && Role == ROLE_Authority )
        BunnyHopWindow, BunnyHopRampBoost, BunnyHopFallBoost, bMultiWallDodge, bWallDodgeSpeed, MaxAdrenaline,
        bKeepTeleportPitch;
}

// the client's copy of the adrenaline cap, which its HUD fills the bar against
event PlayerTick(float DeltaTime)
{
    LastViewRotation = Rotation;
    if ( MaxAdrenaline > 0 && AdrenalineMax != MaxAdrenaline )
        AdrenalineMax = MaxAdrenaline;
    Super.PlayerTick(DeltaTime);
}

// Teleporters keep your up and down aim (bKeepTeleportPitch); the turn to
// face out of the destination, your left and right offset kept, is stock's.
// Teleporter.Accept builds the new rotation from the pawn's, level whenever
// it walks or falls, sets the view to it (SetViewRotation), then calls
// ClientSetRotation: here on the client's own copy of the teleporter (static
// map actors run their own touches), and again when the server's call
// arrives. A call that only levels you, standing at a teleporter or within
// TeleportCorrectTime of the last, gets the pitch you had at the start of the
// frame back.
function ClientSetRotation(rotator NewRotation)
{
    if ( bKeepTeleportPitch && Pawn != None && NewRotation.Pitch == 0 )
    {
        if ( AtTeleporter() )
            LastTeleportTime = Level.TimeSeconds;
        if ( LastTeleportTime > 0 && Level.TimeSeconds - LastTeleportTime < TeleportCorrectTime )
            NewRotation.Pitch = LastViewRotation.Pitch;
    }
    Super.ClientSetRotation(NewRotation);
}

// Accept puts the pawn right on the destination teleporter
function bool AtTeleporter()
{
    local Teleporter T;

    foreach RadiusActors(class'Teleporter', T, Pawn.CollisionRadius + 16, Pawn.Location)
        return true;
    return false;
}

function ServerDoCombo( class<Combo> ComboClass )
{
    if ( !bNoCombos )
        Super.ServerDoCombo(ComboClass);
}

// UnrealPlayer's version announces "Adrenaline!" on reaching AdrenalineMax,
// which means nothing without combos; this is Controller's, without it
function AwardAdrenaline(float Amount)
{
    if ( !bNoCombos )
    {
        Super.AwardAdrenaline(Amount);
        return;
    }

    if ( bAdrenalineEnabled )
    {
        Adrenaline += Amount;
        Adrenaline = Clamp( Adrenaline, 0, AdrenalineMax );
    }
}

// The fall speed of landing at the height you jumped from after your highest
// jump: a double jump at the top of a jump. Gravity doesn't matter; you land
// as fast as you took off, here (JumpZ^2 - 100^2) + (JumpZ + MultiJumpBoost)^2
// squared (xPawn allows the double jump within 100 of the apex): ~489 stock.
function float OwnJumpFallSpeed()
{
    local float Boost;

    if ( xPawn(Pawn) != None && xPawn(Pawn).MaxMultiJump > 0 )
        Boost = Pawn.JumpZ + xPawn(Pawn).MultiJumpBoost;
    return Sqrt(FMax(0, Square(Pawn.JumpZ) - Square(100)) + Square(Boost));
}

state PlayerWalking
{
    function BeginState()
    {
        Super.BeginState();
        BunnyHopTimeLeft = 0;
        bBunnyHopPending = false;
        bDodgeLandingPending = false;
    }

    function bool NotifyLanded(vector HitNormal)
    {
        local float HorizSpeed, Speed, ExtraFallSpeed;
        local vector Slide, SlideHoriz, Boosted;
        local bool bDodgeLanding;

        bDodgeLanding = (DoubleClickDir == DCLICK_Active) || bDodgeLandingPending;
        bDodgeLandingPending = false;

        if ( BunnyHopTimeLeft > 0 && Pawn != None )
        {
            BunnyHopTimeLeft = 0;
            bBunnyHopPending = true;
            BunnyHopVelocity = Pawn.Velocity;
            BunnyHopVelocity.Z = 0;

            // the landing velocity along the floor
            Slide = Pawn.Velocity - (Pawn.Velocity Dot HitNormal) * HitNormal;

            // ramp boost: that, horizontally, if it's faster; BunnyHopRampBoost
            // of the way there
            HorizSpeed = VSize(BunnyHopVelocity);
            if ( BunnyHopRampBoost > 0 )
            {
                SlideHoriz = Slide;
                SlideHoriz.Z = 0;
                if ( VSize(SlideHoriz) > HorizSpeed )
                {
                    Boosted = BunnyHopVelocity + BunnyHopRampBoost * (SlideHoriz - BunnyHopVelocity);
                    if ( VSize(Boosted) > HorizSpeed )
                        BunnyHopVelocity = Boosted;
                }
            }

            // fall boost: landing faster than your own legs go, BunnyHopFallBoost
            // of the fall speed beyond what your own jumps land with, scaled by
            // how much of the landing runs along the floor (none falling
            // straight into it), is added along the direction of travel
            HorizSpeed = VSize(BunnyHopVelocity);
            Speed = VSize(Pawn.Velocity);
            ExtraFallSpeed = -Pawn.Velocity.Z - OwnJumpFallSpeed() - FallBoostSlack;
            if ( BunnyHopFallBoost > 0 && HorizSpeed > 1 && ExtraFallSpeed > 0
                && Speed > FallBoostMinSpeed * Pawn.GroundSpeed / Pawn.default.GroundSpeed )
                BunnyHopVelocity *= (HorizSpeed + BunnyHopFallBoost * ExtraFallSpeed * VSize(Slide) / Speed) / HorizSpeed;

            // ramp launch: moving up a slope, the velocity along it points up;
            // BunnyHopRampBoost of that is added to the jump
            BunnyHopVelocity.Z = BunnyHopRampBoost * FMax(0, Slide.Z);

            // UnrealPlayer's dodge landing bookkeeping, minus the speed cut
            if ( bDodgeLanding )
            {
                DoubleClickDir = DCLICK_Done;
                ClearDoubleClick();
            }
            else
                DoubleClickDir = DCLICK_None;

            return Global.NotifyLanded(HitNormal);
        }

        // UnrealPlayer's dodge landing (speed cut, re-dodge cooldown), also for
        // dodges whose DoubleClickDir was reset to allow more wall dodges
        if ( bDodgeLanding && Pawn != None )
        {
            DoubleClickDir = DCLICK_Done;
            ClearDoubleClick();
            Pawn.Velocity *= vect(0.1,0.1,1.0);
            return Global.NotifyLanded(HitNormal);
        }

        return Super.NotifyLanded(HitNormal);
    }

    function ProcessMove(float DeltaTime, vector NewAccel, eDoubleClickDir DoubleClickMove, rotator DeltaRot)
    {
        local bool bWasFalling, bDodged;
        local int OldMultiJump;
        local eDoubleClickDir OldDoubleClickDir;
        local vector OldVel, NewVel;
        local float MaxSpeed;

        if ( Pawn == None )
        {
            Super.ProcessMove(DeltaTime, NewAccel, DoubleClickMove, DeltaRot);
            return;
        }

        if ( bBunnyHopPending )
        {
            bBunnyHopPending = false;
            // DoJump fails if crouching, in which case this is a normal landing
            if ( Pawn.Physics == PHYS_Walking && Pawn.DoJump(bUpdating) )
            {
                Pawn.Velocity.X = BunnyHopVelocity.X;
                Pawn.Velocity.Y = BunnyHopVelocity.Y;
                Pawn.Velocity.Z += BunnyHopVelocity.Z;
            }
        }

        bWasFalling = (Pawn.Physics == PHYS_Falling);
        OldDoubleClickDir = DoubleClickDir;
        OldVel = Pawn.Velocity;
        OldVel.Z = 0;
        if ( !bWasFalling || VSize(OldVel) >= WallDodgeInSpeed || Level.TimeSeconds - WallDodgeInTime > WallDodgeInWindow )
        {
            WallDodgeInSpeed = VSize(OldVel);
            WallDodgeInTime = Level.TimeSeconds;
        }
        if ( xPawn(Pawn) != None )
            OldMultiJump = xPawn(Pawn).MultiJumpRemaining;

        // UnrealPlayer's ProcessMove performs dodges (wall dodges when falling)
        Super.ProcessMove(DeltaTime, NewAccel, DoubleClickMove, DeltaRot);

        // a dodge just happened: a new one was requested and went active
        bDodged = ( Pawn != None && DoubleClickMove != DCLICK_None && DoubleClickMove < DCLICK_Active
            && DoubleClickDir == DCLICK_Active && OldDoubleClickDir != DCLICK_Active );

        // a wall dodge without bWallDodgeSpeed: no faster than going in, or the dodge's own speed
        if ( bDodged && bWasFalling && !bWallDodgeSpeed && xPawn(Pawn) != None )
        {
            NewVel = Pawn.Velocity;
            NewVel.Z = 0;
            MaxSpeed = FMax(FMax(VSize(OldVel), WallDodgeInSpeed), xPawn(Pawn).DodgeSpeedFactor * Pawn.GroundSpeed);
            if ( VSize(NewVel) > MaxSpeed )
            {
                NewVel = Normal(NewVel) * MaxSpeed;
                Pawn.Velocity.X = NewVel.X;
                Pawn.Velocity.Y = NewVel.Y;
            }
        }

        if ( bMultiWallDodge && bDodged )
        {
            // let PlayerInput detect the next double-tap before landing, after
            // the same 0.35s it waits after a dodge landing (DCLICK_Done)
            DoubleClickDir = DCLICK_Done;
            ClearDoubleClick();
            bDodgeLandingPending = true;
        }

        // remember an air jump press that didn't become a double jump
        if ( Pawn != None && BunnyHopWindow > 0 && bPressedJump && !bDoubleJump && bWasFalling
            && (xPawn(Pawn) == None || xPawn(Pawn).MultiJumpRemaining == OldMultiJump) )
            BunnyHopTimeLeft = BunnyHopWindow;
        else
            BunnyHopTimeLeft = FMax(0, BunnyHopTimeLeft - DeltaTime);
    }
}

// A kill feed message adds its line to the HUD's chat area (HUD.TextMessages,
// at its first empty slot, or the last once full and shifted up) during
// ReceiveLocalizedMessage; the line that's new afterwards gets its names
// coloured. The console's copy is left plain.
simulated event ReceiveLocalizedMessage(class<LocalMessage> Message, optional int Switch, optional PlayerReplicationInfo RelatedPRI_1, optional PlayerReplicationInfo RelatedPRI_2, optional Object OptionalObject)
{
    local int Last;
    local string OldText;
    local float OldLife;

    if ( myHUD == None || GameReplicationInfo == None || !GameReplicationInfo.bTeamGame
        || !ClassIsChildOf(Message, class'xDeathMessage') )
    {
        Super.ReceiveLocalizedMessage(Message, Switch, RelatedPRI_1, RelatedPRI_2, OptionalObject);
        return;
    }

    Last = LastTextMessage();
    if ( Last >= 0 )
    {
        OldText = myHUD.TextMessages[Last].Text;
        OldLife = myHUD.TextMessages[Last].MessageLife;
    }
    Super.ReceiveLocalizedMessage(Message, Switch, RelatedPRI_1, RelatedPRI_2, OptionalObject);
    if ( myHUD == None )
        return;
    if ( LastTextMessage() == Last && (Last < 0 || (myHUD.TextMessages[Last].Text == OldText && myHUD.TextMessages[Last].MessageLife == OldLife)) )
        return;     // no new line (console death messages off)
    Last = LastTextMessage();
    myHUD.TextMessages[Last].Text = ColourKillFeedLine(myHUD.TextMessages[Last].Text, RelatedPRI_1, RelatedPRI_2,
        class'GameInfo'.static.MakeColorCode(myHUD.TextMessages[Last].TextColor));
}

// the HUD's newest chat area line; -1 if none
simulated function int LastTextMessage()
{
    local int i;

    for ( i = ArrayCount(myHUD.TextMessages) - 1; i >= 0; i-- )
        if ( myHUD.TextMessages[i].Text != "" )
            return i;
    return -1;
}

// Line with the killer's and victim's names in their team's colour, each
// followed by Back (the line's own colour). The longer name is found first,
// then the shorter one outside it, so one name inside the other (Bob, Bobby)
// still colours each once; they're coloured from the right so the first
// position holds.
simulated function string ColourKillFeedLine(string Line, PlayerReplicationInfo A, PlayerReplicationInfo B, string Back)
{
    local PlayerReplicationInfo Long, Short;
    local int LongPos, ShortPos, From, i;

    if ( A == B || A == None )
    {
        A = B;
        B = None;
    }
    if ( A == None )
        return Line;
    Long = A;
    Short = B;
    if ( Short != None && Len(Short.PlayerName) > Len(Long.PlayerName) )
    {
        Long = B;
        Short = A;
    }

    LongPos = InStr(Line, Long.PlayerName);
    ShortPos = -1;
    if ( Short != None && Short.PlayerName != "" )
    {
        From = 0;
        while ( From < Len(Line) )
        {
            i = InStr(Mid(Line, From), Short.PlayerName);
            if ( i < 0 )
                break;
            i += From;
            if ( LongPos < 0 || i + Len(Short.PlayerName) <= LongPos || i >= LongPos + Len(Long.PlayerName) )
            {
                ShortPos = i;
                break;
            }
            From = i + 1;
        }
    }

    if ( ShortPos > LongPos )
    {
        Line = ColourName(Line, ShortPos, Short, Back);
        Line = ColourName(Line, LongPos, Long, Back);
    }
    else
    {
        Line = ColourName(Line, LongPos, Long, Back);
        Line = ColourName(Line, ShortPos, Short, Back);
    }
    return Line;
}

// Line with PRI's name, at Pos, in its team's colour; unchanged if it's not
// there or PRI's not on the red or blue team
simulated function string ColourName(string Line, int Pos, PlayerReplicationInfo PRI, string Back)
{
    if ( Pos < 0 || PRI == None || PRI.Team == None || PRI.Team.TeamIndex > 1 )
        return Line;
    return Left(Line, Pos) $ class'GameInfo'.static.MakeColorCode(TeamNameColor[PRI.Team.TeamIndex])
        $ PRI.PlayerName $ Back $ Mid(Line, Pos + Len(PRI.PlayerName));
}

defaultproperties
{
    FallBoostMinSpeed=900.000000
    bWallDodgeSpeed=True
    WallDodgeInWindow=0.3
    FallBoostSlack=50.000000
    TeleportCorrectTime=1.000000
    TeamNameColor(0)=(R=255,G=80,B=80,A=255)
    TeamNameColor(1)=(R=80,G=150,B=255,A=255)
}
