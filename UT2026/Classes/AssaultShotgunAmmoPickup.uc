// Assault Rifle ammo box that says shells instead of bullets. Replaces map
// AssaultAmmoPickups; still grenade ammo, so UT26AssaultShotgun.HandlePickupQuery
// adds its shells.
class AssaultShotgunAmmoPickup extends AssaultAmmoPickup
    notplaceable;

defaultproperties
{
    PickupMessage="You got a box of grenades and shells."
}
