//==============================================================================
//  Grenade Launcher primary, launching GrenadeProjFast (20% faster than
//  stock's 1200). As stock, grenades leave at their own speed along the aim
//  (ONSGrenadeProjectile.PostBeginPlay), whatever the shooter is doing.
//==============================================================================

class GrenadeFireFast extends ONSGrenadeFire;

defaultproperties
{
    ProjectileClass=Class'UT2026.GrenadeProjFast'
}
