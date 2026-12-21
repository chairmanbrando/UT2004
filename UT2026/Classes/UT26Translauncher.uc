//==============================================================================
//  Translocator whose disc flies 25% faster (TransFireFast). A subclass, so
//  clients create the same fire modes as the server.
//==============================================================================

class UT26Translauncher extends TransLauncher
    HideDropDown
    CacheExempt;

simulated function PostBeginPlay()
{
    class'WeaponConfigUtil'.static.CopyConfig(self, class'TransLauncher');
    Super.PostBeginPlay();
}

defaultproperties
{
    FireModeClass(0)=Class'UT2026.TransFireFast'
    PickupClass=Class'UT2026.UT26TransPickup'
}
