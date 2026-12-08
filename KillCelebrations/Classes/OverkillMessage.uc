//==============================================================================
//  "Overkill!": an enemy killed by a hit that did OverkillAmount or more
//  past what it took (KillCelebrationsRules). Shown like RocketmanMessage, in blue,
//  with that amount (the switch) on the end: "Overkill! (142)".
//==============================================================================

class OverkillMessage extends LocalMessage;

var localized string OverkillString;

static function string GetString(
    optional int Switch,
    optional PlayerReplicationInfo RelatedPRI_1,
    optional PlayerReplicationInfo RelatedPRI_2,
    optional Object OptionalObject
    )
{
    return default.OverkillString $ " (" $ Switch $ ")";
}

defaultproperties
{
    OverkillString="Overkill!"
    bIsUnique=True
    bFadeMessage=True
    DrawColor=(B=0,G=0)
    StackMode=SM_Down
    PosY=0.100000
}
