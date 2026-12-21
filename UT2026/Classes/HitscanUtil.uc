//==============================================================================
//  Hitscan that passes through shock balls. A trace can't skip some
//  projectiles and not others, so on hitting a shock ball it traces again from
//  just past it, along the same line, to the same end. Shock beams don't use
//  this (they're stock), so they still hit balls for combos. Also bounces
//  Sniper Rifle shots off walls (Ricochet), for the Ricochet Sniper Shots setting,
//  and traces railgun shots through players (PierceTrace, for the Lightning Gun).
//  Used by SniperFireHeavy, ClassicSniperFireHeavy, AssaultShotgunFire (and its
//  ShotgunAttachment tracers), MinigunFirePass and MinigunAltFirePass.
//==============================================================================

class HitscanUtil extends Object;

// Tracer.Trace (tracing actors), but through shock balls. Returns None, with
// HitLocation = End, if nothing else is in the way.
static function Actor TraceShot(Actor Tracer, out vector HitLocation, out vector HitNormal, vector End, vector Start)
{
    local Actor Other;
    local vector Dir;
    local int i;

    Dir = Normal(End - Start);
    for ( i = 0; i < 8; i++ )
    {
        Other = Tracer.Trace(HitLocation, HitNormal, End, Start, true);
        if ( ShockProjectile(Other) == None )
            return Other;

        // past it: no line through a collision cylinder is longer than its
        // diagonal
        Start = HitLocation + Dir * (2 * Sqrt(Square(Other.CollisionRadius) + Square(Other.CollisionHeight)) + 1);
        if ( (End - Start) Dot Dir <= 0 )
            break;
    }
    HitLocation = End;
    HitNormal = vect(0,0,0);
    return None;
}

// A railgun shot: Start to End in one straight line, through every player
// (not vehicle) in it. Hits gets each player gone through, in order, and
// HitLocs where; the trace goes on from each, traced from them so it skips
// them. Returns what stopped it, with HitLocation and HitNormal: the level, a
// vehicle or anything else, or a player past MaxHits; or None, with
// HitLocation = End and no HitNormal. Through shock balls (TraceShot).
// Nothing is damaged here, so no victim is gibbed away mid-trace: callers
// damage Hits (stopping early at a shield, say), then whatever stopped it.
// Used by SniperFireHeavy.
static function Actor PierceTrace(Actor Tracer, vector Start, vector End, int MaxHits,
    out array<Pawn> Hits, out array<vector> HitLocs, out vector HitLocation, out vector HitNormal)
{
    local Actor Other;
    local int i, Steps;

    Hits.Length = 0;
    HitLocs.Length = 0;
    // a safety cap: overlapping players could pass the trace back and forth
    for ( Steps = 0; Steps < 64; Steps++ )
    {
        Other = TraceShot(Tracer, HitLocation, HitNormal, End, Start);
        if ( Other == None )
            break;
        if ( Pawn(Other) == None || Vehicle(Other) != None || Hits.Length >= MaxHits )
            return Other;

        // each player once, if overlapping ones pass the trace back and forth
        for ( i = 0; i < Hits.Length; i++ )
            if ( Hits[i] == Other )
                break;
        if ( i == Hits.Length )
        {
            Hits[i] = Pawn(Other);
            HitLocs[i] = HitLocation;
        }
        Start = HitLocation;
        Tracer = Other;
    }
    HitLocation = End;
    HitNormal = vect(0,0,0);
    return None;
}

// Whether a sniper shot that hit Other bounces off it: with the setting on,
// off walls, floors and other level geometry, never off players or anything
// else
static function bool CanRicochet(Actor Other)
{
    return class'UT2026Mutator'.default.bRicochetSnipers && Other != None
        && Other.bWorldGeometry && HitScanBlockingVolume(Other) == None;
}

// What to trace a sniper shot's leg from. A trace skips the actor it's from
// and that actor's owners, so one from the weapon never hits its holder. A
// ricochet's is from the level instead, so it can come back and hit them.
static function Actor ShotTracer(Weapon W, bool bBounced)
{
    if ( bBounced )
        return W.Level;
    return W;
}

// X (a shot's direction) mirrored off a surface facing HitNormal
static function rotator RicochetDir(vector X, vector HitNormal)
{
    return rotator(X - 2.0 * HitNormal * (X Dot HitNormal));
}

// InstantFire.DoTrace (bullets: Assault Rifle, Minigun), with TraceShot
static function InstantDoTrace(InstantFire F, vector Start, rotator Dir)
{
    local vector X, End, HitLocation, HitNormal, RefNormal;
    local Actor Other;
    local int Damage;
    local bool bDoReflect;
    local int ReflectNum;

    F.MaxRange();

    ReflectNum = 0;
    while ( true )
    {
        bDoReflect = false;
        X = vector(Dir);
        End = Start + F.TraceRange * X;

        Other = TraceShot(F.Weapon, HitLocation, HitNormal, End, Start);

        if ( Other != None && (Other != F.Instigator || ReflectNum > 0) )
        {
            if ( F.bReflective && Other.IsA('xPawn') && xPawn(Other).CheckReflect(HitLocation, RefNormal, F.DamageMin * 0.25) )
            {
                bDoReflect = true;
                HitNormal = vect(0,0,0);
            }
            else if ( !Other.bWorldGeometry )
            {
                Damage = F.DamageMin;
                if ( (F.DamageMin != F.DamageMax) && (FRand() > 0.5) )
                    Damage += Rand(1 + F.DamageMax - F.DamageMin);
                Damage = Damage * F.DamageAtten;

                // hit effects except on pawns (blood), vehicles aside
                if ( Other.IsA('Vehicle') || (!Other.IsA('Pawn') && !Other.IsA('HitScanBlockingVolume')) )
                    WeaponAttachment(F.Weapon.ThirdPersonActor).UpdateHit(Other, HitLocation, HitNormal);

                Other.TakeDamage(Damage, F.Instigator, HitLocation, F.Momentum * X, F.DamageType);
                HitNormal = vect(0,0,0);
            }
            else if ( WeaponAttachment(F.Weapon.ThirdPersonActor) != None )
                WeaponAttachment(F.Weapon.ThirdPersonActor).UpdateHit(Other, HitLocation, HitNormal);
        }
        else
        {
            HitLocation = End;
            HitNormal = vect(0,0,0);
            WeaponAttachment(F.Weapon.ThirdPersonActor).UpdateHit(Other, HitLocation, HitNormal);
        }

        F.SpawnBeamEffect(Start, Dir, HitLocation, HitNormal, ReflectNum);

        if ( bDoReflect && ++ReflectNum < 4 )
        {
            Start = HitLocation;
            Dir = rotator(RefNormal);
        }
        else
            break;
    }
}
