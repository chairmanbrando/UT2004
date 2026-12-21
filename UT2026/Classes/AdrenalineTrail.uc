//==============================================================================
//  The speed combo's foot trail, shown by AdrenalineSpeed on players at 100
//  adrenaline. Without the stock 60 second lifespan, which clients apply to
//  their own copy too; AdrenalineSpeed removes it.
//  A fifth as long: particles last a fifth as long (0.13s, stock 0.65), and
//  are emitted 4x as often and shrink 5x as fast, so the ribbon keeps its
//  smoothness and taper. AdrenalineTrailMax is the longer one at max
//  adrenaline.
//==============================================================================

class AdrenalineTrail extends SpeedTrail;

defaultproperties
{
    mLifeRange(0)=0.130000
    mLifeRange(1)=0.130000
    mRegenRange(0)=40.000000
    mRegenRange(1)=40.000000
    mGrowthRate=-60.000000
    LifeSpan=0.000000
}
