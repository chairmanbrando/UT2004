//==============================================================================
//  Classic Sniper Rifle fire: 70 damage (stock 60; headshots still double it),
//  shots that pass through shock balls (HitscanUtil), and a bright beam tracer
//  (SniperTrail) instead of the stock one (a small flak chunk the shooter never
//  sees, and that offline didn't even spawn for players' shots).
//  With Ricochet Sniper Shots on, a shot into a wall bounces off it once, out
//  to full range, for half damage (its tracer: RicochetTrail).
//==============================================================================

class ClassicSniperFireHeavy extends ClassicSniperFire;

// ClassicSniperFire's, with HitscanUtil.TraceShot, SniperTrail and ricochets
function DoTrace(vector Start, rotator Dir)
{
    local vector X, End, HitLocation, HitNormal;
    local Actor Other;
    local Pawn HeadShotPawn;
    local SniperTrail Trail;
    local float DamageScale;
    local bool bRicochet, bBounced;

    DamageScale = 1.0;
    while ( true )
    {
        X = vector(Dir);
        End = Start + TraceRange * X;
        Other = class'HitscanUtil'.static.TraceShot(class'HitscanUtil'.static.ShotTracer(Weapon, bBounced), HitLocation, HitNormal, End, Start);
        HeadShotPawn = None;
        bRicochet = false;

        if ( Other != None && (Other != Instigator || bBounced) )
        {
            if ( !Other.bWorldGeometry )
            {
                if ( Vehicle(Other) != None )
                    HeadShotPawn = Vehicle(Other).CheckForHeadShot(HitLocation, X, 1.0);

                if ( HeadShotPawn != None )
                    HeadShotPawn.TakeDamage(DamageMax * HeadShotDamageMult * DamageScale, Instigator, HitLocation, Momentum * X, DamageTypeHeadShot);
                else if ( Pawn(Other) != None && Pawn(Other).IsHeadShot(HitLocation, X, 1.0) )
                    Other.TakeDamage(DamageMax * HeadShotDamageMult * DamageScale, Instigator, HitLocation, Momentum * X, DamageTypeHeadShot);
                else
                    Other.TakeDamage(DamageMax * DamageScale, Instigator, HitLocation, Momentum * X, DamageType);

                // wall hit effects (sparks, a bullet hole) only on walls and objects
                if ( Pawn(Other) != None )
                    HitNormal = vect(0,0,0);
            }
            else
            {
                bRicochet = !bBounced && class'HitscanUtil'.static.CanRicochet(Other);
                HitLocation = HitLocation + 2.0 * HitNormal;
            }
        }
        else
        {
            // into the distance: no wall to hit
            HitLocation = End;
            HitNormal = vect(0,0,0);
        }
        if ( HitScanBlockingVolume(Other) != None )
            HitNormal = vect(0,0,0);

        if ( Weapon == None )
            return;
        // the first leg from the muzzle, a ricochet from where it bounced
        if ( !bBounced )
            Trail = Weapon.Spawn(class'SniperTrail',,, Start, Dir);
        else
            Trail = Weapon.Spawn(class'RicochetTrail',,, Start, Dir);
        if ( Trail != None )
            Trail.AimAt(HitLocation, HitNormal);

        if ( !bRicochet )
            break;
        // once, off the wall; it can hit the shooter
        Start = HitLocation;
        Dir = class'HitscanUtil'.static.RicochetDir(X, HitNormal);
        bBounced = true;
        DamageScale = 0.5;
    }
}

defaultproperties
{
    DamageMin=65
    DamageMax=65
    FireRate=1.400000
}
