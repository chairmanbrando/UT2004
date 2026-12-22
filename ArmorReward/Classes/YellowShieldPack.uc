//==============================================================================
//  The 50 shield pack tinted yellow, as Quake 3's yellow armor (MutArmorReward's
//  bQuakeColors, which puts it on the 50 shield's bases and in place of ones
//  placed in the map). The stock gold core (ShieldFinal) wrapped in a
//  ColorModifier of TintColor, made once on each client and kept for every
//  pack; the glass shell is left clear. A tint only multiplies, so it can take
//  colour out of the gold (its blue and some red) but not add any.
//==============================================================================

class YellowShieldPack extends ShieldPack;

#exec OBJ LOAD FILE=PickupSkins.utx

var color TintColor;
var ColorModifier CoreTint;

simulated function PostBeginPlay()
{
    Super.PostBeginPlay();
    if ( Level.NetMode == NM_DedicatedServer )
        return;
    if ( default.CoreTint == None )
        default.CoreTint = class'RedSuperShieldPack'.static.MakeTint(FinalBlend'PickupSkins.Shaders.ShieldFinal', TintColor);
    Skins[0] = default.CoreTint;
}

defaultproperties
{
    TintColor=(R=255,G=255,B=0,A=127)
}
