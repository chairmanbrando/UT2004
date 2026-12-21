//==============================================================================
//  Shield Gun with ShieldFireBoost as its primary. A subclass, so clients
//  create the same fire modes as the server.
//==============================================================================

class UT26ShieldGun extends ShieldGun
    HideDropDown
    CacheExempt;

simulated function PostBeginPlay()
{
    class'WeaponConfigUtil'.static.CopyConfig(self, class'ShieldGun');
    Super.PostBeginPlay();
}

defaultproperties
{
    FireModeClass(0)=Class'UT2026.ShieldFireBoost'
    PickupClass=Class'UT2026.UT26ShieldGunPickup'
}
