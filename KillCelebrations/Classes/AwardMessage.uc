//==============================================================================
//  Stock's kill-count awards, which stock only announces, shown as text where
//  the killing spree messages go, and like them: "Head Hunter!" etc. The
//  text is the end-of-match stats screen's (DMStatsScreen), so it follows the
//  player's localization. Switch: 0 Flak Monkey, 1 Combo Whore, 2 Head
//  Hunter, 3 Road Rampage; 4 on are KillCelebrationsRules' own, for kills by
//  its AwardTypes, with no announcer line. BelowSpree more (100) is the same,
//  a line lower, for a kill that also brought a spree message, which shows
//  in the same place.
//==============================================================================

class AwardMessage extends CriticalEventPlus;

var localized string AwardStrings[7];
var int BelowSpree;          // added to the switch: shown a line lower
var float BelowSpreeOffset;  // how much lower, as a fraction of the screen
var localized string MackFlonkey;   // Flak Monkey's, this often
var float FlonkeyChance;

static function string GetString(
    optional int Switch,
    optional PlayerReplicationInfo RelatedPRI_1,
    optional PlayerReplicationInfo RelatedPRI_2,
    optional Object OptionalObject
    )
{
    local int Award;

    Award = Switch % default.BelowSpree;
    switch ( Award )
    {
        case 0:
            if ( FRand() < default.FlonkeyChance )
                return default.MackFlonkey;
            return class'DMStatsScreen'.default.FlakMonkey;
        case 1: return class'DMStatsScreen'.default.ComboWhore;
        case 2: return class'DMStatsScreen'.default.HeadHunter;
        case 3: return class'DMStatsScreen'.default.RoadRampage;
    }
    if ( Award >= 4 && Award < 4 + ArrayCount(default.AwardStrings) )
        return default.AwardStrings[Award - 4];
    return "";
}

static function GetPos( int Switch, out EDrawPivot OutDrawPivot, out EStackMode OutStackMode, out float OutPosX, out float OutPosY )
{
    Super.GetPos(Switch, OutDrawPivot, OutStackMode, OutPosX, OutPosY);
    if ( Switch >= default.BelowSpree )
        OutPosY += default.BelowSpreeOffset;
}

// as big as the spree messages are for your own spree
static function int GetFontSize( int Switch, PlayerReplicationInfo RelatedPRI1, PlayerReplicationInfo RelatedPRI2, PlayerReplicationInfo LocalPlayer )
{
    return 2;
}

defaultproperties
{
    BelowSpree=100
    BelowSpreeOffset=0.040000
    MackFlonkey="Mack Flonkey!"
    FlonkeyChance=0.050000
    AwardStrings(0)="Goober!"
    AwardStrings(1)="Hitscammer!"
    AwardStrings(2)="Charlie Don't Surf!"
    AwardStrings(3)="Elton John!"
    AwardStrings(4)="This Ain't Quake 3!"
    AwardStrings(5)="Doomguy!"
    AwardStrings(6)="Toasty!"
}
