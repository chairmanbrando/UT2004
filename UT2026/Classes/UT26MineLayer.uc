//==============================================================================
//  Mine Layer whose mines leave 20% faster and don't carry the thrower's speed
//  (MineThrowFireStill, with UT2026Mutator.bMinesIgnoreSpeed). A subclass, so
//  clients create the
//  same fire modes as the server.
//==============================================================================

class UT26MineLayer extends ONSMineLayer
    HideDropDown
    CacheExempt;

simulated function PostBeginPlay()
{
    class'WeaponConfigUtil'.static.CopyConfig(self, class'ONSMineLayer');
    Super.PostBeginPlay();
}

defaultproperties
{
    FireModeClass(0)=Class'UT2026.MineThrowFireStill'
    PickupClass=Class'UT2026.UT26MineLayerPickup'
}
