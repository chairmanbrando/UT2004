//==============================================================================
//  Kill Celebrations: messages that celebrate kills.
//  - Kill distance (bDistance): "You killed X (37m)" on the killer's HUD, and "You were
//    killed by X! (37m)" on the victim's (KillDistanceVictimMessage).
//    The game's death message (xDeathMessage, every stock game type's but
//    Invasion's) becomes KillCelebrationsDeathMessage, whose "You killed"
//    line is KillDistanceMessage. Other death messages are left alone, and so
//    the line stays stock there. KillCelebrationsRules measures each kill and
//    sends the killer, and anyone spectating them, the line again with the
//    distance; it's a unique message, so it replaces the plain one. Off, the
//    death message is left stock.
//  - Rocketman (bRocketman): "Rocketman!" for killing an enemy with a rocket
//    while they're in the air, too high for a floor shot to reach them
//    (KillCelebrationsRules, RocketmanMessage).
//  - Air Bud (bAirBud): "Air Bud!" in green, the same for a flak shell
//    (AirBudMessage).
//  - Rocketboy (bRocketboy): "Rocketboy!" for a rocket kill from
//    RocketboyMeters or farther (RocketboyMessage).
//  - Help bro (bHelpBro): "Thanks I Could Help, Bro!" in light blue for one
//    Lightning Gun shot that kills two or more enemies (HelpBroMessage).
//  - Nice combo (bNiceCombo): "Nice combo!" in purple for a shock combo kill
//    while in the air and moving at NiceComboSpeed or more in any direction
//    (KillCelebrationsRules, NiceComboMessage).
//  - Worth it (bWorthIt): "Worth it!" instead for a nice combo kill that
//    killed its maker too.
//  - Oops (bOops): "Oops..." for any other blast (rocket, flak shell,
//    grenade, a combo made too slowly for "Worth it!") that killed an enemy
//    and its maker too (OopsMessage).
//  - Bombs (bBombs): "35-Bomb!" and so on, every 5 kills in a spree past
//    Wicked Sick (SpreeBombMessage).
//  - Humiliation (bHumiliation): "Humiliation!" in gold for a Shield Gun kill
//    (KillCelebrationsRules, HumiliationMessage).
//  - Smooch (bSmooch): "Smooch!" in blue for killing an enemy from 1m or
//    closer, by anything (KillCelebrationsRules, SmoochMessage).
//  - Overkill (bOverkill): "Overkill!" in blue for a killing hit that did
//    OverkillAmount or more past what it took (OverkillMessage).
//  - Gibbed (bGibbed): "Gibbed!" in red for a killing hit that blew the
//    enemy apart (GibbedMessage).
//  - Revenge (bRevenge): "Revenge!" in orange for killing the enemy who last
//    killed you, within RevengeSeconds of that death (RevengeMessage).
//  - Awards (bAwards): stock's announced-only Flak Monkey, Combo Whore, Head
//    Hunter and Road Rampage shown where spree messages go (AwardMessage).
//  - Multi-kill count (bMultiKillCount): "H O L Y  S H I T ! (9)", the top
//    multi-kill message with its kill count (KillCelebrationsDeathMessage).
//  - Headshot count (bHeadshotCount): "Head Shot!! (7)" from the second headshot kill on, by
//    stock's own count (HeadshotCountMessage).
//==============================================================================

class MutKillCelebrations extends Mutator;

var config bool bDistance;
var config bool bMultiKillCount;
var config bool bHeadshotCount;
var config bool bAwards;
var config bool bHumiliation;
var config bool bBombs;
var config bool bRocketman;
var config bool bAirBud;
var config bool bRocketboy;
var config int RocketboyMeters;
var config bool bHelpBro;
var config bool bNiceCombo;
var config int NiceComboSpeed;
var config bool bWorthIt;
var config bool bOops;
var config bool bSmooch;
var config bool bOverkill;
var config int OverkillAmount;
var config bool bGibbed;
var config bool bRevenge;
var config int RevengeSeconds;

var localized string MultiKillCountText, MultiKillCountDesc;
var localized string DistanceText, DistanceDesc, HeadshotCountText, HeadshotCountDesc, AwardsText, AwardsDesc;
var localized string HumiliationText, HumiliationDesc, BombsText, BombsDesc;
var localized string RocketmanText, RocketmanDesc, AirBudText, AirBudDesc,NiceComboText, NiceComboDesc, NiceComboSpeedText, NiceComboSpeedDesc, WorthItText, WorthItDesc, OopsText, OopsDesc, SmoochText, SmoochDesc;
var localized string OverkillText, OverkillDesc, OverkillAmountText, OverkillAmountDesc, GibbedText, GibbedDesc;
var localized string RevengeText, RevengeDesc, RevengeSecondsText, RevengeSecondsDesc;
var localized string RocketboyText, RocketboyDesc, RocketboyMetersText, RocketboyMetersDesc;
var localized string HelpBroText, HelpBroDesc;

