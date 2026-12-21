//==============================================================================
//  Bio Rifle whose alt-fire charges and holds a load of goop, which primary
//  fire then launches (BioChargedFirePass / BioFirePass), shown on the HUD's
//  charge bar. Its globs fly through shock balls (BioGlobPass). A subclass, so
//  clients create the same fire modes as the server.
//
//  Bots keep the stock alt-fire, hold to charge and release to fire, which
//  their AI is written for (bStockFire). Their weapons only exist on the
//  server, so this needs no replication.
//==============================================================================

class UT26BioRifle extends BioRifle
    HideDropDown
    CacheExempt;

var bool bStockFire;    // held by a bot: stock alt-fire
var int StartAmmo;      // ammo from a fresh pickup or loadout; stock is BioAmmo's 20

simulated function PostBeginPlay()
{
    class'WeaponConfigUtil'.static.CopyConfig(self, class'BioRifle');
    Super.PostBeginPlay();
}

// Tops up the stock starting ammo to StartAmmo, as UT26LinkGun does. A dropped
// Bio Rifle keeps the ammo it carried (WP.AmmoAmount).
function GiveAmmo(int m, WeaponPickup WP, bool bJustSpawned)
{
    Super.GiveAmmo(m, WP, bJustSpawned);

    if ( m == 0 && FireMode[0] != None && FireMode[0].AmmoClass != None
        && (WP == None || (WP.AmmoAmount[0] <= 0 && WP.AmmoAmount[1] <= 0)) )
        AddAmmo(StartAmmo - FireMode[0].AmmoClass.default.InitialAmount, 0);
}

// Fire modes exist by now (PostBeginPlay). The alt-fire's stock timing and
// fire-on-release flags are restored on this instance, as WeaponFire's
// PostBeginPlay sets them for bFireOnRelease.
function GiveTo(Pawn Other, optional Pickup Pickup)
{
    if ( !bStockFire && AIController(Other.Controller) != None && FireMode[1] != None )
    {
        bStockFire = true;
        FireMode[1].bFireOnRelease = true;
        FireMode[1].bWaitForRelease = true;
        FireMode[1].bNowWaiting = true;
        FireMode[1].FireRate = class'BioChargedFire'.default.FireRate;
    }
    Super.GiveTo(Other, Pickup);
}

simulated function int StoredGoop()
{
    if ( bStockFire || BioChargedFirePass(FireMode[1]) == None )
        return 0;
    return BioChargedFirePass(FireMode[1]).GoopLoad;
}

// a charged load can still be fired with no ammo left
simulated function bool HasAmmo()
{
    return ( Super.HasAmmo() || StoredGoop() > 0 );
}

simulated function float ChargeBar()
{
    if ( BioChargedFirePass(FireMode[1]) == None )
        return 0;
    return FMin(1, float(StoredGoop()) / BioChargedFirePass(FireMode[1]).MaxGoopLoad);
}

// Primary fire doesn't wait for the next charge step after charging stops
// (StartFire delays a mode until the other, exclusive one's NextFireTime);
// its own refire time still applies.
simulated function bool StartFire(int Mode)
{
    if ( !Super.StartFire(Mode) )
        return false;
    if ( Mode == 0 && !bStockFire )
        FireMode[0].NextFireTime = Level.TimeSeconds + FireMode[0].PreFireTime;
    return true;
}

defaultproperties
{
    StartAmmo=25
    FireModeClass(0)=Class'UT2026.BioFirePass'
    FireModeClass(1)=Class'UT2026.BioChargedFirePass'
    PickupClass=Class'UT2026.UT26BioRiflePickup'
    bShowChargingBar=True
}
