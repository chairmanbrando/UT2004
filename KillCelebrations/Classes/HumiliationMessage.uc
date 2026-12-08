//==============================================================================
//  "Humiliation!": an enemy killed with the Shield Gun (KillCelebrationsRules).
//  Shown like RocketmanMessage, in gold.
//==============================================================================

class HumiliationMessage extends LocalMessage;

var localized string HumiliationString;

static function string GetString(
    optional int Switch,
    optional PlayerReplicationInfo RelatedPRI_1,
    optional PlayerReplicationInfo RelatedPRI_2,
    optional Object OptionalObject
    )
{
    return default.HumiliationString;
}

defaultproperties
{
    HumiliationString="Humiliation!"
    bIsUnique=True
    bFadeMessage=True
    DrawColor=(R=255,G=200,B=0,A=255)
    StackMode=SM_Down
    PosY=0.100000
}