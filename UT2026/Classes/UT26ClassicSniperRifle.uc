//==============================================================================
//  Classic Sniper Rifle doing 70 damage (stock 60), with shots that pass through shock
//  balls and a bright beam tracer (ClassicSniperFireHeavy), and no smoke puff
//  (UT26ClassicSniperAttachment). Switches as fast as the Lightning Gun: 0.36s
//  to bring up (stock 0.6), 0.33s to put down (stock 0.58), and after a shot
//  only the last quarter of the refire time holds up putting it away (stock
//  the last half, Weapon's default). Its own animations are sped up to
//  fit those times.
//==============================================================================

class UT26ClassicSniperRifle extends ClassicSniperRifle
    HideDropDown
    CacheExempt;

simulated function PostBeginPlay()
{
    class'WeaponConfigUtil'.static.CopyConfig(self, class'ClassicSniperRifle');
    Super.PostBeginPlay();
}

defaultproperties
{
    FireModeClass(0)=Class'UT2026.ClassicSniperFireHeavy'
    PickupClass=Class'UT2026.UT26ClassicSniperRiflePickup'
    AttachmentClass=Class'UT2026.UT26ClassicSniperAttachment'
    BringUpTime=0.360000
    SelectAnimRate=1.250000
    PutDownTime=0.330000
    PutDownAnimRate=1.370000
    MinReloadPct=0.250000
}
