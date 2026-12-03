//==============================================================================
//  "Dual Assault Rifles" on Gun Game's ladder: a tier with two Assault Rifles.
//  Only a name for the tier editor and the ini; it's never spawned. A tier of it
//  gets the Assault Rifle (as the mutators replace it), made dual
//  (GunGame.LoadTierWeapon).
//==============================================================================

class DualAssaultRifle extends AssaultRifle
    HideDropDown
    CacheExempt;

defaultproperties
{
    ItemName="Dual Assault Rifles"
}
