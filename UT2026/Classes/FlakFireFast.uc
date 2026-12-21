//==============================================================================
//  Flak Cannon primary fire that launches FlakChunkFast. Used by UT26FlakCannon.
//  With the Flak Pattern setting (UT2026Mutator.FlakPattern), the 9 chunks fly
//  in the shotgun's fixed pattern (PelletPattern) instead of at
//  random: one at the aim, 3 in an inner ring at half the spread and 5 in an
//  outer ring at PatternSpread, upright (1) or turned to a random angle each
//  shot (2); or one at the aim and the rest at random, as stock (3). Stock scatters them over a square, each of yaw and pitch at random
//  within Spread (+-700, about +-3.85 degrees); PatternSpread puts the outer
//  ring a bit past that square's sides, about where its corners average out.
//  Chunks are projectiles that replicate their own flight, so clients need
//  nothing to see the pattern.
//==============================================================================

class FlakFireFast extends FlakFire;

var float PatternSpread;    // the outer ring's radius, as the tangent of its angle
var float PatternInnerScale;    // the inner ring's radius, as a share of PatternSpread

// ProjectileFire's, with the pattern
function DoFireEffect()
{
    local vector StartProj, StartTrace, X, Y, Z, HitLocation, HitNormal, Dir;
    local rotator Aim, R;
    local int p, SpawnCount, Pattern;
    local float Roll;

    Pattern = class'UT2026Mutator'.default.FlakPattern;
    if ( Pattern < 1 || Pattern > 3 )
    {
        Super.DoFireEffect();
        return;
    }

    Instigator.MakeNoise(1.0);
    Weapon.GetViewAxes(X, Y, Z);

    StartTrace = Instigator.Location + Instigator.EyePosition();
    StartProj = StartTrace + X * ProjSpawnOffset.X;
    if ( !Weapon.WeaponCentered() )
        StartProj = StartProj + Weapon.Hand * Y * ProjSpawnOffset.Y + Z * ProjSpawnOffset.Z;

    // as stock: don't spawn the chunks through a wall
    if ( Weapon.Trace(HitLocation, HitNormal, StartProj, StartTrace, false) != None )
        StartProj = HitLocation;

    Aim = AdjustAim(StartProj, AimError);
    Dir = vector(Aim);
    if ( Pattern == 2 )
        Roll = 6.283185 * FRand();

    SpawnCount = Max(1, ProjPerFire * int(Load));
    for ( p = 0; p < SpawnCount; p++ )
    {
        if ( Pattern == 3 )
        {
            // one at the aim, the rest as stock scatters them
            if ( p == 0 )
                SpawnProjectile(StartProj, Aim);
            else
            {
                R.Yaw = Spread * (FRand() - 0.5);
                R.Pitch = Spread * (FRand() - 0.5);
                R.Roll = Spread * (FRand() - 0.5);
                SpawnProjectile(StartProj, rotator(Dir >> R));
            }
        }
        else
            SpawnProjectile(StartProj, rotator(class'PelletPattern'.static.PatternDir(Dir, PatternSpread, PatternInnerScale, p, SpawnCount, Roll)));
    }
}

defaultproperties
{
    PatternSpread=0.075000
    PatternInnerScale=0.500000
    ProjectileClass=Class'UT2026.FlakChunkFast'
}
