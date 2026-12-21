//==============================================================================
//  Rocket Launcher firing RocketProjFast / SeekingRocketProjFast. Both fire
//  modes spawn their rockets through the weapon's SpawnProjectile, so only that
//  changes; it is the stock one with the faster rocket classes.
//  Its fire modes (RocketFireFast, RocketMultiFireFast) name RocketProjFast so
//  bots lead for its launch speed; they don't know about the speed-up.
//==============================================================================

class UT26RocketLauncher extends RocketLauncher
    HideDropDown
    CacheExempt;

simulated function PostBeginPlay()
{
    class'WeaponConfigUtil'.static.CopyConfig(self, class'RocketLauncher');
    Super.PostBeginPlay();
}

function Projectile SpawnProjectile(Vector Start, Rotator Dir)
{
    local RocketProjFast Rocket;
    local SeekingRocketProjFast SeekingRocket;
    local Bot B;

    bBreakLock = true;

    // decide if bot should be locked on
    B = Bot(Instigator.Controller);
    if ( (B != None) && (B.Skill > 2 + 5 * FRand()) && (FRand() < 0.6) && (B.Target != None)
        && (B.Target == B.Enemy) && (VSize(B.Enemy.Location - B.Pawn.Location) > 2000 + 2000 * FRand())
        && (Level.TimeSeconds - B.LastSeenTime < 0.4) && (Level.TimeSeconds - B.AcquireTime > 1.5) )
    {
        bLockedOn = true;
        SeekTarget = B.Enemy;
    }

    if ( bLockedOn && SeekTarget != None )
    {
        SeekingRocket = Spawn(class'SeekingRocketProjFast',,, Start, Dir);
        if ( SeekingRocket == None )
            return None;
        SeekingRocket.Seeking = SeekTarget;
        if ( B != None )
        {
            bLockedOn = false;
            SeekTarget = None;
        }
        return SeekingRocket;
    }
    Rocket = Spawn(class'RocketProjFast',,, Start, Dir);
    return Rocket;
}

defaultproperties
{
    FireModeClass(0)=Class'UT2026.RocketFireFast'
    FireModeClass(1)=Class'UT2026.RocketMultiFireFast'
    LockRequiredTime=1.000000
    PickupClass=Class'UT2026.UT26RocketLauncherPickup'
}
