//==============================================================================
//  Assault Rifle whose primary is a shotgun (AssaultShotgunFire), with pellet
//  tracers drawn by ShotgunAttachment, and rocket-strength grenades
//  (AssaultGrenadeHeavy). Otherwise stock: dual-wielding. Replaces the
//  Assault Rifle. A subclass, so
//  clients create the same fire modes as the server.
//==============================================================================

class UT26AssaultShotgun extends AssaultRifle
    HideDropDown
    CacheExempt;

var int BulletsPerAmmoPickup;
var localized string DualItemName;	// shown on switching to it when dual-wielding

simulated function PostBeginPlay()
{
    class'WeaponConfigUtil'.static.CopyConfig(self, class'AssaultRifle');
    Super.PostBeginPlay();
}

// The name the HUD shows on switching weapons (HudBase.DrawWeaponName).
// bDualMode is replicated to the owner.
simulated function string GetHumanReadableName()
{
    if ( bDualMode )
        return DualItemName;
    return Super.GetHumanReadableName();
}

// Ammo boxes (grenade ammo pickups) add 10 bullets instead of 50, plus their
// grenades as stock. Picking up a second rifle keeps the fire rate (both guns
// fire together; AssaultShotgunFire), where stock would fire 1.8x as fast.
// Otherwise as AssaultRifle.
function bool HandlePickupQuery(Pickup Item)
{
    local bool bWasDual, bResult;

    if ( Item.InventoryType == AmmoClass[1] )
    {
        if ( (AmmoCharge[1] >= MaxAmmo(1)) && (AmmoCharge[0] >= MaxAmmo(0)) )
            return true;
        Item.AnnouncePickup(Pawn(Owner));
        AddAmmo(BulletsPerAmmoPickup, 0);
        AddAmmo(Ammo(Item).AmmoAmount, 1);
        Item.SetRespawn();
        return true;
    }

    bWasDual = bDualMode;
    bResult = Super.HandlePickupQuery(Item);
    if ( bDualMode && !bWasDual && Level.GRI.WeaponBerserk <= 1.0 )
        FireMode[0].FireRate = FireMode[0].default.FireRate;
    return bResult;
}

defaultproperties
{
    BulletsPerAmmoPickup=10
    FireModeClass(0)=Class'UT2026.AssaultShotgunFire'
    FireModeClass(1)=Class'UT2026.AssaultGrenadeHeavy'
    PickupClass=Class'UT2026.UT26AssaultShotgunPickup'
    AttachmentClass=Class'UT2026.ShotgunAttachment'
    Description="The AR770 refitted to fire a spread of pellets: nine per shot, deadly up close and weak at range.|The M355 Grenade Launcher is unchanged. Pick up a second one to fire both at once."
    ItemName="Assault Shotgun"
    DualItemName="Assault Shotguns"
}
