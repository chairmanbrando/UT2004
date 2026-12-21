//==============================================================================
//  Homing rocket that flies 20% faster (1620, stock 1350), does 100 damage
//  (stock 90) and has double knockback, speeding up and glowing as
//  RocketProjFast does.
//  Fired by UT26RocketLauncher when locked on.
//==============================================================================

class SeekingRocketProjFast extends SeekingRocketProj;

var float LaunchTime;

simulated function PostBeginPlay()
{
    LaunchTime = Level.TimeSeconds;
    Super.PostBeginPlay();
}

// as RocketProjFast.UpdateSpeed
simulated function UpdateSpeed()
{
    local float NewSpeed;

    if ( Level.TimeSeconds - LaunchTime <= class'RocketProjFast'.default.AccelDelay )
        return;
    NewSpeed = class'RocketProjFast'.static.FlightSpeed(Level.TimeSeconds - LaunchTime);
    if ( bHitWater )
        NewSpeed *= 0.6;
    Velocity = NewSpeed * Normal(Velocity);
}

simulated function Tick(float DeltaTime)
{
    UpdateSpeed();
    if ( Level.NetMode != NM_DedicatedServer )
        class'RocketProjFast'.static.UpdateGlow(self, Level.TimeSeconds - LaunchTime);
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
    Speed=1620.000000
    MaxSpeed=2025.000000
    Damage=100.000000
    MomentumTransfer=100000.000000
}
