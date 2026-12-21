//==============================================================================
//  Corpse Gibs: works out explosions against corpses on each client (and on
//  a listen server or offline), since corpses are torn off and only exist
//  there. Rockets, bio and shock combos only deal damage on the server, so
//  rather than wait for TakeDamage:
//  - Projectiles with blast damage are tracked while corpses are around.
//    When one disappears it's taken to have exploded where it last was.
//  - Shock combos and Redeemers are caught by their explosion effects
//    arriving instead, which covers the guided warhead (a pawn) and tells a
//    full blast from a shot-down one. Redeemer projectiles aren't tracked.
//    A full Redeemer blast hits in stages like stock's (RedeemerStages).
//  - Each blast scales like HurtRadius and needs a clear line to the corpse.
//    Hits under MinHitDamage don't count; the rest add up to GibDamage.
//  - Blasts that don't gib a corpse push it as hard as they'd push the living
//    (Push), where that's more than stock's fixed throw.
//  - A corpse ignores blasts for SettleTime after it shows up, so the one
//    that killed it doesn't count again.
//  - Gibbing spawns the giblets, blood and sound and removes the body (see
//    Gib for why not stock's spine sever). Skeletons, link-frozen bodies, already-gibbed ones and
//    those de-res'ing (no collision) are left alone, as is low gore.
//==============================================================================

class CorpseGibsInfo extends ReplicationInfo
    DependsOn(xPawnGibGroup);

struct Shot
{
    var Projectile Proj;
    var vector Loc;
    var float Damage, Radius, Momentum;
    var class<DamageType> DamType;
};

var int GibDamage;           // explosive damage a corpse takes, added up, before it gibs
var float MinHitDamage;
var float SettleTime;

var array<xPawn> Corpses;
var array<float> Taken, FoundAt;
var array<Shot> Shots;
var array<Actor> Effects;
var float RedeemerStages[6];    // stock's staged Redeemer blast: fractions of its radius

// Full death throw (MutCorpseGibs.bFullDeathThrow): a ragdoll starts with all
// of the killing hit's momentum (bKUseTearOffMomentum, which xPawn.PlayDying
// reads from the damage type's defaults) instead of a fixed RagDeathVel in its
// direction, and without stock's extra RagDeathUpKick (150 up, unless
// already falling), zeroed on every living xPawn each tick (FindCorpses).
// Ragdolls start on each client, so it's set there too, on every
// weapon damage type loaded, again ThrowRecheck later for any loaded since.
// Defaults outlast the map, so the ones changed are noted (Thrown, in this
// class's defaults too) and put back when it's off.
// MaxThrowSpeed caps the shot's share of it: a new corpse whose killing hit's
// momentum (TearOffMomentum, already over mass) is faster than that has the
// excess taken off (CapThrow), its own movement and spin kept. Blast pushes
// on corpses (Push) are capped the same, with or without the full throw.
var bool bFullDeathThrow;
var float MaxThrowSpeed;      // 0: no cap

// Bullets keep corpses moving (MutCorpseGibs.bBulletsKeepMomentum): a corpse
// hit by a bRagdollBullet damage type (Assault Rifle, Minigun and the like)
// has its velocity set to next to nothing, plus a twitch of spin, in
// xPawn.TakeDamage's corpse branch, the only place that flag's read, so a
// flying body stops dead. Without the flag it's pushed as other shots push
// one (RagShootStrength, added to its motion). Only where corpses take that
// damage: offline and on a listen server, so only set there. Noted and put
// back as for the death throw (Unstopped).
var bool bBulletsKeepMomentum;
var class<DamageType> Unstopped[64];
var int NumUnstopped;
var float ThrowRecheck;
var class<DamageType> Thrown[256];
var int NumThrown;

replication
{
    reliable if ( bNetInitial && Role == ROLE_Authority )
        bFullDeathThrow, MaxThrowSpeed;
}

simulated event PostNetBeginPlay()
{
    Super.PostNetBeginPlay();
    if ( Role < ROLE_Authority )
        SetDeathThrow();
}

// on the server, from the mutator's settings
function InitDeathThrow(bool bOn, float MaxSpeed, bool bKeepMomentum)
{
    bFullDeathThrow = bOn;
    MaxThrowSpeed = MaxSpeed;
    bBulletsKeepMomentum = bKeepMomentum && Level.NetMode != NM_DedicatedServer;
    SetDeathThrow();
    SetBulletStops();
}

