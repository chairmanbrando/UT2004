//==============================================================================
//  Rocket that flies 20% faster (1620, stock 1350), does 100 damage (stock 90)
//  and has double knockback.
//  After AccelDelay seconds it speeds up steadily, reaching MaxSpeed (2025)
//  AccelTime seconds later. Stock rockets set their speed in Timer (the flock
//  spiral, homing), so rather than using Acceleration, the speed for the
//  flight time is reapplied each tick and after each Timer. Runs on clients
//  too, from their own launch time, as LinkProjectileFast does.
//  Fired by UT26RocketLauncher.
//==============================================================================

class RocketProjFast extends RocketProj;

var float AccelDelay;	// seconds at launch speed before speeding up
var float AccelTime;	// seconds from then to reach MaxSpeed
var float LaunchTime;
var float CoronaScale;		// RocketCorona's resting size after its launch pulse
var float MaxCoronaScale;	// at full speed
var float IgniteFlashScale;	// the flare's peak as the speed-up starts
var float IgniteFlashTime;	// how long it takes to fade
var float MaxLightRadius;	// at full speed (stock 5)
var float MaxSoundRadius;   // the flight sound's, at full speed (stock 100)

// Speed after Age seconds of flight; also used by SeekingRocketProjFast
static function float FlightSpeed(float Age)
{
    if ( Age <= default.AccelDelay )
        return default.Speed;
    return default.Speed + (default.MaxSpeed - default.Speed) * FMin((Age - default.AccelDelay) / default.AccelTime, 1.0);
}

// The glow shows the speed-up, without adding smoke: the corona flares when
// it starts (as at launch, but bigger), then grows and the light widens with
// the speed. The flight sound carries farther with it too (its volume is
// already stock's max, so its radius grows). Also used by SeekingRocketProjFast.
static function UpdateGlow(RocketProj R, float Age)
{
    local float Frac, Flash;

    if ( Age <= default.AccelDelay )
        return;
    Frac = FMin((Age - default.AccelDelay) / default.AccelTime, 1.0);
    Flash = FMax(1.0 - (Age - default.AccelDelay) / default.IgniteFlashTime, 0.0);
    if ( R.Corona != None )
        R.Corona.SetDrawScale(default.CoronaScale + (default.MaxCoronaScale - default.CoronaScale) * Frac
            + (default.IgniteFlashScale - default.CoronaScale) * Flash);
    R.LightRadius = R.default.LightRadius + (default.MaxLightRadius - R.default.LightRadius) * Frac;
    R.SoundRadius = R.default.SoundRadius + (default.MaxSoundRadius - R.default.SoundRadius) * Frac;
}

simulated function PostBeginPlay()
{
    LaunchTime = Level.TimeSeconds;
    Super.PostBeginPlay();
}

// keeps stock rockets' slowdown for starting underwater. Reapplied every tick
// as the flock spiral (RocketProj.Timer) resets the speed to stock's.
simulated function UpdateSpeed()
{
    local float NewSpeed;

    if ( Level.TimeSeconds - LaunchTime <= AccelDelay )
        return;
    NewSpeed = FlightSpeed(Level.TimeSeconds - LaunchTime);
    if ( bHitWater )
        NewSpeed *= 0.6;
    Velocity = NewSpeed * Normal(Velocity);
}

simulated function Tick(float DeltaTime)
{
    UpdateSpeed();
    if ( Level.NetMode != NM_DedicatedServer )
        UpdateGlow(self, Level.TimeSeconds - LaunchTime);
}

simulated function Timer()
{
    Super.Timer();
    UpdateSpeed();
}

// shock balls don't block projectiles (ShockProjectileNoBlock)
simulated function ProcessTouch(Actor Other, vector HitLocation)
{
    if ( ShockProjectileNoBlock(Other) != None )
        return;
    Super.ProcessTouch(Other, HitLocation);
}

defaultproperties
{
    AccelDelay=0.500000
    AccelTime=2.000000
    CoronaScale=0.900000
    MaxCoronaScale=1.400000
    IgniteFlashScale=2.200000
    IgniteFlashTime=0.200000
    MaxLightRadius=7.000000
    MaxSoundRadius=200.000000
    Speed=1620.000000
    MaxSpeed=2025.000000
    Damage=100.000000
    MomentumTransfer=100000.000000
}
