//==============================================================================
//  Assault Rifle grenade fire that launches GrenadeHeavy. The stock
//  SpawnProjectile hardcodes class'Grenade', so it's overridden to use
//  ProjectileClass. Grenades leave 20% faster than stock (1020-1920 by charge,
//  stock 850-1600, over the same 1 second). They add the shooter's speed along
//  the aim, as stock, only without UT2026Mutator.bARGrenadesIgnoreSpeed.
//==============================================================================

class AssaultGrenadeHeavy extends AssaultGrenade;

function projectile SpawnProjectile(Vector Start, Rotator Dir)
{
    local Grenade g;
    local vector X, Y, Z;
    local float pawnSpeed;

    g = Grenade(Weapon.Spawn(ProjectileClass, instigator,, Start, Dir));
    if (g != None)
    {
        if ( !class'UT2026Mutator'.default.bARGrenadesIgnoreSpeed )
        {
            Weapon.GetViewAxes(X,Y,Z);
            pawnSpeed = X dot Instigator.Velocity;
        }

        if ( Bot(Instigator.Controller) != None )
            g.Speed = mHoldSpeedMax;
        else
            g.Speed = mHoldSpeedMin + HoldTime*mHoldSpeedGainPerSec;
        g.Speed = FClamp(g.Speed, mHoldSpeedMin, mHoldSpeedMax);
        g.Speed = pawnSpeed + g.Speed;
        g.Velocity = g.Speed * Vector(Dir);

        g.Damage *= DamageAtten;
    }
    return g;
}

defaultproperties
{
    mHoldSpeedMin=1020.000000
    mHoldSpeedMax=1920.000000
    mHoldSpeedGainPerSec=900.000000
    ProjectileClass=Class'UT2026.GrenadeHeavy'
}
