//==============================================================================
//  Minigun with near-instant tracers (MinigunAttachmentFast), and bullets that
//  pass through shock balls (MinigunFirePass, MinigunAltFirePass).
//==============================================================================

class UT26Minigun extends Minigun
    HideDropDown
    CacheExempt;

simulated function PostBeginPlay()
{
    class'WeaponConfigUtil'.static.CopyConfig(self, class'Minigun');
    Super.PostBeginPlay();
}

defaultproperties
{
    FireModeClass(0)=Class'UT2026.MinigunFirePass'
    FireModeClass(1)=Class'UT2026.MinigunAltFirePass'
    AttachmentClass=Class'UT2026.MinigunAttachmentFast'
    PickupClass=Class'UT2026.UT26MinigunPickup'
}
