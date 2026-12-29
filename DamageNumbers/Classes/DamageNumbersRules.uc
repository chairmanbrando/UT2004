//==============================================================================
//  Game rules for Damage Numbers: works out what each hit by a human player
//  took from its target and, once the frame's hits are done, sends them the
//  total through their DamageNumbersInfo.
//  The damage isn't final in NetDamage (the game type still scales it, e.g.
//  UDamage, and armor takes its share after), so a hit's damage is what the
//  target's health plus armor lost between it and the next hit on the target
//  (by anyone, or anything: bots and lava too, which aren't shown) or the end
//  of the frame. Measuring from a player's first hit to the end of the frame
//  instead would count others' hits in between as theirs. Overkill is
//  included: health goes below 0.
//  Landing on someone's head (Pawn.BaseChange: Crushed damage, from the pawn
//  landing) is flagged as a stomp, which sounds a boing instead of the hit.
//  A flak shell's direct hit around the head (IsShellHeadHit) is flagged as
//  a bonk, which sounds a bonk instead.
//==============================================================================

class DamageNumbersRules extends GameRules;

// the last hit on a target this frame, still taking effect
struct LastHit
{
    var Pawn Victim;
    var PlayerController PC;    // None if not a human player's
    var int Before;             // health plus armor before it
    var int Dealt;              // its damage as known here, if the target's gone (gibbed)
    var vector Loc;             // above its head
    var vector HitLoc;          // where it was hit (the overlay's sight check)
    var byte Kind;              // DamageNumbersOverlay's colour: 1 UDamage, 2 defensive UDamage
    var bool bStomp;            // landed on the target's head
    var bool bBonk;             // a flak shell's direct hit on the target
};
var array<LastHit> LastHits;

// a player's damage to a target this frame
struct HitTotal
{
    var Pawn Victim;
    var PlayerController PC;
    var int Amount;
    var vector Loc;
    var vector HitLoc;
    var byte Kind;
    var bool bStomp;
    var bool bBonk;
};
var array<HitTotal> Totals;

var array<DamageNumbersInfo> DamageNumbersInfos;

// UDamage Reward v2's defensive UDamage: its holder takes less damage instead of
// dealing double. Read from its game rules by name, so as not to need its
// package; checked once, at the first hit.
var bool bCheckedDefensiveUDamage, bDefensiveUDamage;

var float BonkHeadScale;    // how much bigger than a headshot's the head is for a bonk

function int NetDamage( int OriginalDamage, int Damage, pawn injured, pawn instigatedBy, vector HitLocation, out vector Momentum, class<DamageType> DamageType )
{
    if ( NextGameRules != None )
        Damage = NextGameRules.NetDamage( OriginalDamage,Damage,injured,instigatedBy,HitLocation,Momentum,DamageType );

    NoteHit(injured, instigatedBy, Damage, HitLocation, ClassIsChildOf(DamageType, class'Crushed'),
        ClassIsChildOf(DamageType, class'DamTypeFlakShell') && IsShellHeadHit(injured));
    return Damage;
}

// Injured is the one the exploding flak shell hit, around the head: it
// explodes where it touched them (ProcessTouch), so it's still against their
// collision cylinder (its blast, HurtRadius, which sets bHurtEntry while it
// runs, hurts the rest), and its flight line passes the head as a headshot's
// would (Pawn.IsHeadShot, by the head bone), with the head BonkHeadScale times
// as big.
function bool IsShellHeadHit(Pawn Injured)
{
    local FlakShell S;
    local vector D;

    if ( Injured == None )
        return false;
    foreach DynamicActors(class'FlakShell', S)
        if ( S.bHurtEntry )
        {
            D = S.Location - Injured.Location;
            return ( Abs(D.Z) <= Injured.CollisionHeight + S.CollisionHeight + 4
                && VSize(D * vect(1,1,0)) <= Injured.CollisionRadius + S.CollisionRadius + 4
                && S.Velocity != vect(0,0,0) && Injured.IsHeadShot(S.Location, Normal(S.Velocity), BonkHeadScale) );
        }
    return false;
}