function PostBeginPlay()
{
    local KillCelebrationsRules G;

    Super.PostBeginPlay();
    if ( Level.Game.DeathMessageClass == class'xDeathMessage' )
    {
        if ( bMultiKillCount )
            Level.Game.DeathMessageClass = class'KillCelebrationsMultiKillDeathMessage';
        else if ( bDistance )
            Level.Game.DeathMessageClass = class'KillCelebrationsDeathMessage';
    }

    G = Spawn(class'KillCelebrationsRules');
    G.bDistance = bDistance;
    G.bHeadshotCount = bHeadshotCount;
    G.bAwards = bAwards;
    G.bHumiliation = bHumiliation;
    G.bBombs = bBombs;
    G.bRocketman = bRocketman;
    G.bAirBud = bAirBud;
    G.bRocketboy = bRocketboy;
    G.RocketboyMeters = RocketboyMeters;
    G.bHelpBro = bHelpBro;
    G.bNiceCombo = bNiceCombo;
    G.NiceComboSpeed = NiceComboSpeed;
    G.bWorthIt = bWorthIt;
    G.bOops = bOops;
    G.bSmooch = bSmooch;
    G.bOverkill = bOverkill;
    G.OverkillAmount = OverkillAmount;
    G.bGibbed = bGibbed;
    G.bRevenge = bRevenge;
    G.RevengeSeconds = RevengeSeconds;
    if ( Level.Game.GameRulesModifiers == None )
        Level.Game.GameRulesModifiers = G;
    else
        Level.Game.GameRulesModifiers.AddGameRules(G);
}

static function FillPlayInfo(PlayInfo PlayInfo)
{
    Super.FillPlayInfo(PlayInfo);
    PlayInfo.AddSetting(default.RulesGroup, "bDistance", default.DistanceText, 0, 1, "Check");
    PlayInfo.AddSetting(default.RulesGroup, "bMultiKillCount", default.MultiKillCountText, 0, 1, "Check");
    PlayInfo.AddSetting(default.RulesGroup, "bHeadshotCount", default.HeadshotCountText, 0, 1, "Check");
    PlayInfo.AddSetting(default.RulesGroup, "bAwards", default.AwardsText, 0, 1, "Check");
    PlayInfo.AddSetting(default.RulesGroup, "bRocketman", default.RocketmanText, 0, 1, "Check");
    PlayInfo.AddSetting(default.RulesGroup, "bAirBud", default.AirBudText, 0, 1, "Check");
    PlayInfo.AddSetting(default.RulesGroup, "bRocketboy", default.RocketboyText, 0, 1, "Check");
    PlayInfo.AddSetting(default.RulesGroup, "RocketboyMeters", default.RocketboyMetersText, 0, 1, "Text", "3;1:999");
    PlayInfo.AddSetting(default.RulesGroup, "bHelpBro", default.HelpBroText, 0, 1, "Check");
    PlayInfo.AddSetting(default.RulesGroup, "bNiceCombo", default.NiceComboText, 0, 1, "Check");
    PlayInfo.AddSetting(default.RulesGroup, "NiceComboSpeed", default.NiceComboSpeedText, 0, 1, "Text", "4;0:9999");
    PlayInfo.AddSetting(default.RulesGroup, "bWorthIt", default.WorthItText, 0, 1, "Check");
    PlayInfo.AddSetting(default.RulesGroup, "bOops", default.OopsText, 0, 1, "Check");
    PlayInfo.AddSetting(default.RulesGroup, "bHumiliation", default.HumiliationText, 0, 1, "Check");
    PlayInfo.AddSetting(default.RulesGroup, "bBombs", default.BombsText, 0, 1, "Check");
    PlayInfo.AddSetting(default.RulesGroup, "bSmooch", default.SmoochText, 0, 1, "Check");
    PlayInfo.AddSetting(default.RulesGroup, "bOverkill", default.OverkillText, 0, 1, "Check");
    PlayInfo.AddSetting(default.RulesGroup, "OverkillAmount", default.OverkillAmountText, 0, 1, "Text", "3;1:999");
    PlayInfo.AddSetting(default.RulesGroup, "bGibbed", default.GibbedText, 0, 1, "Check");
    PlayInfo.AddSetting(default.RulesGroup, "bRevenge", default.RevengeText, 0, 1, "Check");
    PlayInfo.AddSetting(default.RulesGroup, "RevengeSeconds", default.RevengeSecondsText, 0, 1, "Text", "3;1:999");
}

