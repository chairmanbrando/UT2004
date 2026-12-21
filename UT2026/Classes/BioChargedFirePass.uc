//==============================================================================
//  Bio Rifle alt-fire that only charges: holding it loads one goop (one ammo)
//  every FireRate seconds (stock GoopUpRate, 0.25) up to MaxGoopLoad (11;
//  stock 10), but releasing it just stops charging and keeps the load. Pressing it
//  again carries on from there; BioFirePass launches the load as one glob
//  (BioGlobPass). Used by UT26BioRifle.
//
//  The charging is a fire mode that "fires" every FireRate seconds while held
//  (not bFireOnRelease), each shot adding a goop instead of a projectile, so
//  the native fire timing paces it on the client and the server alike, and
//  berserk speeds it up as it does other weapons (WeaponFire.StartBerserk).
//  Each side counts its own GoopLoad; the server's decides the glob, the
//  client's drives the charge bar and animation.
//==============================================================================

class BioChargedFirePass extends BioChargedFire;

#exec AUDIO IMPORT FILE=Sounds\BioCharge0.wav NAME=BioCharge0 GROUP=BioRifle
#exec AUDIO IMPORT FILE=Sounds\BioCharge1.wav NAME=BioCharge1 GROUP=BioRifle
#exec AUDIO IMPORT FILE=Sounds\BioCharge2.wav NAME=BioCharge2 GROUP=BioRifle
#exec AUDIO IMPORT FILE=Sounds\BioCharge3.wav NAME=BioCharge3 GROUP=BioRifle
#exec AUDIO IMPORT FILE=Sounds\BioCharge4.wav NAME=BioCharge4 GROUP=BioRifle
#exec AUDIO IMPORT FILE=Sounds\BioCharge5.wav NAME=BioCharge5 GROUP=BioRifle
#exec AUDIO IMPORT FILE=Sounds\BioCharge6.wav NAME=BioCharge6 GROUP=BioRifle
#exec AUDIO IMPORT FILE=Sounds\BioCharge7.wav NAME=BioCharge7 GROUP=BioRifle
#exec AUDIO IMPORT FILE=Sounds\BioCharge8.wav NAME=BioCharge8 GROUP=BioRifle
#exec AUDIO IMPORT FILE=Sounds\BioCharge9.wav NAME=BioCharge9 GROUP=BioRifle

var bool bCharging;	// charged on this press
var Sound ChargeSounds[10];	// the stock charge sound in 0.25s pieces, one per goop

// Bots get the stock hold-and-release alt-fire (UT26BioRifle.bStockFire): each
// function below defers to BioChargedFire's then, and UT26BioRifle restores
// the stock FireRate and fire-on-release flags.
function bool StockFire()
{
    return ( UT26BioRifle(Weapon) != None && UT26BioRifle(Weapon).bStockFire );
}

simulated function bool AllowFire()
{
    if ( StockFire() )
        return Super.AllowFire();
    return ( GoopLoad < MaxGoopLoad && Weapon.AmmoAmount(ThisModeNum) > 0 );
}

function ModeHoldFire()
{
    if ( StockFire() )
        Super.ModeHoldFire();
}

event ModeDoFire()
{
    if ( StockFire() )
    {
        Super.ModeDoFire();
        return;
    }

    if ( !AllowFire() )
        return;

    if ( Weapon.Role == ROLE_Authority )
        Weapon.ConsumeAmmo(ThisModeNum, 1);

    GoopLoad++;
    Weapon.PlayOwnedSound(ChargeSounds[Min(GoopLoad, ArrayCount(ChargeSounds)) - 1], SLOT_Interact, TransientSoundVolume);
    if ( !bCharging )
    {
        bCharging = true;
        StartCharging();
    }

    NextFireTime += FireRate;
    NextFireTime = FMax(NextFireTime, Level.TimeSeconds);
}

