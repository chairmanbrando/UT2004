//==============================================================================
//  Shock Rifle whose balls don't block projectiles (ShockProjFireNoBlock /
//  ShockProjectileNoBlock). A subclass, so clients create the same fire modes
//  as the server.
//==============================================================================

class UT26ShockRifle extends ShockRifle
    HideDropDown
    CacheExempt;

simulated function PostBeginPlay()
{
    class'WeaponConfigUtil'.static.CopyConfig(self, class'ShockRifle');
    Super.PostBeginPlay();
}

defaultproperties
{
    FireModeClass(1)=Class'UT2026.ShockProjFireNoBlock'
    PickupClass=Class'UT2026.UT26ShockRiflePickup'
}
