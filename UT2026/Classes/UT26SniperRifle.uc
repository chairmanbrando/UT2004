//==============================================================================
//  Lightning Gun with harder-hitting, slower shots (SniperFireHeavy).
//==============================================================================

class UT26SniperRifle extends SniperRifle
    HideDropDown
    CacheExempt;

simulated function PostBeginPlay()
{
    class'WeaponConfigUtil'.static.CopyConfig(self, class'SniperRifle');
    Super.PostBeginPlay();
}

defaultproperties
{
    ArrowColor=(R=255,A=96)
    FireModeClass(0)=Class'UT2026.SniperFireHeavy'
    PickupClass=Class'UT2026.UT26SniperRiflePickup'
}
