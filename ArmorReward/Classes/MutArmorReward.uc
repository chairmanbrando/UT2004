//==============================================================================
//  Armor Reward: a player killed by another throws the armor they died without
//  using out as little shield shards, like Adrenaline Reward's adrenaline.
//  - Each shard is worth ShardAmount; one is thrown per ShardAmount of the
//    ThrowPercent (10-100) of their armor thrown. The rest is lost.
//  - Shards stay MyLifeSpan seconds after landing, then fade out
//    (ArmorShardPickup). The throwing is ArmorRewardRules'.
//  - bQuakeColors: the 100 shield is red (RedSuperShieldPack), the 50 yellow
//    (YellowShieldPack), both swapped in here, and the shards are green
//    (GreenArmorShard), as in Quake 3. Stock textures, tinted.
//==============================================================================

class MutArmorReward extends Mutator;

var config int ShardAmount;     // armor per shard, 1-25
var config int MyLifeSpan;      // seconds a shard stays after landing (dropped weapons: 8)
var config int ThrowPercent;    // percent of a fragged player's armor thrown, 10-100
var config bool bQuakeColors;   // red 100 shield, green shards

var localized string AmountText, AmountDesc, LifeSpanText, LifeSpanDesc, PercentText, PercentDesc;
var localized string ColorsText, ColorsDesc;

function PostBeginPlay()
{
    local ArmorRewardRules Rules;

    Super.PostBeginPlay();
    Rules = Spawn(class'ArmorRewardRules');
    Rules.Mut = self;
    if ( Level.Game.GameRulesModifiers == None )
        Level.Game.GameRulesModifiers = Rules;
    else
        Level.Game.GameRulesModifiers.AddGameRules(Rules);
}

// The shield packs' bases (ShieldCharger, SuperShieldCharger, and any other)
// spawn the tinted ones instead; they spawn theirs after this, in their
// PostBeginPlay. A 50 shield placed in the map without a base is replaced; it
// has its path marker already (one a base spawns gets its own later), which
// tells them apart, and ReplaceWith hands it to the new one.
function bool CheckReplacement(Actor Other, out byte bSuperRelevant)
{
    if ( !bQuakeColors )
        return true;
    if ( xPickupBase(Other) != None )
    {
        if ( xPickupBase(Other).PowerUp == class'SuperShieldPack' )
            xPickupBase(Other).PowerUp = class'RedSuperShieldPack';
        else if ( xPickupBase(Other).PowerUp == class'ShieldPack' )
            xPickupBase(Other).PowerUp = class'YellowShieldPack';
    }
    else if ( Other.Class == class'ShieldPack' && Pickup(Other).MyMarker != None )
    {
        ReplaceWith(Other, string(class'YellowShieldPack'));
        return false;
    }
    return true;
}

function int GetShardAmount()
{
    return Clamp(ShardAmount, 1, 25);
}

function int GetThrowPercent()
{
    return Clamp(ThrowPercent, 10, 100);
}

static function FillPlayInfo(PlayInfo PlayInfo)
{
    Super.FillPlayInfo(PlayInfo);
    PlayInfo.AddSetting(default.RulesGroup, "ShardAmount", default.AmountText, 0, 1, "Text", "2;1:25");
    PlayInfo.AddSetting(default.RulesGroup, "MyLifeSpan", default.LifeSpanText, 0, 0, "Text", "8;3:30");
    PlayInfo.AddSetting(default.RulesGroup, "ThrowPercent", default.PercentText, 0, 1, "Text", "3;10:100");
    PlayInfo.AddSetting(default.RulesGroup, "bQuakeColors", default.ColorsText, 0, 1, "Check");
}

static event string GetDescriptionText(string PropName)
{
    switch ( PropName )
    {
        case "ShardAmount":     return default.AmountDesc;
        case "MyLifeSpan":      return default.LifeSpanDesc;
        case "ThrowPercent":    return default.PercentDesc;
        case "bQuakeColors":    return default.ColorsDesc;
    }
    return Super.GetDescriptionText(PropName);
}

defaultproperties
{
    ShardAmount=5
    MyLifeSpan=8
    ThrowPercent=100
    bQuakeColors=False
    AmountText="Armor Per Shard"
    AmountDesc="How much armor each shard is worth, 1-25. A fragged player throws one per this many points of their unused armor."
    LifeSpanText="Seconds Shards Stay"
    LifeSpanDesc="Seconds thrown shards stay on the ground before fading out. Dropped weapons stay 8."
    PercentText="Percent Of Armor Thrown"
    PercentDesc="How much of a fragged player's unused armor is thrown out as shards, 10-100 percent. The rest is lost."
    ColorsText="Quake 3 Armor Colors"
    ColorsDesc="The 100 shield pack is tinted red, the 50 yellow and thrown shards green, as Quake 3's armors are."
    FriendlyName="Armor Reward"
    Description="The armor a fragged player died without using is thrown from their body as little shield shards. Details: https://github.com/chairmanbrando/UT2004/blob/main/ArmorReward/README.md"
    GroupName="ArmorReward"
}