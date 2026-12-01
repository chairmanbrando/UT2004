//==============================================================================
//  The player controller for Fortnite Mode: an over-the-shoulder behind view
//  that aims properly, starting each life in it (and with bLockBehind, kept
//  in it on foot).
//  SwapShoulder (bindable in the controls menu: FortniteKeyBinding) moves the
//  camera to the other shoulder, for the rest of the match. Sprint
//  (Button bSprint) runs faster straight ahead, with no firing.
//  Stock aims a behind-view shot along the body when it doesn't lock onto
//  anyone (PlayerController.AdjustAim returns Pawn.Rotation), and a walking
//  body has no pitch (Pawn.FaceRotation), so every shot leaves level. Here it
//  goes at whatever's under the crosshair instead (CrosshairAim). Vehicles
//  aim as stock does.
//  Installed by FortniteModeMutator in place of xPlayer.
//==============================================================================

class FortnitePlayer extends xPlayer;

// the server's Lock Third Person, Sprinting and Sprint Widens View settings,
// sent to the owner
var bool bLockBehind;
var bool bSprintAllowed;
var bool bSprintWidensFOV;

// the behind-view camera: where it looks past (forward, right, up from the
// pawn) and how far back it sits, as a share of stock's distance
var vector ShoulderOffset;
var float ShoulderDistScale;
// the camera's size for bumping into walls, and how far it stays off them
var vector CameraExtent;
var float WallGap;
// how far walls across the view are kept from the camera (EdgeClearance)
var float EdgeClear;

// over the left shoulder instead; the owner's choice, sent to the server.
// Not saved: the controller lasts the match, so it holds through deaths and
// each match starts on the right.
var bool bLeftShoulder;
// where the camera is now, 1 right to -1 left, sliding to the chosen side at
// ShoulderSwapRate per second
var float ShoulderSide;
var float ShoulderSwapRate;

// Sprinting: held, moving forward on foot, ground speed is SprintScale times
// as fast (the Speed combo's), and the gun can't fire. bSprint is the button
// (bound as "Button bSprint"); bSprintHeld is it as the server knows it too.
// Whether it's on is worked out per move from the move's own direction, so
// the server's replay of a move agrees with the client's prediction of it.
// Each move raises GroundSpeed just for itself (RestoreSprintSpeed puts it
// back), so the server only ever replicates the normal speed to the owner.
// The raise is gradual: up to the pawn's current speed plus what
// SprintRampTime allows that move, so a sprint builds up from a run over
// that long. It goes by the pawn's velocity, not a timer, so a replayed
// move gets the same cap.
var input byte bSprint;
var bool bSprintHeld;
var bool bSprinting;
var Pawn SprintPawn;        // the pawn whose GroundSpeed is raised, if any
var float SprintBaseSpeed;  // its GroundSpeed before, and after
var float SprintSpeed;
var float SprintScale;
var float SprintRampTime;   // seconds from running speed to full sprint speed
// Stopping a sprint isn't instant either: speed eases back down to a run over
// SprintSlowTime (by velocity, as the ramp up), and the gun can't fire until
// that long after the sprint ended (SprintStopTime, on the owner's machine)
var float SprintSlowTime;
var bool bSprintSlowing;
var float SprintStopTime;
// With the Sprint Widens View setting (bSprintWidensFOV), the view widens by
// up to SprintFOVScale while sprinting, with how far the
// pawn's speed is between a run and a sprint, so it follows the ramp up and
// the slow down; SprintFOVLevel (0-1) moves no faster than a full change per
// SprintFOVTurnTime, so hitting a wall doesn't snap it. Only on the owner's
// machine, added just for drawing (UpdateSprintFOV) and taken off before
// stock's AdjustView, which pulls FOVAngle back to DesiredFOV every tick.
var float SprintFOVScale;
var float SprintFOVLevel;
var float SprintFOVApplied; // what's added to FOVAngle now
var float SprintFOVSet;     // FOVAngle with it added, to tell if something's set it since
var float SprintFOVTime;
var float SprintFOVTurnTime;
var float SprintCone;      // how close to straight ahead the move must be (cosine)
var bool bSprintHidCrosshair;   // the crosshair was on and is hidden while sprinting

// Step smoothing for our own character model (SmoothSteps): the model's drawn
// StepOffset above or below the pawn, easing back to it at the rate 1st
// person eye height does
var Pawn StepPawn;
var float StepOffset;
var float StepApplied;      // how much of StepOffset is in PrePivot.Z now
                            // (crouching shifts PrePivot too, natively)
