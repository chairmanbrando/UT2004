//==============================================================================
//  The zoom instagib rifle, firing IBZoomSuperShockBeamFire. Swapped in by
//  InstagibBeamsMutator; instagib keeps it, being a ZoomSuperShockRifle.
//==============================================================================

class IBZoomSuperShockRifle extends ZoomSuperShockRifle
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
    ArrowColor=(R=255,A=96)
    FireModeClass(0)=Class'InstagibBeams.IBZoomSuperShockBeamFire'
}
