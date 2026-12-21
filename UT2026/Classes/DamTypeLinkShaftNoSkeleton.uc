//==============================================================================
//  The Link Gun beam's damage type without the skeleton death: stock's
//  (bSkeletize) swaps the corpse to a skeleton mesh (xPawn.PlayDying), which
//  hitches the first time one appears and whose ragdoll often falls through
//  the floor. A subclass, so kill messages, weapon stats and other checks for
//  the beam's damage (ClassIsChildOf) treat it as the stock one.
//==============================================================================

class DamTypeLinkShaftNoSkeleton extends DamTypeLinkShaft;

defaultproperties
{
    bSkeletize=False
}