var vector StepLastLoc;
var bool bStepCrouched;
var bool bStepWalked;       // the pawn was walking last frame
var Actor StepBase;         // what it stood on last frame, and where that was
var vector StepBaseLoc;
var float StepTime;
var float StepMaxJump;      // a bigger jump in one frame isn't a step

replication
{
    reliable if ( bNetOwner && Role == ROLE_Authority )
        bLockBehind, bSprintAllowed, bSprintWidensFOV;
    reliable if ( Role < ROLE_Authority )
        ServerSetShoulder, ServerSetSprint;
}

function PostBeginPlay()
{
    Super.PostBeginPlay();
    if ( Role == ROLE_Authority )
    {
        bLockBehind = class'FortniteModeMutator'.default.bLockThirdPerson;
        bSprintAllowed = class'FortniteModeMutator'.default.bAllowSprint;
        bSprintWidensFOV = class'FortniteModeMutator'.default.bSprintFOV;
    }
    ShoulderSide = ShoulderTarget();
}

function float ShoulderTarget()
{
    if ( bLeftShoulder )
        return -1;
    return 1;
}

exec function SwapShoulder()
{
    bLeftShoulder = !bLeftShoulder;
    ServerSetShoulder(bLeftShoulder);
}

// the server aims from the same shoulder (CrosshairAim), and doesn't slide
function ServerSetShoulder(bool bLeft)
{
    bLeftShoulder = bLeft;
    ShoulderSide = ShoulderTarget();
}

function ServerSetSprint(bool bHeld)
{
    bSprintHeld = bHeld;
}

// sprinting, or not yet SprintSlowTime past the end of a sprint
function bool SprintBlocksFire()
{
    if ( bSprinting )
        SprintStopTime = Level.TimeSeconds;
    return bSprinting || Level.TimeSeconds - SprintStopTime < SprintSlowTime;
}

// While sprinting and slowing from it, the fire buttons are let go (weapons
// start and stop firing off them), so firing after a sprint takes a fresh
// press. A charging weapon (rockets, bio) lets its shot go, as on release.
function StopFireForSprint()
{
    if ( SprintBlocksFire() )
    {
        bFire = 0;
        bAltFire = 0;
    }
}

// No crosshair while firing's blocked by a sprint. HUD.bCrosshairShow is the
// player's saved setting, but only a SaveConfig writes it, and this only
// hides one that was on and puts it back (as stock vehicles do).
function SprintCrosshair()
{
    local bool bBlocked;

    if ( myHUD == None )
        return;
    bBlocked = SprintBlocksFire();
    if ( bBlocked && !bSprintHidCrosshair && myHUD.bCrosshairShow )
    {
        myHUD.bCrosshairShow = false;
        bSprintHidCrosshair = true;
    }
    else if ( !bBlocked && bSprintHidCrosshair )
    {
        myHUD.bCrosshairShow = true;
        bSprintHidCrosshair = false;
    }
}

event PlayerTick(float DeltaTime)
{
    local float Side;

    // the button, on the player's own machine (a server's copy for someone
    // else never sees it)
    if ( Viewport(Player) != None && (bSprint != 0) != bSprintHeld )
    {
        bSprintHeld = (bSprint != 0);
        if ( Role < ROLE_Authority )
            ServerSetSprint(bSprintHeld);
    }

    if ( Viewport(Player) != None )
        StopFireForSprint();
    RemoveSprintFOV();
    Super.PlayerTick(DeltaTime);
    if ( Viewport(Player) != None )
    {
        StopFireForSprint();
        SprintCrosshair();
    }

    Side = ShoulderTarget();
    if ( ShoulderSide < Side )
        ShoulderSide = FMin(Side, ShoulderSide + ShoulderSwapRate * DeltaTime);
    else if ( ShoulderSide > Side )
        ShoulderSide = FMax(Side, ShoulderSide - ShoulderSwapRate * DeltaTime);
}