// Settles the target's previous hit this frame (now taken effect), then
// notes this one's starting point
function NoteHit(Pawn Injured, Pawn InstigatedBy, int Damage, vector HitLocation, bool bStomp, bool bBonk)
{
    local PlayerController PC;
    local int i;

    if ( Injured == None || Injured.Health <= 0 )
        return;

    for ( i = 0; i < LastHits.Length; i++ )
        if ( LastHits[i].Victim == Injured )
            break;
    if ( i < LastHits.Length )
        Settle(i);
    else
    {
        LastHits.Length = i + 1;
        LastHits[i].Victim = Injured;
    }

    if ( InstigatedBy != None && InstigatedBy != Injured )
        PC = PlayerController(InstigatedBy.Controller);
    if ( PC == Injured.Controller )
        PC = None;
    LastHits[i].PC = PC;
    LastHits[i].Before = Injured.Health + Injured.ShieldStrength;
    if ( PC != None )
    {
        LastHits[i].Dealt = Damage * InstigatedBy.DamageScaling;
        LastHits[i].Kind = DamageKind(Injured, InstigatedBy);
        LastHits[i].Loc = Injured.Location + (Injured.CollisionHeight + 16) * vect(0,0,1);
        LastHits[i].HitLoc = HitLocation;
        LastHits[i].bStomp = bStomp;
        LastHits[i].bBonk = bBonk;
    }
    Enable('Tick');
}

// what LastHits[i] took, added to its player's total
function Settle(int i)
{
    local PlayerController PC;
    local Pawn V;
    local int Amount, t;

    PC = LastHits[i].PC;
    if ( PC == None )
        return;
    LastHits[i].PC = None;      // settled
    V = LastHits[i].Victim;
    if ( V != None && !V.bDeleteMe )
        Amount = LastHits[i].Before - (V.Health + V.ShieldStrength);
    else
        Amount = LastHits[i].Dealt;
    if ( Amount <= 0 )
        return;

    for ( t = 0; t < Totals.Length; t++ )
        if ( Totals[t].Victim == LastHits[i].Victim && Totals[t].PC == PC )
            break;
    if ( t == Totals.Length )
    {
        Totals.Length = t + 1;
        Totals[t].Victim = LastHits[i].Victim;
        Totals[t].PC = PC;
        Totals[t].bStomp = false;
        Totals[t].bBonk = false;
    }
    if ( LastHits[i].bStomp )
        Totals[t].bStomp = true;
    if ( LastHits[i].bBonk )
        Totals[t].bBonk = true;
    Totals[t].Amount += Amount;
    Totals[t].Loc = LastHits[i].Loc;
    Totals[t].HitLoc = LastHits[i].HitLoc;
    Totals[t].Kind = LastHits[i].Kind;
}

// the colour of a damage number: UDamage purple when the attacker's damage is
// doubled by it, defensive UDamage teal when the target's is cut by it
function byte DamageKind(Pawn Injured, Pawn InstigatedBy)
{
    local GameRules G;

    if ( !bCheckedDefensiveUDamage )
    {
        bCheckedDefensiveUDamage = true;
        for ( G = Level.Game.GameRulesModifiers; G != None; G = G.NextGameRules )
            if ( G.IsA('UDamageRewardV2Rules') && G.GetPropertyText("bDefensive") ~= "True" )
                bDefensiveUDamage = true;
    }

    if ( bDefensiveUDamage )
    {
        if ( Injured.HasUDamage() )
            return 2;
    }
    else if ( InstigatedBy.HasUDamage() )
        return 1;
    return 0;
}

// the frame's hits are done: settle the last on each target, send the totals
function Tick(float DeltaTime)
{
    local Pawn V;
    local int i;

    for ( i = 0; i < LastHits.Length; i++ )
        Settle(i);
    for ( i = 0; i < Totals.Length; i++ )
    {
        if ( Totals[i].PC == None )
            continue;
        V = Totals[i].Victim;
        if ( V != None && V.bDeleteMe )
            V = None;
        GetDamageNumbersInfo(Totals[i].PC).ClientShowDamage(V, Totals[i].Loc, Totals[i].HitLoc, Totals[i].Amount, Totals[i].Kind, Totals[i].bStomp, Totals[i].bBonk);
    }
    LastHits.Length = 0;
    Totals.Length = 0;
    Disable('Tick');
}

// PC's DamageNumbersInfo, spawned the first time it's needed
function DamageNumbersInfo GetDamageNumbersInfo(PlayerController PC)
{
    local int i;

    for ( i = DamageNumbersInfos.Length - 1; i >= 0; i-- )
    {
        if ( DamageNumbersInfos[i] == None || DamageNumbersInfos[i].Owner == None )
        {
            if ( DamageNumbersInfos[i] != None )
                DamageNumbersInfos[i].Destroy();
            DamageNumbersInfos.Remove(i, 1);
        }
        else if ( DamageNumbersInfos[i].Owner == PC )
            return DamageNumbersInfos[i];
    }
    i = DamageNumbersInfos.Length;
    DamageNumbersInfos[i] = Spawn(class'DamageNumbersInfo', PC);
    return DamageNumbersInfos[i];
}

defaultproperties
{
    BonkHeadScale=1.000000
}
