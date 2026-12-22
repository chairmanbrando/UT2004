//==============================================================================
//  The 100 shield pack tinted red, as Quake 3's red armor (MutArmorReward's
//  bQuakeColors, which puts it on the 100 shield's bases). Stock's materials,
//  each wrapped in a ColorModifier of TintColor: the gold core (ShieldFinal)
//  and the swirl around it (ShieldPanFinal); the glass shell is left clear.
//  The tints are made once on each client, and kept for every pack.
//==============================================================================

class RedSuperShieldPack extends SuperShieldPack
    notplaceable;

#exec OBJ LOAD FILE=PickupSkins.utx

var color TintColor;
var ColorModifier CoreTint, SwirlTint;

static function ColorModifier MakeTint(Material M, color C)
{
    local ColorModifier T;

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
        default.CoreTint = MakeTint(FinalBlend'PickupSkins.Shaders.ShieldFinal', TintColor);
    if ( default.SwirlTint == None )
        default.SwirlTint = MakeTint(FinalBlend'PickupSkins.Shaders.ShieldPanFinal', TintColor);
    Skins[0] = default.CoreTint;
    Skins[1] = default.SwirlTint;
}

defaultproperties
{
    TintColor=(R=255,G=0,B=0,A=127)
}
