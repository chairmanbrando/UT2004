//==============================================================================
//  A thrown shard tinted green, as Quake 3's armor shards (MutArmorReward's
//  bQuakeColors, which ArmorRewardRules throws these for). The stock gold core
//  (ShieldFinal) and the glass shell around it (FinalHealthGlass) each wrapped
//  in a ColorModifier, of TintColor and GlassColor (RedSuperShieldPack.MakeTint,
//  which says how each tints). Made once on each client, and kept for every
//  shard.
//==============================================================================

class GreenArmorShard extends ArmorShardPickup
    notplaceable;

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
    GlassColor=(R=0,G=255,B=0,A=255)
}
