//==============================================================================
//  Bio Rifle primary fire that launches BioGlobPass. With goop charged by the
//  alt-fire (BioChargedFirePass), it launches that load as one charged glob
//  instead, using no more ammo (the charging used it). Used by UT26BioRifle.
//==============================================================================

class BioFirePass extends BioFire;

var int ChargedLoad;	// goop in the glob being fired; 0 for a normal shot

// the alt-fire holding a load for this mode to fire; None for bots, whose
// alt-fire fires its own (UT26BioRifle.bStockFire)
function BioChargedFirePass ChargeMode()
{
    if ( UT26BioRifle(Weapon) != None && UT26BioRifle(Weapon).bStockFire )
        return None;
    return BioChargedFirePass(Weapon.GetFireMode(1));
}

simulated function bool AllowFire()
{
    return ( (ChargeMode() != None && ChargeMode().GoopLoad > 0) || Super.AllowFire() );
}

event ModeDoFire()
{
    local BioChargedFirePass C;

    C = ChargeMode();
    if ( C != None && C.GoopLoad > 0 )
    {
        ChargedLoad = C.GoopLoad;
        Load = 0;
    }

    Super.ModeDoFire();

    if ( ChargedLoad > 0 )
    {
        C.GoopLoad = 0;
        ChargedLoad = 0;
        if ( Weapon.AmmoAmount(ThisModeNum) <= 0 )
            Weapon.OutOfAmmo();
    }
}

// BioChargedFire's for a charged shot
function projectile SpawnProjectile(Vector Start, Rotator Dir)
{
    local BioGlob Glob;

    if ( ChargedLoad == 0 )
        return Super.SpawnProjectile(Start, Dir);

    Glob = BioGlob(Weapon.Spawn(ProjectileClass,,, Start, Dir));
    if ( Glob != None )
    {
        Glob.Damage *= DamageAtten;
        Glob.SetGoopLevel(ChargedLoad);
        Glob.AdjustSpeed();
    }
    return Glob;
}

defaultproperties
{
    ProjectileClass=Class'UT2026.BioGlobPass'
}
