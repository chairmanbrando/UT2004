//==============================================================================
//  Flak Cannon with FlakFireFast as its primary and FlakAltFireSolid as its
//  alt-fire. A subclass, so clients create the same fire modes as the server.
//==============================================================================

class UT26FlakCannon extends FlakCannon
    HideDropDown
    CacheExempt;

simulated function PostBeginPlay()
{
    class'WeaponConfigUtil'.static.CopyConfig(self, class'FlakCannon');
    Super.PostBeginPlay();
}

defaultproperties
{
    FireModeClass(0)=Class'UT2026.FlakFireFast'
    FireModeClass(1)=Class'UT2026.FlakAltFireSolid'
    PickupClass=Class'UT2026.UT26FlakCannonPickup'
}
