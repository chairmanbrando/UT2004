//==============================================================================
//  Armor Reward: a player killed by another throws the armor they died without
//  using out as little shield shards, like Adrenaline Reward's adrenaline.
//  - Each shard is worth ShardAmount; one is thrown per ShardAmount of the
//    ThrowPercent (10-100) of their armor thrown. The rest is lost.
//  - Shards stay MyLifeSpan seconds after landing, then fade out
//    (ArmorShardPickup). The throwing is ArmorRewardRules'.
//==============================================================================

class MutArmorReward extends Mutator;

var config int ShardAmount;     // armor per shard, 1-25
var config int MyLifeSpan;      // seconds a shard stays after landing (dropped weapons: 8)
var config int ThrowPercent;    // percent of a fragged player's armor thrown, 10-100

var localized string AmountText, AmountDesc, LifeSpanText, LifeSpanDesc, PercentText, PercentDesc;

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
}

static event string GetDescriptionText(string PropName)
{
    switch ( PropName )
    {
        case "ShardAmount":     return default.AmountDesc;
        case "MyLifeSpan":      return default.LifeSpanDesc;
        case "ThrowPercent":    return default.PercentDesc;
    }
    return Super.GetDescriptionText(PropName);
}

defaultproperties
{
    ShardAmount=5
    MyLifeSpan=8
    ThrowPercent=100
    AmountText="Armor Per Shard"
    AmountDesc="How much armor each shard is worth, 1-25. A fragged player throws one per this many points of their unused armor."
    LifeSpanText="Seconds Shards Stay"
    LifeSpanDesc="Seconds thrown shards stay on the ground before fading out. Dropped weapons stay 8."
    PercentText="Percent Of Armor Thrown"
    PercentDesc="How much of a fragged player's unused armor is thrown out as shards, 10-100 percent. The rest is lost."
    FriendlyName="Armor Reward"
    Description="The armor a fragged player died without using is thrown from their body as little shield shards. Details: https://github.com/chairmanbrando/UT2004/blob/main/ArmorReward/README.md"
    GroupName="ArmorReward"
}