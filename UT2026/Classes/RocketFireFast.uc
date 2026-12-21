//==============================================================================
//  Rocket Launcher primary naming RocketProjFast as its projectile. Rockets
//  are spawned by UT26RocketLauncher.SpawnProjectile either way; this is for
//  bots, who lead their shots by ProjectileClass's default Speed (Bot.AdjustAim),
//  so they aim for 1620 rather than stock's 1350. Fires every 1.0s (stock 0.9s).
//==============================================================================

class RocketFireFast extends RocketFire;

defaultproperties
{
    FireRate=1.000000
    ProjectileClass=Class'UT2026.RocketProjFast'
}
