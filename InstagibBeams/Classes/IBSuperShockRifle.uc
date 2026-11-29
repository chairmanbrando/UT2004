//==============================================================================
//  The instagib rifle, firing IBSuperShockBeamFire. Swapped in by
//  InstagibBeamsMutator; instagib keeps it, being a SuperShockRifle.
//==============================================================================

class IBSuperShockRifle extends SuperShockRifle
    HideDropDown
    CacheExempt;

// the shock overlays made before anyone dies (IBShockHit)
simulated function PostBeginPlay()
{
    Super.PostBeginPlay();
    class'IBShockHit'.static.Get(self);
}

defaultproperties
{
    FireModeClass(0)=Class'InstagibBeams.IBSuperShockBeamFire'
    FireModeClass(1)=Class'InstagibBeams.IBSuperShockBeamFire'
}
