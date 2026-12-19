//==============================================================================
//  Weapon Base Fix: maps carried over from UT2003 whose weapon bases were
//  switched to UT2004's mesh (NewWeaponBase, or the editor's NewPickupBases)
//  but kept the old base's texture (xWeaponBase's Skins, which NewWeaponBase
//  inherits) show the new mesh in the old texture. Emptying Skins lets the
//  mesh use its own.
//  Weapon bases, like all pickup bases, are bStatic and not replicated: every
//  client loads its own from the map, so the fix is done on each
//  (WeaponBaseFixInfo), and the package is sent to clients
//  (bAddToServerPackages).
//==============================================================================

class MutWeaponBaseFix extends Mutator;

event PostBeginPlay()
{
    Super.PostBeginPlay();
    if ( !bDeleteMe )
        Spawn(class'WeaponBaseFixInfo');
}

defaultproperties
{
    bAddToServerPackages=True
    FriendlyName="Weapon Base Fix"
    Description="Fixes weapon bases in maps that got the UT2004 weapon base model but kept the old textures."
    GroupName="WeaponBaseFix"
}
