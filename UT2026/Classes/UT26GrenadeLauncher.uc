//==============================================================================
//  Grenade Launcher whose grenades leave 20% faster (GrenadeFireFast). A
//  subclass, so clients create the same fire modes as the server.
//==============================================================================

class UT26GrenadeLauncher extends ONSGrenadeLauncher
    HideDropDown
    CacheExempt;

simulated function PostBeginPlay()
{
    class'WeaponConfigUtil'.static.CopyConfig(self, class'ONSGrenadeLauncher');
    Super.PostBeginPlay();
}

defaultproperties
{
    FireModeClass(0)=Class'UT2026.GrenadeFireFast'
    PickupClass=Class'UT2026.UT26GrenadeLauncherPickup'
}