// Whether this move sprints: the button held, on foot and upright (not
// crouched or walking), moving within SprintCone of straight ahead, and not
// already as fast as a sprint (a Speed combo: all directions, firing
// allowed). In the air it stays as it was, so a jump keeps it (and
// AirSpeed's untouched).
function bool WantsSprint(vector NewAccel)
{
    local rotator Yaw;
    local float Size;

    if ( !bSprintAllowed || !bSprintHeld || Pawn == None || Vehicle(Pawn) != None || Pawn.bIsCrouched || Pawn.bIsWalking )
        return false;
    if ( Pawn.GroundSpeed >= Pawn.default.GroundSpeed * SprintScale - 1 )
        return false;
    if ( Pawn.Physics == PHYS_Falling )
        return bSprinting;
    if ( Pawn.Physics != PHYS_Walking )
        return false;
    Size = VSize(NewAccel);
    if ( Size == 0 )
        return false;
    Yaw.Yaw = Rotation.Yaw;
    return (NewAccel dot vector(Yaw)) >= SprintCone * Size;
}

// The last move's GroundSpeed back, unless something's set it since (a combo
// starting or ending), which then stands
function RestoreSprintSpeed()
{
    if ( SprintPawn != None && SprintPawn.GroundSpeed == SprintSpeed )
        SprintPawn.GroundSpeed = SprintBaseSpeed;
    SprintPawn = None;
}

// How far into a sprint the pawn's speed is: 0 at a run (or not sprinting or
// slowing from one), 1 at full sprint speed
function float SprintProgress()
{
    local vector Horiz;

    if ( Pawn == None || Vehicle(Pawn) != None || (!bSprinting && !bSprintSlowing) || SprintBaseSpeed <= 0 )
        return 0;
    Horiz = Pawn.Velocity;
    Horiz.Z = 0;
    return FClamp((VSize(Horiz) - SprintBaseSpeed) / (SprintBaseSpeed * (SprintScale - 1)), 0, 1);
}

// the widening off again, unless something's set the FOV since (a respawn,
// a zoom reset), which then stands
function RemoveSprintFOV()
{
    if ( SprintFOVApplied != 0 && FOVAngle == SprintFOVSet )
        FOVAngle -= SprintFOVApplied;
    SprintFOVApplied = 0;
}

// at drawing time, on the owner's machine
function UpdateSprintFOV()
{
    local float DeltaTime, Goal, Step;

    RemoveSprintFOV();
    DeltaTime = Level.TimeSeconds - SprintFOVTime;
    SprintFOVTime = Level.TimeSeconds;
    if ( Viewport(Player) == None )
        return;

    if ( bSprintWidensFOV )
        Goal = SprintProgress();
    Step = FMax(DeltaTime, 0) / Level.TimeDilation / FMax(SprintFOVTurnTime, 0.01);
    if ( SprintFOVLevel < Goal )
        SprintFOVLevel = FMin(Goal, SprintFOVLevel + Step);
    else
        SprintFOVLevel = FMax(Goal, SprintFOVLevel - Step);

    if ( SprintFOVLevel > 0 )
    {
        SprintFOVApplied = FOVAngle * SprintFOVScale * SprintFOVLevel;
        FOVAngle += SprintFOVApplied;
        SprintFOVSet = FOVAngle;
    }
}

// DeltaTime is the move's, for the ramp up to full sprint speed and the
// ease back down after
function SetSprinting(bool bOn, optional float DeltaTime)
{
    local vector Horiz;
    local float Ramp;

    RestoreSprintSpeed();
    if ( bSprinting && !bOn )
        bSprintSlowing = true;
    bSprinting = bOn;
    if ( Pawn == None )
    {
        bSprintSlowing = false;
        return;
    }
    Horiz = Pawn.Velocity;
    Horiz.Z = 0;
    if ( bOn )
    {
        bSprintSlowing = false;
        SprintPawn = Pawn;
        SprintBaseSpeed = Pawn.GroundSpeed;
        Ramp = SprintBaseSpeed * (SprintScale - 1) / FMax(SprintRampTime, 0.01) * DeltaTime;
        SprintSpeed = FClamp(VSize(Horiz) + Ramp, SprintBaseSpeed, SprintBaseSpeed * SprintScale);
        Pawn.GroundSpeed = SprintSpeed;
    }
    // slowing: in the air it waits for the landing; on the ground the cap
    // drops from the pawn's speed until it's back to a run
    else if ( bSprintSlowing && Pawn.Physics != PHYS_Falling )
    {
        Ramp = Pawn.GroundSpeed * (SprintScale - 1) / FMax(SprintSlowTime, 0.01) * DeltaTime;
        SprintSpeed = FMin(VSize(Horiz) - Ramp, Pawn.GroundSpeed * SprintScale);
        if ( Pawn.Physics != PHYS_Walking || Vehicle(Pawn) != None || SprintSpeed <= Pawn.GroundSpeed )
            bSprintSlowing = false;
        else
        {
            SprintPawn = Pawn;
            SprintBaseSpeed = Pawn.GroundSpeed;
            Pawn.GroundSpeed = SprintSpeed;
        }
    }
}

