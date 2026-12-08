//==============================================================================
//  "Gibbed!": an enemy whose killing hit blew them apart (KillCelebrationsRules).
//  Shown like RocketmanMessage, in red.
//==============================================================================

class GibbedMessage extends LocalMessage;

var localized string GibbedString;

static function string GetString(
    optional int Switch,
    optional PlayerReplicationInfo RelatedPRI_1,
    optional PlayerReplicationInfo RelatedPRI_2,
    optional Object OptionalObject
    )
{
    return default.GibbedString;
}

defaultproperties
{
    GibbedString="Giblets!"
    bIsUnique=True
    bFadeMessage=True
    DrawColor=(B=0,G=0)
    StackMode=SM_Down
    PosY=0.100000
}