simulated function SetDeathThrow()
{
    local Class C;
    local class<DamageType> D;
    local int i;

    if ( !bFullDeathThrow )
    {
        for ( i = 0; i < default.NumThrown; i++ )
            if ( default.Thrown[i] != None )
                default.Thrown[i].default.bKUseTearOffMomentum = false;
        default.NumThrown = 0;
        return;
    }
    foreach AllObjects(class'Class', C)
    {
        if ( !ClassIsChildOf(C, class'WeaponDamageType') )
            continue;
        D = class<DamageType>(C);
        if ( D.default.bKUseTearOffMomentum || default.NumThrown >= ArrayCount(Thrown) )
            continue;
        D.default.bKUseTearOffMomentum = true;
        default.Thrown[default.NumThrown] = D;
        default.NumThrown++;
    }
    if ( ThrowRecheck > 0 )
        SetTimer(ThrowRecheck, false);
}

simulated event Timer()
{
    ThrowRecheck = 0;
    SetDeathThrow();
    if ( Role == ROLE_Authority )
        SetBulletStops();
}

// server side only (where corpses take damage); see bBulletsKeepMomentum
function SetBulletStops()
{
    local Class C;
    local class<DamageType> D;
    local int i;

    if ( !bBulletsKeepMomentum )
    {
        for ( i = 0; i < default.NumUnstopped; i++ )
            if ( default.Unstopped[i] != None )
                default.Unstopped[i].default.bRagdollBullet = true;
        default.NumUnstopped = 0;
        return;
    }
    foreach AllObjects(class'Class', C)
    {
        if ( !ClassIsChildOf(C, class'DamageType') )
            continue;
        D = class<DamageType>(C);
        if ( !D.default.bRagdollBullet || default.NumUnstopped >= ArrayCount(Unstopped) )
            continue;
        D.default.bRagdollBullet = false;
        default.Unstopped[default.NumUnstopped] = D;
        default.NumUnstopped++;
    }
    if ( ThrowRecheck > 0 )
        SetTimer(ThrowRecheck, false);
}


simulated event Tick(float DeltaTime)
{
    if ( Level.NetMode == NM_DedicatedServer )
    {
        Disable('Tick');
        return;
    }
    FindCorpses();
    if ( class'GameInfo'.static.UseLowGore() )
        return;
    if ( Corpses.Length == 0 )
    {
        Shots.Length = 0;
        Effects.Length = 0;
        return;
    }
    CheckShots();
    CheckEffects();
}

simulated function bool IsGibbable(xPawn P)
{
    return P != None && !P.bDeleteMe && P.bPlayedDeath && P.bTearOff && !P.bHidden
        && P.bCollideActors && !P.bDeRes && !P.bGibbed && !P.bFrozenBody
        && !P.bSkeletized && (P.SkeletonMesh == None || P.Mesh != P.SkeletonMesh);
}

simulated function FindCorpses()
{
    local xPawn P;
    local int i;

    for ( i = Corpses.Length - 1; i >= 0; i-- )
        if ( !IsGibbable(Corpses[i]) )
            RemoveCorpse(i);

    ForEach DynamicActors(class'xPawn', P)
    {
        // no extra hop on top of the full throw: zeroed while they live, as
        // xPawn.PlayDying reads it the moment they die
        if ( bFullDeathThrow && !P.bTearOff )
            P.RagDeathUpKick = 0;
        if ( IsGibbable(P) && FindCorpse(P) < 0 )
        {
            i = Corpses.Length;
            Corpses[i] = P;
            Taken[i] = 0;
            FoundAt[i] = Level.TimeSeconds;
            CapThrow(P);
        }
    }
}

// a new corpse thrown with its killing hit's full momentum: anything of that
// over MaxThrowSpeed is taken back off, the rest of its motion left as it is
simulated function CapThrow(xPawn P)
{
    local float Speed;

    if ( !bFullDeathThrow || MaxThrowSpeed <= 0 || P.Physics != PHYS_KarmaRagdoll
        || P.HitDamageType == None || !P.HitDamageType.default.bKUseTearOffMomentum )
        return;
    Speed = VSize(P.TearOffMomentum);
    if ( Speed > MaxThrowSpeed )
        P.KSetSkelVel(-Normal(P.TearOffMomentum) * (Speed - MaxThrowSpeed), vect(0,0,0), true);
}

simulated function int FindCorpse(xPawn P)
{
    local int i;

    for ( i = 0; i < Corpses.Length; i++ )
        if ( Corpses[i] == P )
            return i;
    return -1;
}

