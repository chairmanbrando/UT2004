//==============================================================================
//  Mine Layer primary. Mines leave 20% faster (SpeedScale; 960, stock 800)
//  along the aim. The red and blue mine classes are picked by team in
//  ONSMineThrowFire.SpawnProjectile, so the extra is added here rather than in
//  a subclass. Stock mines also add the thrower's whole velocity
//  (ONSMineProjectile.PostBeginPlay, on the server only; clients are sent the
//  result), so running, jumping or falling flings them off where you aimed.
//  With UT2026Mutator.bMinesIgnoreSpeed, that's taken back off right after the
//  spawn, before the mine first replicates.
//==============================================================================

class MineThrowFireStill extends ONSMineThrowFire;

var float SpeedScale;   // launch speed along the aim, as a multiple of the mine's own

function Projectile SpawnProjectile(Vector Start, Rotator Dir)
{
    local Projectile P;

    P = Super.SpawnProjectile(Start, Dir);
    if ( P == None )
        return None;
    P.Velocity += Vector(Dir) * P.Speed * (SpeedScale - 1);
    if ( class'UT2026Mutator'.default.bMinesIgnoreSpeed && Instigator != None )
        P.Velocity -= Instigator.Velocity;
    return P;
}

defaultproperties
{
    SpeedScale=1.200000
}
