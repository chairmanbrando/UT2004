//==============================================================================
//  A thrown shard tinted green, as Quake 3's armor shards (MutArmorReward's
//  bQuakeColors, which ArmorRewardRules throws these for). The stock gold core
//  (ShieldFinal) wrapped in a ColorModifier of TintColor, made once on each
//  client and kept for every shard; the glass shell is left clear.
//==============================================================================

class GreenArmorShard extends ArmorShardPickup
    notplaceable;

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
    TintColor=(R=0,G=255,B=0,A=127)
}