simulated function RemoveCorpse(int i)
{
    Corpses.Remove(i, 1);
    Taken.Remove(i, 1);
    FoundAt.Remove(i, 1);
}

simulated function CheckShots()
{
    local Projectile P;
    local int i;

    for ( i = Shots.Length - 1; i >= 0; i-- )
    {
        P = Shots[i].Proj;
        if ( P == None || P.bDeleteMe )
        {
            Blast(Shots[i].Loc, Shots[i].Damage, Shots[i].Radius, Shots[i].DamType, Shots[i].Momentum);
            Shots.Remove(i, 1);
        }
        else
        {
            // bio globs change size, so keep their damage current too
            Shots[i].Loc = P.Location;
            Shots[i].Damage = P.Damage;
            Shots[i].Radius = P.DamageRadius;
            Shots[i].Momentum = P.MomentumTransfer;
        }
    }

    ForEach DynamicActors(class'Projectile', P)
        if ( P.Damage > 0 && P.DamageRadius > 0 && P.MyDamageType != None
            && RedeemerProjectile(P) == None && FindShot(P) < 0 )
        {
            i = Shots.Length;
            Shots.Length = i + 1;
            Shots[i].Proj = P;
            Shots[i].Loc = P.Location;
            Shots[i].Damage = P.Damage;
            Shots[i].Radius = P.DamageRadius;
            Shots[i].DamType = P.MyDamageType;
            Shots[i].Momentum = P.MomentumTransfer;
        }
}

simulated function int FindShot(Projectile P)
{
    local int i;

    for ( i = 0; i < Shots.Length; i++ )
        if ( Shots[i].Proj == P )
            return i;
    return -1;
}

simulated function CheckEffects()
{
    local ShockCombo C;
    local RedeemerExplosion R;
    local SmallRedeemerExplosion S;
    local int i;

    for ( i = Effects.Length - 1; i >= 0; i-- )
        if ( Effects[i] == None || Effects[i].bDeleteMe )
            Effects.Remove(i, 1);

    ForEach DynamicActors(class'ShockCombo', C)
        if ( IsNewEffect(C) )
            Blast(C.Location, class'ShockProjectile'.default.ComboDamage,
                class'ShockProjectile'.default.ComboRadius, class'DamTypeShockCombo',
                class'ShockProjectile'.default.ComboMomentumTransfer);

    // spawned 100 back along the flight path from where the warhead stopped
    ForEach DynamicActors(class'RedeemerExplosion', R)
        if ( IsNewEffect(R) )
            Blast(R.Location, class'RedeemerProjectile'.default.Damage,
                class'RedeemerProjectile'.default.DamageRadius, class'DamTypeRedeemer',
                class'RedeemerProjectile'.default.MomentumTransfer, true);

    // shot down: only the first, smallest stage
    ForEach DynamicActors(class'SmallRedeemerExplosion', S)
        if ( IsNewEffect(S) )
            Blast(S.Location, class'RedeemerProjectile'.default.Damage,
                class'RedeemerProjectile'.default.DamageRadius * RedeemerStages[0], class'DamTypeRedeemer',
                class'RedeemerProjectile'.default.MomentumTransfer);
}

// remembers an effect the first time it's seen, so it blasts once
simulated function bool IsNewEffect(Actor A)
{
    local int i;

    for ( i = 0; i < Effects.Length; i++ )
        if ( Effects[i] == A )
            return false;
    Effects[Effects.Length] = A;
    return true;
}

simulated function float BlastHit(xPawn P, vector Loc, float Damage, float Radius)
{
    return Damage * (1 - FMax(0, (VSize(P.Location - Loc) - P.CollisionRadius) / Radius));
}