// stock Hold state effects, resuming the animation where the load left it.
// The sound plays a piece per goop instead (ModeDoFire): sounds can't start
// partway through, but pieces resume where the load left off, and stop on
// release once the current one ends.
function StartCharging()
{
    ClientPlayForceFeedback("BioRiflePowerUp");
    if ( Instigator != None && Instigator.IsLocallyControlled() )
    {
        PlayStartHold();
        if ( GoopLoad > 1 )
            Weapon.SetAnimFrame(float(GoopLoad - 1) / MaxGoopLoad);
    }
}

// released: hold the animation at the current load
function StopFiring()
{
    local name Anim;
    local float Frame, Rate;

    if ( StockFire() )
    {
        Super.StopFiring();
        return;
    }
    if ( !bCharging )
        return;
    bCharging = false;
    StopForceFeedback("BioRiflePowerUp");

    if ( Instigator != None && Instigator.IsLocallyControlled() )
    {
        Weapon.GetAnimParams(0, Anim, Frame, Rate);
        if ( Anim == 'AltFire' )
            Weapon.StopAnimating();
    }
}

// the animation spans a full charge
simulated function PlayStartHold()
{
    if ( StockFire() )
        Super.PlayStartHold();
    else
        Weapon.PlayAnim('AltFire', 1.0 / (FireRate * MaxGoopLoad), 0.1);
}

// BioChargedFire's, spawning ProjectileClass (BioGlobPass) instead of a
// hardcoded BioGlob; only the stock alt-fire launches globs itself
function projectile SpawnProjectile(Vector Start, Rotator Dir)
{
    local BioGlob Glob;

    GotoState('');

    if (GoopLoad == 0) return None;

    Glob = BioGlob(Weapon.Spawn(ProjectileClass,,, Start, Dir));
    if ( Glob != None )
    {
        Glob.Damage *= DamageAtten;
        Glob.SetGoopLevel(GoopLoad);
        Glob.AdjustSpeed();
    }
    GoopLoad = 0;
    if ( Weapon.AmmoAmount(ThisModeNum) <= 0 )
        Weapon.OutOfAmmo();
    return Glob;
}

// BioChargedFire's change GoopUpRate, which the stock alt-fire charges at; the
// charge rate is FireRate otherwise
function StartBerserk()
{
    if ( StockFire() )
        Super.StartBerserk();
    else if ( (Level.GRI == None) || (Level.GRI.WeaponBerserk <= 1.0) )
        Super(ProjectileFire).StartBerserk();
}

function StopBerserk()
{
    if ( StockFire() )
        Super.StopBerserk();
    else if ( (Level.GRI == None) || (Level.GRI.WeaponBerserk <= 1.0) )
        Super(ProjectileFire).StopBerserk();
}

function StartSuperBerserk()
{
    if ( StockFire() )
        Super.StartSuperBerserk();
    else
        Super(ProjectileFire).StartSuperBerserk();
}

defaultproperties
{
    MaxGoopLoad=11
    bFireOnRelease=False
    FireRate=0.250000
    AmmoPerFire=1
    ProjectileClass=Class'UT2026.BioGlobPass'
    ChargeSounds(0)=Sound'UT2026.BioRifle.BioCharge0'
    ChargeSounds(1)=Sound'UT2026.BioRifle.BioCharge1'
    ChargeSounds(2)=Sound'UT2026.BioRifle.BioCharge2'
    ChargeSounds(3)=Sound'UT2026.BioRifle.BioCharge3'
    ChargeSounds(4)=Sound'UT2026.BioRifle.BioCharge4'
    ChargeSounds(5)=Sound'UT2026.BioRifle.BioCharge5'
    ChargeSounds(6)=Sound'UT2026.BioRifle.BioCharge6'
    ChargeSounds(7)=Sound'UT2026.BioRifle.BioCharge7'
    ChargeSounds(8)=Sound'UT2026.BioRifle.BioCharge8'
    ChargeSounds(9)=Sound'UT2026.BioRifle.BioCharge9'
}
