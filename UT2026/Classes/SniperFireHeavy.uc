//==============================================================================
//  Lightning Gun fire: 90 damage (stock 70), 2x on headshots, every 2.1
//  seconds (stock 1.6), with no arcs to things near the hit (stock 3, at half
//  damage). Bolts pass through shock balls (HitscanUtil), and are a quarter
//  bigger (BigLightningBolt). Like a railgun, they pierce players, hitting
//  everyone in line at full damage. They never ricochet off walls: that's the
//  Sniper Rifle's (ClassicSniperFireHeavy).
//==============================================================================

class SniperFireHeavy extends SniperFire;

// players one shot can pierce, a safety cap
var int MaxPierces;
// length of the bit of bolt drawn into each pierced player (LightningHitBolt)
var float HitStubLength;

// SniperFire's, minus the arcs, with piercing (HitscanUtil.PierceTrace). The
// shot is one straight line, from the eye along the aim, out to full range:
// every player (not vehicle) in it takes full damage, up to one holding up a
// shield, which reflects it, or whatever else stops it. Then one bolt is
// drawn, muzzle to where it stopped, as stock draws its single bolt to the
// hit, with an end flare at each player it went through. (A whole bolt per
// victim shows as bolts fanning out of the gun: each takes its own jagged
// path.) Shield reflections start a new bolt, as stock.
function DoTrace(vector Start, rotator Dir)
{
    local vector X, Y, Z, End, HitLocation, HitNormal, RefNormal, BoltStart, EffectOffset;
    local Actor Other;
    local array<Pawn> Hits;
    local array<vector> HitLocs;
    local int ReflectNum, i;
    local bool bDoReflect;
    local xEmitter HitEmitter;

    if ( class'PlayerController'.default.bSmallWeapons )
        EffectOffset = Weapon.SmallEffectOffset;
    else
        EffectOffset = Weapon.EffectOffset;

    // where the bolt effect starts: the gun's muzzle
    Weapon.GetViewAxes(X, Y, Z);
    if ( Weapon.WeaponCentered() || SniperRifle(Weapon).zoomed )
        BoltStart = Instigator.Location + EffectOffset.Z * Z;
    else if ( Weapon.Hand == 0 )
    {
        if ( class'PlayerController'.default.bSmallWeapons )
            BoltStart = Instigator.Location + EffectOffset.X * X;
        else
            BoltStart = Instigator.Location + EffectOffset.X * X - 0.5 * EffectOffset.Z * Z;
    }
    else
        BoltStart = Instigator.Location + Instigator.CalcDrawOffset(Weapon) + EffectOffset.X * X
            + Weapon.Hand * EffectOffset.Y * Y + EffectOffset.Z * Z;

    ReflectNum = 0;
    while ( true )
    {
        bDoReflect = false;
        X = vector(Dir);
        End = Start + TraceRange * X;
        Other = class'HitscanUtil'.static.PierceTrace(Weapon, Start, End, MaxPierces, Hits, HitLocs, HitLocation, HitNormal);

        // the players it went through, up to one shielding
        for ( i = 0; i < Hits.Length; i++ )
        {
            if ( Reflects(Hits[i], HitLocs[i], RefNormal) )
            {
                bDoReflect = true;
                Other = Hits[i];
                HitLocation = HitLocs[i];
                HitNormal = -X;
                break;
            }
            if ( Hits[i] != None && !Hits[i].bDeleteMe )
                HitActor(Hits[i], HitLocs[i], X);
            if ( Weapon == None )
                return;
            // the bolt's end flare at this victim; the main bolt runs on past
            HitEmitter = Weapon.Spawn(class'LightningHitBolt',,, HitLocs[i] - HitStubLength * X, rotator(-X));
            if ( HitEmitter != None )
                HitEmitter.mSpawnVecA = HitLocs[i];
        }

        // what stopped it
        if ( !bDoReflect )
        {
            if ( Other == None )
                HitNormal = Normal(Start - End);
            else if ( Reflects(Other, HitLocation, RefNormal) )
                bDoReflect = true;
            else if ( !Other.bWorldGeometry )
                HitActor(Other, HitLocation, X);
            else
                HitLocation = HitLocation + 2.0 * HitNormal;
        }

        if ( Weapon == None )
            return;
        HitEmitter = Weapon.Spawn(HitEmitterClass,,, BoltStart, rotator(HitNormal));
        if ( HitEmitter != None )
            HitEmitter.mSpawnVecA = HitLocation;
        if ( HitScanBlockingVolume(Other) != None )
            return;

        if ( bDoReflect && ++ReflectNum < 4 )
        {
            Start = HitLocation;
            Dir = rotator(X - 2.0 * RefNormal * (X Dot RefNormal));
        }
        else
            break;
    }
}

// whether Other holds up a shield the shot bounces off (as stock)
function bool Reflects(Actor Other, vector HitLocation, out vector RefNormal)
{
    return bReflective && xPawn(Other) != None && xPawn(Other).CheckReflect(HitLocation, RefNormal, DamageMin * 0.25);
}

// SniperFire's damage, headshots doubled, a vehicle's driver's included
function HitActor(Actor Other, vector HitLocation, vector X)
{
    local int Damage;
    local Pawn HeadShotPawn;

    Damage = (DamageMin + Rand(DamageMax - DamageMin)) * DamageAtten;
    if ( Vehicle(Other) != None )
        HeadShotPawn = Vehicle(Other).CheckForHeadShot(HitLocation, X, 1.0);

    if ( HeadShotPawn != None )
        HeadShotPawn.TakeDamage(Damage * HeadShotDamageMult, Instigator, HitLocation, Momentum * X, DamageTypeHeadShot);
    else if ( Pawn(Other) != None && Pawn(Other).IsHeadShot(HitLocation, X, 1.0) )
        Other.TakeDamage(Damage * HeadShotDamageMult, Instigator, HitLocation, Momentum * X, DamageTypeHeadShot);
    else
        Other.TakeDamage(Damage, Instigator, HitLocation, Momentum * X, DamageType);
}

defaultproperties
{
    MaxPierces=16
    HitStubLength=2.000000
    HitEmitterClass=Class'UT2026.BigLightningBolt'
    NumArcs=0
    HeadShotDamageMult=2.000000
    DamageMin=90
    DamageMax=90
    FireRate=2.000000
}