// The moves a server makes for a remote player, and a remote player's own,
// are made then and there (MoveAutonomous, ReplicateMove), so their speed's
// put back the same frame, before the server replicates GroundSpeed to the
// owner. A player on their own machine with authority (offline, a listen
// server's host) moves in the pawn's own tick, so theirs stays until the
// next move.
event Tick(float DeltaTime)
{
    Super.Tick(DeltaTime);
    if ( Role < ROLE_Authority || Viewport(Player) == None )
        RestoreSprintSpeed();
}

// Every move, predicted on the client and replayed on the server, decides
// sprinting for itself before it's made
state PlayerWalking
{
    function ProcessMove(float DeltaTime, vector NewAccel, eDoubleClickDir DoubleClickMove, rotator DeltaRot)
    {
        RestoreSprintSpeed();
        SetSprinting(WantsSprint(NewAccel), DeltaTime);
        Super.ProcessMove(DeltaTime, NewAccel, DoubleClickMove, DeltaRot);
    }

    function EndState()
    {
        SetSprinting(false);
        bSprintSlowing = false;
        Super.EndState();
    }
}

// a new life, on the server: in behind view, here and on the client
function Restart()
{
    Super.Restart();
    if ( Pawn != None && Vehicle(Pawn) == None )
    {
        bBehindView = true;
        ClientSetBehindView(true);
    }
}

// on the client, which stock sets back to 1st person (also when retrying a
// pawn that hadn't arrived yet, after the server's ClientSetBehindView)
function ClientRestart(Pawn NewPawn)
{
    Super.ClientRestart(NewPawn);
    if ( Pawn != None && Vehicle(Pawn) == None )
        ClientSetBehindView(true);
}

// With Lock Third Person, players on foot can't switch to 1st person.
// Vehicles, and spectating or being dead, keep stock's view switching.
function bool BehindViewLocked()
{
    return bLockBehind && Pawn != None && Vehicle(Pawn) == None;
}

// "behindview 0/1" from the console
exec function BehindView(bool B)
{
    if ( !B && BehindViewLocked() )
        return;
    Super.BehindView(B);
}

// F4 (ToggleBehindView), on the server
function ServerToggleBehindView()
{
    if ( bBehindView && BehindViewLocked() )
        return;
    Super.ServerToggleBehindView();
}

// Stock's, with its aim help (a nearby target locked onto) kept as in 1st
// person; with no target, at what's under the crosshair rather than level
function rotator AdjustAim(FireProperties FiredAmmunition, vector ProjStart, int AimError)
{
    local rotator R;

    if ( !bBehindView || Pawn == None || Vehicle(Pawn) != None )
        return Super.AdjustAim(FiredAmmunition, ProjStart, AimError);

    bBehindView = false;
    R = Super.AdjustAim(FiredAmmunition, ProjStart, AimError);
    bBehindView = true;
    if ( R == Rotation )
        R = CrosshairAim(ProjStart);
    return R;
}

// Called when this player's view is rendered, after everything has moved
// this frame, so the model's offset matches where the pawn ended up
event PlayerCalcView(out Actor ViewActor, out vector CameraLocation, out rotator CameraRotation)
{
    SmoothSteps();
    UpdateSprintFOV();
    Super.PlayerCalcView(ViewActor, CameraLocation, CameraRotation);
}

