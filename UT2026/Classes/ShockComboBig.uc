//==============================================================================
//  ShockCombo effect ComboScale (1.5x) as big, for a combo set off on someone
//  else's shock ball (ShockProjectileNoBlock). Each client spawns the pieces
//  itself, as ShockCombo does, and scales them: particle sizes, growth,
//  speeds and spread for the emitters, the scale curve for the mesh effects,
//  plus the light and the physics force radius.
//
//  It's also tinted TintColor (red) without new textures: the particle
//  emitters' colors are multiplied by it, the mesh effects' skins are wrapped
//  in a ColorModifier of it, and the lights use a red hue.
//==============================================================================

class ShockComboBig extends ShockCombo;

var float ComboScale;
var color TintColor;
var byte TintLightHue;

// one ColorModifier per mesh effect skin, made once and reused by every combo
var ColorModifier SphereTint, VortexTint;

simulated event PostBeginPlay()
{
    local MeshEffect M;

    Super(Actor).PostBeginPlay();

    if ( Level.NetMode != NM_DedicatedServer )
    {
        ScaleEmitter(Spawn(class'ShockComboExpRing'));
        Flare = ShockComboFlare(ScaleEmitter(Spawn(class'ShockComboFlare')));
        ScaleEmitter(Spawn(class'ShockComboCore'));
        M = Spawn(class'ShockComboSphereDark');
        ScaleMeshEffect(M);
        if ( M != None )
        {
            if ( default.SphereTint == None )
                default.SphereTint = MakeTint(M.Skins[0]);
            M.Skins[0] = default.SphereTint;
        }
        M = Spawn(class'ShockComboVortex');
        ScaleMeshEffect(M);
        if ( M != None )
        {
            if ( default.VortexTint == None )
                default.VortexTint = MakeTint(M.Skins[0]);
            M.Skins[0] = default.VortexTint;
        }
        ScaleEmitter(Spawn(class'ShockComboWiggles'));
        ScaleEmitter(Spawn(class'ShockComboFlash'));
    }
}

simulated function ColorModifier MakeTint(Material M)
{
    local ColorModifier C;

    C = new(None) class'ColorModifier';
    C.Material = M;
    C.Color = TintColor;
    // leave the skin's own blending (additive FinalBlend, etc.) in charge
    C.AlphaBlend = false;
    return C;
}

simulated function byte TintByte(byte B, byte T)
{
    return byte(int(B) * int(T) / 255);
}

simulated function xEmitter ScaleEmitter(xEmitter E)
{
    local int i;

    if ( E != None )
    {
        E.mSizeRange[0] *= ComboScale;
        E.mSizeRange[1] *= ComboScale;
        E.mGrowthRate *= ComboScale;
        E.mSpeedRange[0] *= ComboScale;
        E.mSpeedRange[1] *= ComboScale;
        E.mPosDev *= ComboScale;
        for ( i = 0; i < 2; i++ )
        {
            E.mColorRange[i].R = TintByte(E.mColorRange[i].R, TintColor.R);
            E.mColorRange[i].G = TintByte(E.mColorRange[i].G, TintColor.G);
            E.mColorRange[i].B = TintByte(E.mColorRange[i].B, TintColor.B);
        }
        E.LightHue = TintLightHue;
    }
    return E;
}

simulated function ScaleMeshEffect(MeshEffect M)
{
    if ( M != None )
    {
        M.ScaleInterp.Start *= ComboScale;
        M.ScaleInterp.Mid *= ComboScale;
        M.ScaleInterp.End *= ComboScale;
        M.SetDrawScale(M.DrawScale * ComboScale);
    }
}

// ShockCombo's, with the flare's closing size and shrink scaled too
auto simulated state Combo
{
Begin:
    Sleep(0.9);
    if ( Flare != None )
    {
        Flare.mStartParticles = 2;
        Flare.mRegenRange[0] = 0.0;
        Flare.mRegenRange[1] = 0.0;
        Flare.mLifeRange[0] = 0.3;
        Flare.mLifeRange[1] = 0.3;
        Flare.mSizeRange[0] = 150 * ComboScale;
        Flare.mSizeRange[1] = 150 * ComboScale;
        Flare.mGrowthRate = -500 * ComboScale;
        Flare.mAttenKa = 0.9;
    }
    LightType = LT_None;
}

defaultproperties
{
    ComboScale=1.500000
    TintColor=(R=255,G=72,B=96,A=255)
    TintLightHue=0
    LightHue=0
    LightSaturation=60
    LightRadius=15.000000
    ForceRadius=450.000000
}
