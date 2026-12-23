//==============================================================================
//  The 50 shield pack tinted yellow, as Quake 3's yellow armor (MutArmorReward's
//  bQuakeColors, which puts it on the 50 shield's bases and in place of ones
//  placed in the map). The stock gold core (ShieldFinal) and the glass shell
//  around it (FinalHealthGlass) each wrapped in a ColorModifier, of TintColor
//  and GlassColor (RedSuperShieldPack.MakeTint, which says how each tints).
//  The core's gold is near yellow already, and a tint there can only take
//  colour out, so the glass's adds the yellow. Made once on each client, and
//  kept for every pack.
//==============================================================================

class YellowShieldPack extends ShieldPack;

#exec OBJ LOAD FILE=PickupSkins.utx

var color TintColor, GlassColor;
var Material CoreTint, GlassTint;

simulated function PostBeginPlay()
{
    Super.PostBeginPlay();
    if ( Level.NetMode == NM_DedicatedServer )
        return;
    if ( default.CoreTint == None )
    {
        default.CoreTint = class'RedSuperShieldPack'.static.MakeTint(FinalBlend'PickupSkins.Shaders.ShieldFinal', TintColor);
        default.GlassTint = class'RedSuperShieldPack'.static.MakeTint(FinalBlend'PickupSkins.Shaders.FinalHealthGlass', GlassColor);
    }
    Skins[0] = default.CoreTint;
    Skins[1] = default.GlassTint;
}

defaultproperties
{
    TintColor=(R=255,G=255,B=255,A=255)
    GlassColor=(R=255,G=255,B=0,A=255)
}
