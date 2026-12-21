//==============================================================================
//  Flak chunk that flies 20% faster (3000, stock 2500; MaxSpeed 3240, stock
//  2700). Fired by FlakFireFast.
//==============================================================================

class FlakChunkFast extends FlakChunk;

// shock balls don't block projectiles (ShockProjectileNoBlock)
simulated function ProcessTouch(Actor Other, vector HitLocation)
{
    if ( ShockProjectileNoBlock(Other) != None )
        return;
    Super.ProcessTouch(Other, HitLocation);
}

defaultproperties
{
    Bounces=2
    Speed=3000.000000
    MaxSpeed=3240.000000
}
