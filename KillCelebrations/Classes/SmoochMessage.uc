//==============================================================================
//  "Smooch!": an enemy killed from 1m or closer, by anything
//  (KillCelebrationsRules). Shown like RocketmanMessage, in blue. Switch 1 is the
//  victim's, which lasts as long as their "You were killed by" line
//  (xVictimMessage). Switch 2 is the killer's instead of 0 when the kill was a
//  Lightning Gun or Sniper Rifle shot, at point blank.
//==============================================================================

class SmoochMessage extends LocalMessage;

var localized string SmoochString;
var localized string SniperSmoochString;

static function string GetString(
    optional int Switch,
    optional PlayerReplicationInfo RelatedPRI_1,
    optional PlayerReplicationInfo RelatedPRI_2,
    optional Object OptionalObject
    )
{
    if ( Switch == 2 )
        return default.SniperSmoochString;
    return default.SmoochString;
}

static function float GetLifeTime(int Switch)
{
    if ( Switch == 1 )
        return class'xVictimMessage'.static.GetLifeTime(0);
    return default.LifeTime;
}

defaultproperties
{
    SmoochString="Smooch!"
    SniperSmoochString="Other weapons exist, you know."
    bIsUnique=True
    bFadeMessage=True
    DrawColor=(R=64,G=128,B=255)
    StackMode=SM_Down
    PosY=0.100000
}
