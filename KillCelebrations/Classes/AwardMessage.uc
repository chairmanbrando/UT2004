//==============================================================================
//  Stock's kill-count awards, which stock only announces, shown as text where
//  the killing spree messages go, and like them: "Head Hunter!" etc. The
//  text is the end-of-match stats screen's (DMStatsScreen), so it follows the
//  player's localization. Switch: 0 Flak Monkey, 1 Combo Whore, 2 Head
//  Hunter, 3 Road Rampage; 4 on are KillCelebrationsRules' own, for kills by
//  its AwardTypes, with no announcer line.
//==============================================================================

class AwardMessage extends CriticalEventPlus;

var localized string AwardStrings[5];

static function string GetString(
    optional int Switch,
    optional PlayerReplicationInfo RelatedPRI_1,
    optional PlayerReplicationInfo RelatedPRI_2,
    optional Object OptionalObject
    )
{
    switch ( Switch )
    {
        case 0: return class'DMStatsScreen'.default.FlakMonkey;
        case 1: return class'DMStatsScreen'.default.ComboWhore;
        case 2: return class'DMStatsScreen'.default.HeadHunter;
        case 3: return class'DMStatsScreen'.default.RoadRampage;
    }
    if ( Switch >= 4 && Switch < 4 + ArrayCount(default.AwardStrings) )
        return default.AwardStrings[Switch - 4];
    return "";
}

// as big as the spree messages are for your own spree
static function int GetFontSize( int Switch, PlayerReplicationInfo RelatedPRI1, PlayerReplicationInfo RelatedPRI2, PlayerReplicationInfo LocalPlayer )
{
    return 2;
}

defaultproperties
{
    AwardStrings(0)="Goober!"
    AwardStrings(1)="Hitscammer!"
    AwardStrings(2)="Vietnam!"
    AwardStrings(3)="Elton John!"
    AwardStrings(4)="This ain't Quake 3!"
}