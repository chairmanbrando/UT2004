//==============================================================================
//  "Air Bud!": an enemy killed by a flak shell in midair, as Rocketman's
//  rocket (KillCelebrationsRules). Shown like RocketmanMessage, in green.
//==============================================================================

class AirBudMessage extends LocalMessage;

var localized string AirBudString;

static function string GetString(
    optional int Switch,
    optional PlayerReplicationInfo RelatedPRI_1,
    optional PlayerReplicationInfo RelatedPRI_2,
    optional Object OptionalObject
    )
{
    return default.AirBudString;
}

defaultproperties
{
    AirBudString="Air Bud!"
    bIsUnique=True
    bFadeMessage=True
    DrawColor=(R=64,G=255,B=64)
    StackMode=SM_Down
    PosY=0.100000
}
