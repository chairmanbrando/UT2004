//==============================================================================
//  Link Gun beam (the alt-fire; stock class name LinkFire) that hits 1.5x as
//  often and imparts no momentum. Each hit also consumes ammo, so ammo use is
//  1.5x too. The beam wobbles some amount less than stock (LinkBeamSteady).
//  Its kills leave a normal corpse, not a skeleton (DamTypeLinkShaftNoSkeleton).
//==============================================================================

class LinkFireFast extends LinkFire;

defaultproperties
{
    BeamEffectClass=Class'UT2026.LinkBeamSteady'
    DamageType=Class'UT2026.DamTypeLinkShaftNoSkeleton'
    FireRate=0.080000
    MomentumTransfer=0.000000
    TraceRange=1000.000000
}