// Walking up or down a step moves the pawn the whole step in one frame, and
// stock draws the model right there (1st person only smooths the eye
// height). Here such a jump is taken up by drawing the model StepOffset off
// the pawn (its PrePivot), which then eases back to 0. Only jumps steeper than
// the ground covered that frame count, so ramps don't lag; and not crouching
// or standing up (which move the pawn too), teleports, vehicles or death.
// Only walking both this frame and the last, so a landing (or a jump pad's
// launch) isn't taken for a step, and less whatever the pawn stands on moved
// (a lift), so riding one isn't either.
// Cosmetic, on this machine: collision and hits use the pawn as stock.
function SmoothSteps()
{
    local float DeltaTime, Smooth, DeltaZ;
    local vector Move;

    if ( Pawn == None || Vehicle(Pawn) != None || Pawn.bTearOff || Pawn.Health <= 0 )
    {
        EndStepSmoothing();
        return;
    }
    if ( Pawn != StepPawn )
    {
        EndStepSmoothing();
        StepPawn = Pawn;
        StepOffset = 0;
        StepApplied = 0;
        StepLastLoc = Pawn.Location;
        bStepCrouched = Pawn.bIsCrouched;
        bStepWalked = (Pawn.Physics == PHYS_Walking);
        StepBase = Pawn.Base;
        if ( StepBase != None )
            StepBaseLoc = StepBase.Location;
        StepTime = Level.TimeSeconds;
        return;
    }

    DeltaTime = Level.TimeSeconds - StepTime;
    StepTime = Level.TimeSeconds;
    Move = Pawn.Location - StepLastLoc;
    StepLastLoc = Pawn.Location;
    // carried by what it stands on (a lift): not its own movement
    if ( Pawn.Base != None && Pawn.Base == StepBase )
        Move -= Pawn.Base.Location - StepBaseLoc;
    StepBase = Pawn.Base;
    if ( StepBase != None )
        StepBaseLoc = StepBase.Location;
    DeltaZ = Move.Z;
    Move.Z = 0;

    if ( Pawn.bIsCrouched != bStepCrouched || Abs(DeltaZ) > StepMaxJump )
    {
        bStepCrouched = Pawn.bIsCrouched;
        StepOffset = 0;
    }
    else if ( bStepWalked && Pawn.Physics == PHYS_Walking && Abs(DeltaZ) > VSize(Move) + 2 )
        StepOffset -= DeltaZ;
    bStepWalked = (Pawn.Physics == PHYS_Walking);

    Smooth = FMin(0.9, 10.0 * DeltaTime / Level.TimeDilation);
    StepOffset *= 1 - Smooth;
    if ( Abs(StepOffset) < 0.1 )
        StepOffset = 0;
    StepOffset = FClamp(StepOffset, -StepMaxJump, StepMaxJump);
    // only our own part changes, so the engine's crouch shift is kept
    Pawn.PrePivot.Z += StepOffset - StepApplied;
    StepApplied = StepOffset;
}

// the model back on its pawn
function EndStepSmoothing()
{
    if ( StepPawn != None && !StepPawn.bDeleteMe )
        StepPawn.PrePivot.Z -= StepApplied;
    StepPawn = None;
    StepOffset = 0;
    StepApplied = 0;
}

// Over the shoulder: the camera sits back along the view from
// ShoulderPivot, closer in than stock's (ShoulderDistScale of its distance,
// so zooming it still works). Stock's is kept for vehicles and for watching
// someone else.
function CalcBehindView(out vector CameraLocation, out rotator CameraRotation, float Dist)
{
    local vector Pivot, View, HitLocation, HitNormal;
    local float ViewDist;

    if ( Pawn == None || ViewTarget != Pawn || Vehicle(Pawn) != None )
    {
        Super.CalcBehindView(CameraLocation, CameraRotation, Dist);
        return;
    }

    CameraRotation = Rotation;
    CameraRotation.Roll = 0;
    View = vector(CameraRotation);
    Pivot = ShoulderPivot();
    // Steps, as 1st person smooths them: on a step the pawn's EyeHeight
    // takes up the jump and eases back to BaseEyeHeight (Pawn.UpdateEyeHeight),
    // which crouching uses too. Camera only: a dedicated server's EyeHeight is
    // always BaseEyeHeight, and 1st person's shots don't follow it either.
    Pivot.Z += Pawn.EyeHeight - Pawn.BaseEyeHeight;

    Dist = Dist * ShoulderDistScale + CameraDeltaRad;
    if ( Trace(HitLocation, HitNormal, Pivot - Dist * View, Pivot, false, CameraExtent) != None )
        ViewDist = FMax(0, FMin((Pivot - HitLocation) dot View - WallGap, Dist));
    else
        ViewDist = Dist;

    CameraLocation = Pivot - ViewDist * View;

    // A trace that starts touching a wall can miss it, so the two legs above
    // can still end up through one (in a corner, say). The camera must be in
    // plain view of the pawn: sweep straight out to it and stop short of
    // anything on the way.
    if ( Trace(HitLocation, HitNormal, CameraLocation, Pawn.Location, false, CameraExtent) != None )
        CameraLocation = HitLocation + WallGap * HitNormal;
    // and with a line, which hits a static mesh's own surface where its
    // collision may not stop a box
    if ( Trace(HitLocation, HitNormal, CameraLocation, Pawn.Location, false) != None )
        CameraLocation = HitLocation + (CameraExtent.X + WallGap) * HitNormal;

    CameraLocation = EdgeClearance(CameraLocation, CameraRotation);

    bValidBehindCamera = true;
    OldCameraLoc = CameraLocation;
    OldCameraRot = CameraRotation;
}

