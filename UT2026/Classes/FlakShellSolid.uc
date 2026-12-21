//==============================================================================
//  Flak Cannon alt-fire shell without the 6 random FlakChunks it normally
//  spawns on exploding (they made its damage inconsistent), and with 1.5x
//  explosion momentum to compensate. Flies 20% faster (1440, stock 1200).
//==============================================================================

class FlakShellSolid extends FlakShell;

simulated function Explode(vector HitLocation, vector HitNormal)
{
    if ( Role == ROLE_Authority )
        HurtRadius(damage, 220, MyDamageType, MomentumTransfer, HitLocation);
    Destroy();
}

// shock balls don't block projectiles (ShockProjectileNoBlock)
simulated function ProcessTouch(Actor Other, vector HitLocation)
{
    if ( ShockProjectileNoBlock(Other) != None )
        return;
    Super.ProcessTouch(Other, HitLocation);
}

defaultproperties
{
    Damage=100.000000
    Speed=1440.000000
    MomentumTransfer=112500.000000
}
