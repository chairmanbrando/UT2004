//==============================================================================
//  The touch effect Map Fixer-Upper gives a water surface (FluidSurfaceInfo)
//  that has none: its Touch spawns this where anything touches it, with no say
//  in what that was. This looks: a projectile right there gets SplashClass,
//  and anything else (a player) nothing, as stock. Either way it's gone at
//  once. A dedicated server, which draws nothing, makes no splash.
//==============================================================================

class FluidTouchSplash extends Actor
    notplaceable;

var class<Actor> SplashClass;
var float FindRadius;       // a projectile this near is what touched the water

simulated event PostBeginPlay()
{
    local Projectile P;

    Super.PostBeginPlay();
    if ( Level.NetMode != NM_DedicatedServer && !Level.bDropDetail && Level.DetailMode != DM_Low && SplashClass != None )
        foreach RadiusActors(class'Projectile', P, FindRadius)
            if ( !P.bDeleteMe )
            {
                Spawn(SplashClass,,, Location, rot(16384,0,0));
                break;
            }
    Destroy();
}

defaultproperties
{
    SplashClass=Class'XGame.BulletSplash'
    FindRadius=48.000000
    DrawType=DT_None
    bHidden=True
    RemoteRole=ROLE_None
    bGameRelevant=True
    LifeSpan=0.100000
}