// The view's edges reach out to the sides of the camera (the wider the FOV,
// the farther), so a wall just beside, above or below it shows through at
// the edge of the screen. The camera is slid to EdgeClear from walls across
// the view, or centred in a gap narrower than that, as long as the pawn is
// still in plain view from there.
function vector EdgeClearance(vector Cam, rotator R)
{
    local vector X, Y, Z, Moved;

    GetAxes(R, X, Y, Z);
    Moved = ClearAlong(ClearAlong(Cam, Y), Z);
    if ( Moved != Cam && !FastTrace(Moved, Pawn.Location) )
        return Cam;
    return Moved;
}

// clear of walls both ways along Axis
function vector ClearAlong(vector Cam, vector Axis)
{
    local float Pos, Neg;

    Pos = RoomAlong(Cam, Axis);
    Neg = RoomAlong(Cam, -Axis);
    if ( Pos < EdgeClear && Neg < EdgeClear )
        return Cam + 0.5 * (Pos - Neg) * Axis;
    if ( Pos < EdgeClear )
        return Cam - (EdgeClear - Pos) * Axis;
    if ( Neg < EdgeClear )
        return Cam + (EdgeClear - Neg) * Axis;
    return Cam;
}

// how far the camera is from a wall along Dir, up to EdgeClear
function float RoomAlong(vector Cam, vector Dir)
{
    local vector HitLocation, HitNormal;

    if ( Trace(HitLocation, HitNormal, Cam + EdgeClear * Dir, Cam, false) != None )
        return VSize(HitLocation - Cam);
    return EdgeClear;
}

// The point the camera looks past: ShoulderOffset from the pawn (forward,
// right, up, turning with the view's yaw only; to the left when ShoulderSide
// is), pulled in if a wall's there.
// The server works it out too, for CrosshairAim.
function vector ShoulderPivot()
{
    local vector X, Y, Z, Pivot, HitLocation, HitNormal;
    local rotator Yaw;

    Yaw.Yaw = Rotation.Yaw;
    GetAxes(Yaw, X, Y, Z);
    Pivot = Pawn.Location + ShoulderOffset.X * X + ShoulderSide * ShoulderOffset.Y * Y + ShoulderOffset.Z * Z;
    // stopped a little off a wall, so the trace back to the camera doesn't
    // start touching it
    if ( Trace(HitLocation, HitNormal, Pivot, Pawn.Location, false, CameraExtent) != None )
        Pivot = HitLocation + WallGap * HitNormal;
    return Pivot;
}

// The crosshair's line runs from the camera through ShoulderPivot along
// Rotation. Aimed from the muzzle at the first thing on that line past the
// pivot (our own pawn skipped), or at its far end. Something at or behind
// the muzzle gets the view's own direction.
function rotator CrosshairAim(vector ProjStart)
{
    local vector Dir, Start, End, HitLocation, HitNormal;

    Dir = vector(Rotation);
    Start = ShoulderPivot();
    End = Start + 20000 * Dir;
    if ( Pawn.Trace(HitLocation, HitNormal, End, Start, true) == None )
        HitLocation = End;
    if ( (HitLocation - ProjStart) dot Dir < 20 )
        return Rotation;
    return rotator(HitLocation - ProjStart);
}

defaultproperties
{
    ShoulderOffset=(X=0,Y=32,Z=40)
    ShoulderDistScale=0.4
    ShoulderSwapRate=8.0
    CameraExtent=(X=12,Y=12,Z=12)
    WallGap=2.0
    EdgeClear=24.0
    SprintScale=1.4
    SprintRampTime=1.0
    SprintSlowTime=0.5
    SprintFOVScale=0.1
    SprintFOVTurnTime=0.2
    SprintStopTime=-1000.0
    StepMaxJump=48.0
    SprintCone=0.7
}
