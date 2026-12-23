//==============================================================================
//  The 100 shield pack tinted red, as Quake 3's red armor (MutArmorReward's
//  bQuakeColors, which puts it on the 100 shield's bases). Stock's materials,
//  each wrapped in a ColorModifier (MakeTint): the gold core (ShieldFinal) and
//  the swirl around it (ShieldPanFinal) in TintColor, and the glass shell
//  (FinalHealthGlass) in GlassColor. The core's tint multiplies its gold, so
//  it can only take colour out; the glass brightens what's behind it, so its
//  tint adds colour over the core. White leaves a layer stock's. The tints
//  are made once on each client, and kept for every pack.
//==============================================================================

class RedSuperShieldPack extends SuperShieldPack
    notplaceable;

#exec OBJ LOAD FILE=PickupSkins.utx

var color TintColor, GlassColor;
var Material CoreTint, SwirlTint, GlassTint;

// M wrapped in a ColorModifier of C, or M itself for white
static function Material MakeTint(Material M, color C)
{
    local ColorModifier T;

    if ( C.R == 255 && C.G == 255 && C.B == 255 )
        return M;
    T = new(None) class'ColorModifier';
    T.Material = M;
    T.Color = C;
    // leave the skin's own blending (the swirl's additive FinalBlend) in charge
    T.AlphaBlend = false;
    return T;
}

simulated function PostBeginPlay()
{
    Super.PostBeginPlay();
    if ( Level.NetMode == NM_DedicatedServer )
        return;
    if ( default.CoreTint == None )
    {
        default.CoreTint = MakeTint(FinalBlend'PickupSkins.Shaders.ShieldFinal', TintColor);
        default.SwirlTint = MakeTint(FinalBlend'PickupSkins.Shaders.ShieldPanFinal', TintColor);
        default.GlassTint = MakeTint(FinalBlend'PickupSkins.Shaders.FinalHealthGlass', GlassColor);
    }
    Skins[0] = default.CoreTint;
    Skins[1] = default.SwirlTint;
    Skins[2] = default.GlassTint;
}

defaultproperties
{
    TintColor=(R=255,G=255,B=255,A=255)
    GlassColor=(R=255,G=0,B=0,A=255)
}