simulated function Blast(vector Loc, float Damage, float Radius, class<DamageType> DamType, float Momentum, optional bool bRedeemer)
{
    local xPawn P;
    local float Hit;
    local int i, j;
    local bool bGibs;

    if ( DamType == None || Radius <= 0 )
        return;
    bGibs = ( !DamType.default.bNeverSevers && DamType.default.GibModifier > 0 );

    for ( i = Corpses.Length - 1; i >= 0; i-- )
    {
        P = Corpses[i];
        if ( !IsGibbable(P) || Level.TimeSeconds - FoundAt[i] < SettleTime
            || VSize(P.Location - Loc) - P.CollisionRadius >= Radius || !FastTrace(P.Location, Loc) )
            continue;
        if ( !bGibs )
        {
            Push(P, Loc, Radius, Momentum);
            continue;
        }
        if ( bRedeemer )
        {
            // each stage is its own hit in stock, so each has to clear the minimum
            Hit = 0;
            for ( j = 0; j < ArrayCount(RedeemerStages); j++ )
                if ( BlastHit(P, Loc, Damage, Radius * RedeemerStages[j]) * DamType.default.GibModifier >= FMin(MinHitDamage, GibDamage) )
                    Hit += BlastHit(P, Loc, Damage, Radius * RedeemerStages[j]) * DamType.default.GibModifier;
        }
        else
            Hit = BlastHit(P, Loc, Damage, Radius) * DamType.default.GibModifier;
        if ( Hit >= FMin(MinHitDamage, GibDamage) )
        {
            Taken[i] += Hit;
            if ( Taken[i] >= GibDamage )
            {
                Gib(P, DamType, Loc);
                RemoveCorpse(i);
                continue;
            }
        }
        Push(P, Loc, Radius, Momentum);
    }
}

// A blast's push, as HurtRadius gives the living: its momentum, falling off
// with distance like the damage, over the pawn's mass, away from the blast.
// Stock throws a corpse at RagDeathVel (and only where the blast was dealt,
// so never on a client's corpse online); a harder push replaces that, with
// stock's lift and spin.
simulated function Push(xPawn P, vector Loc, float Radius, float Momentum)
{
    local vector Dir;
    local float Speed;

    if ( Momentum <= 0 || P.Mass <= 0 || P.Physics != PHYS_KarmaRagdoll )
        return;
    Dir = Normal(P.Location - Loc);
    Speed = Momentum * (1 - FMax(0, (VSize(P.Location - Loc) - P.CollisionRadius) / Radius)) / P.Mass;
    if ( MaxThrowSpeed > 0 )
        Speed = FMin(Speed, MaxThrowSpeed);
    if ( Speed <= P.RagDeathVel )
        return;
    P.KSetSkelVel(Speed * Dir + vect(0,0,250), Normal(Dir Cross vect(0,0,1)) * -18000);
}

// Stock's full gib on death severs the spine (DoDamageFX), which hides the
// body by bone scale before its ragdoll starts. On a ragdoll already going
// that hides nothing, so this does what ChunkUp does instead: giblets and
// blood where the body is, then the body goes. Calves are added, as stock's
// spine sever does, since SpawnGibs leaves out the legs.
simulated function Gib(xPawn P, class<DamageType> DamType, vector Loc)
{
    local class<xPawnGibGroup> GibGroup;
    local rotator Dir;
    local float Spread;

    GibGroup = P.GibGroupClass;
    if ( GibGroup == None )
        return;
    Dir = rotator(P.Location - Loc);
    Spread = DamType.default.GibPerterbation;

    P.bGibbed = true;
    P.PlaySound(GibGroup.static.GibSound(), SLOT_Pain, 3.5 * P.TransientSoundVolume, true, 500);
    if ( !class'GameInfo'.static.NoBlood() )
        Spawn(GibGroup.default.BloodGibClass,,, P.Location);

    P.SpawnGiblet(GibGroup.static.GetGibClass(EGT_Torso), P.Location, Dir, Spread);
    P.SpawnGiblet(GibGroup.static.GetGibClass(EGT_Torso), P.Location, Dir, Spread);
    P.SpawnGiblet(GibGroup.static.GetGibClass(EGT_Head), P.Location, Dir, Spread);
    P.SpawnGiblet(GibGroup.static.GetGibClass(EGT_UpperArm), P.Location, Dir, Spread);
    P.SpawnGiblet(GibGroup.static.GetGibClass(EGT_Forearm), P.Location, Dir, Spread);
    P.SpawnGiblet(GibGroup.static.GetGibClass(EGT_Calf), P.Location, Dir, Spread);
    P.SpawnGiblet(GibGroup.static.GetGibClass(EGT_Calf), P.Location, Dir, Spread);
    P.Destroy();
}

defaultproperties
{
    GibDamage=80
    MinHitDamage=50.000000
    SettleTime=0.300000
    RedeemerStages(0)=0.125000
    RedeemerStages(1)=0.300000
    RedeemerStages(2)=0.475000
    RedeemerStages(3)=0.650000
    RedeemerStages(4)=0.825000
    RedeemerStages(5)=1.000000
    ThrowRecheck=5.000000
    MaxThrowSpeed=1000.000000
    NetUpdateFrequency=1.000000
}