static event string GetDescriptionText(string PropName)
{
    switch ( PropName )
    {
        case "bDistance":       return default.DistanceDesc;
        case "bMultiKillCount": return default.MultiKillCountDesc;
        case "bHeadshotCount":  return default.HeadshotCountDesc;
        case "bAwards":         return default.AwardsDesc;
        case "bRocketman":      return default.RocketmanDesc;
        case "bAirBud":         return default.AirBudDesc;
        case "bRocketboy":      return default.RocketboyDesc;
        case "RocketboyMeters": return default.RocketboyMetersDesc;
        case "bHelpBro":        return default.HelpBroDesc;
        case "bNiceCombo":      return default.NiceComboDesc;
        case "NiceComboSpeed":  return default.NiceComboSpeedDesc;
        case "bWorthIt":        return default.WorthItDesc;
        case "bOops":           return default.OopsDesc;
        case "bHumiliation":    return default.HumiliationDesc;
        case "bBombs":          return default.BombsDesc;
        case "bSmooch":         return default.SmoochDesc;
        case "bOverkill":       return default.OverkillDesc;
        case "OverkillAmount":  return default.OverkillAmountDesc;
        case "bGibbed":         return default.GibbedDesc;
        case "bRevenge":        return default.RevengeDesc;
        case "RevengeSeconds":  return default.RevengeSecondsDesc;
    }
    return Super.GetDescriptionText(PropName);
}

defaultproperties
{
    bDistance=True
    bMultiKillCount=True
    bHeadshotCount=True
    bAwards=True
    bRocketman=True
    bAirBud=True
    bRocketboy=True
    RocketboyMeters=50
    bHelpBro=True
    bNiceCombo=True
    NiceComboSpeed=790
    bWorthIt=True
    bOops=True
    bHumiliation=True
    bBombs=True
    bSmooch=True
    bOverkill=True
    OverkillAmount=100
    bGibbed=True
    bRevenge=True
    RevengeSeconds=15
    MultiKillCountText="Holy Shit Count"
    MultiKillCountDesc="Adds your multi-kill's kill count to 'Holy Shit!' (or 'Ludicrous!' without mature language)."
    DistanceText="Kill Distances"
    DistanceDesc="Adds how far away your victim or killer was to the 'You killed' and 'You were killed by' messages."
    HeadshotCountText="Headshot Count"
    HeadshotCountDesc="Adds your headshot kill total for the match to 'Head Shot!!' from the second one on."
    AwardsText="Award Messages"
    AwardsDesc="Shows 'Head Hunter!', 'Flak Monkey!' and the like where killing spree messages go when you earn them, plus some new ones for other weapons."
    RocketmanText="Rocketman Kills"
    RocketmanDesc="'Rocketman!' for killing an enemy with a rocket while they're in the air. They must be too high for a rocket hitting the floor below them to have reached them (about 3.4m), so it takes a direct hit or a wall beside them."
    AirBudText="Air Bud Kills"
    RocketboyText="Rocketboy Kills"
    RocketboyDesc="'Rocketboy!' for killing an enemy with a rocket from far away."
    RocketboyMetersText="Rocketboy Distance"
    HelpBroText="Help Bro Kills"
    HelpBroDesc="'Thanks I Could Help, Bro!' for one Lightning Gun shot that kills two or more enemies, with its beam, its branches or both."
    RocketboyMetersDesc="How far away, in meters, a rocket kill must be for 'Rocketboy!'."
    AirBudDesc="'Air Bud!' for killing an enemy with a flak shell while they're in the air. As with 'Rocketman!', a shell hitting the floor below them can't count."
    NiceComboText="Nice Combo Kills"
    NiceComboDesc="'Nice combo!' for a shock combo kill while you're in the air and moving fast."
    NiceComboSpeedText="Nice Combo Speed"
    NiceComboSpeedDesc="How fast you must be moving, in any direction, for 'Nice combo!'. Running is 440."
    WorthItText="Worth It Kills"
    WorthItDesc="'Worth it!' for a nice combo (in the air and moving fast) that kills an enemy and you too."
    OopsText="Oops Kills"
    OopsDesc="'Oops...' for any other blast, like a rocket, a flak shell or a slow shock combo, that kills an enemy and you too."
    BombsText="Spree Bombs"
    BombsDesc="'35-Bomb!', '40-Bomb!' and so on, every 5 kills in a spree past Wicked Sick, where the stock spree messages stop."
    HumiliationText="Humiliation Kills"
    HumiliationDesc="'Humiliation!' for killing an enemy with the Shield Gun."
    SmoochText="Smooch Kills"
    SmoochDesc="'Smooch!' for killing an enemy from 1m or closer, with anything."
    OverkillText="Overkill Kills"
    OverkillDesc="'Overkill!' for killing an enemy with a hit that did far more damage than it took."
    OverkillAmountText="Overkill Damage"
    OverkillAmountDesc="How much damage past what it took the killing hit must do for 'Overkill!'."
    GibbedText="Gibbed Kills"
    GibbedDesc="'Gibbed!' for killing an enemy with a hit that blows them apart."
    RevengeText="Revenge Kills"
    RevengeDesc="'Revenge!' for killing the enemy who last killed you, soon after they did."
    RevengeSecondsText="Revenge Time"
    RevengeSecondsDesc="How many seconds after your death you have to kill your killer for 'Revenge!'."
    GroupName="KillCelebrations"
    FriendlyName="Kill Celebrations"
    Description="Celebrates kills, stupid deaths, and various other details. Details: https://github.com/chairmanbrando/UT2004/blob/main/KillCelebrations/README.md"
    bAddToServerPackages=True
}
