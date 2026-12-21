//==============================================================================
//  Rocket Launcher alt-fire (loading up to three rockets), naming
//  RocketProjFast as its projectile for bots' aim, as RocketFireFast.
//  Otherwise stock.
//==============================================================================

class RocketMultiFireFast extends RocketMultiFire;

defaultproperties
{
    ProjectileClass=Class'UT2026.RocketProjFast'
}
