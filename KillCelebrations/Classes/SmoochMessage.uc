//==============================================================================
//  "Smooch!": an enemy killed from 1m or closer, by anything
//  (KillCelebrationsRules). Shown like RocketmanMessage, in blue. Switch 1 is the
//  victim's, which lasts as long as their "You were killed by" line
//  (xVictimMessage).
//==============================================================================

class SmoochMessage extends LocalMessage;

var localized string SmoochString;

static function string GetString(
    optional int Switch,
    optional PlayerReplicationInfo RelatedPRI_1,
    optional PlayerReplicationInfo RelatedPRI_2,
    optional Object OptionalObject
    )
{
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
    bIsUnique=True
    bFadeMessage=True
    DrawColor=(R=64,G=128,B=255)
    StackMode=SM_Down
    PosY=0.100000
}
