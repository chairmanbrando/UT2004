//==============================================================================
//  Link Gun with faster-launching bolts (LinkAltFireFast, mode 0) and the
//  faster no-knockback beam (LinkFireFast, mode 1). A subclass, so clients
//  create the same fire modes as the server.
//==============================================================================

class UT26LinkGun extends LinkGun
    HideDropDown
    CacheExempt;

var int StartAmmo;	// ammo from a fresh pickup or loadout; stock is LinkAmmo's 70

simulated function PostBeginPlay()
{
    class'WeaponConfigUtil'.static.CopyConfig(self, class'LinkGun');
    Super.PostBeginPlay();
}

// Tops up the stock starting ammo to StartAmmo. A dropped Link Gun keeps the
// ammo it carried (WP.AmmoAmount). Not a LinkAmmo subclass, so that ammo
// pickups (which give LinkAmmo itself) still fill it.
function GiveAmmo(int m, WeaponPickup WP, bool bJustSpawned)
{
    Super.GiveAmmo(m, WP, bJustSpawned);

    if ( m == 0 && FireMode[0] != None && FireMode[0].AmmoClass != None
        && (WP == None || (WP.AmmoAmount[0] <= 0 && WP.AmmoAmount[1] <= 0)) )
        AddAmmo(StartAmmo - FireMode[0].AmmoClass.default.InitialAmount, 0);
}

defaultproperties
{
    StartAmmo=80
    FireModeClass(0)=Class'UT2026.LinkAltFireFast'
    FireModeClass(1)=Class'UT2026.LinkFireFast'
    PickupClass=Class'UT2026.UT26LinkGunPickup'
}
