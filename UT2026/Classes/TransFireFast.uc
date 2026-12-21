//==============================================================================
//  Translocator fire whose disc flies faster, by UT2026Mutator's
//  TranslocatorSpeed setting (1.0-2.0x the stock 1200). The disc's Speed
//  and launch velocity are scaled right after it spawns; bots aim their throws
//  with the disc's Speed (TransLauncher), so they use the scaled value.
//  Projectiles are only spawned on the server, which owns the setting.
//==============================================================================

class TransFireFast extends TransFire;

function projectile SpawnProjectile(Vector Start, Rotator Dir)
{
    local Projectile P;
    local float Scale;

    P = Super.SpawnProjectile(Start, Dir);
    if ( TransBeacon(P) != None )
    {
        Scale = FClamp(class'UT2026Mutator'.default.TranslocatorSpeed, 1.0, 2.0);
        P.Speed *= Scale;
        P.Velocity *= Scale;
    }
    return P;
}

defaultproperties
{
}
