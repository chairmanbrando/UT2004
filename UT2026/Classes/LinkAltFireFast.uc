//==============================================================================
//  Link Gun primary fire (stock class name LinkAltFire) that launches
//  LinkProjectileFast. The stock SpawnProjectile hardcodes LinkProjectile,
//  so it's overridden to use ProjectileClass.
//==============================================================================

class LinkAltFireFast extends LinkAltFire;

function Projectile SpawnProjectile(Vector Start, Rotator Dir)
{
    local LinkProjectile Proj;

    Start += Vector(Dir) * 10.0 * LinkGun(Weapon).Links;
    Proj = LinkProjectile(Weapon.Spawn(ProjectileClass,,, Start, Dir));
    if ( Proj != None )
    {
        Proj.Links = LinkGun(Weapon).Links;
        Proj.LinkAdjust();
    }
    return Proj;
}

defaultproperties
{
    AmmoPerFire=1
    FireRate=0.150000
    ProjectileClass=Class'UT2026.LinkProjectileFast'
}
