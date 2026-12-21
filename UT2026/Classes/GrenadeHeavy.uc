//==============================================================================
//  Assault Rifle grenade with a stock rocket's damage: 90 at the center of the blast
//  (a direct hit) instead of 70, with the same 220 radius as rockets.
//  MaxSpeed 1800 (stock 1500), as AssaultGrenadeHeavy launches 20% faster.
//==============================================================================

class GrenadeHeavy extends Grenade;

// shock balls don't block projectiles (ShockProjectileNoBlock)
simulated function ProcessTouch(Actor Other, vector HitLocation)
{
    if ( ShockProjectileNoBlock(Other) != None )
        return;
    Super.ProcessTouch(Other, HitLocation);
}

defaultproperties
{
    Damage=90.000000
    MaxSpeed=1800.000000
}
