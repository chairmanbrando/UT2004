//==============================================================================
//  Bio Rifle glob that flies through shock balls (ShockProjectileNoBlock).
//  Globs only blow up on touch while flying; on the ground only pawns set them
//  off. Fired by BioFirePass and BioChargedFirePass; splashed globlings spawn
//  as the same class.
//  Launch speed: a single goop (primary fire, or a 1-goop charge) flies at
//  2660, 1.33x stock; a FullLoad (10, stock's full charge) one still at
//  stock's 1486. Between and past those it falls off with load as stock's
//  does (Speed * (0.4 + Goop) / (1.4 * Goop), a constant plus a part shrinking
//  as 1 / Goop), refit to those two points: 1474 at 11.
//==============================================================================

class BioGlobPass extends BioGlob;

var float FullLoadSpeed;    // launch speed at FullLoad goop; loads past it go slower still
var int FullLoad;

// Called by BioFirePass and BioChargedFirePass right after spawning
function AdjustSpeed()
{
    local float LaunchSpeed;

    if ( GoopLevel <= 1 || FullLoad <= 1 )
        LaunchSpeed = Speed;
    else
        LaunchSpeed = FullLoadSpeed
            + (Speed - FullLoadSpeed) * (float(FullLoad) / GoopLevel - 1) / (FullLoad - 1);

    Velocity = Vector(Rotation) * LaunchSpeed;
    Velocity.Z += TossZ;
}

auto state Flying
{
    simulated function ProcessTouch(Actor Other, Vector HitLocation)
    {
        if ( ShockProjectileNoBlock(Other) != None )
            return;
        Super.ProcessTouch(Other, HitLocation);
    }
}

defaultproperties
{
    Speed=2660.000000
    MaxSpeed=2660.000000
    FullLoadSpeed=1485.714286
    FullLoad=10
}
