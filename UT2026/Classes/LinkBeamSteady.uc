//==============================================================================
//  Link Gun beam effect with its wobble scaled down by WiggleScale. Stock Tick
//  runs as is; its amplitudes (the main beam's and the child beams') are scaled
//  after it each frame, before the beam draws. The main beam's own unscaled
//  amplitude is kept in RawAmplitude and handed back to stock Tick, so its
//  decay and the wobble that moving and turning add work as stock, just
//  smaller. Stock's child beams wobble at least 4 per child (the yellow
//  multi-link beams most), whatever the main beam does; that's scaled too.
//==============================================================================

class LinkBeamSteady extends LinkBeamEffect;

var float WiggleScale;      // 1 is stock
var float RawAmplitude;     // the main beam's amplitude as stock Tick left it

simulated function Tick(float dt)
{
    local int c;

    mWaveAmplitude = RawAmplitude;
    Super.Tick(dt);
    if ( bDeleteMe )
        return;
    RawAmplitude = mWaveAmplitude;
    mWaveAmplitude = RawAmplitude * WiggleScale;
    for ( c = 0; c < NumChildren; c++ )
        if ( Child[c] != None )
            Child[c].mWaveAmplitude *= WiggleScale;
}

defaultproperties
{
    WiggleScale=0.200000
}
