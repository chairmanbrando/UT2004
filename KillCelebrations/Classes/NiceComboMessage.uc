//==============================================================================
//  "Nice combo!": an enemy killed by a shock combo while the killer was in the
//  air and moving fast (KillCelebrationsRules). Shown like RocketmanMessage,
//  in shock purple. Switch 1 is "Worth it!": the combo killed the killer too.
//==============================================================================

class NiceComboMessage extends LocalMessage;

var localized string NiceComboString, WorthItString;

static function string GetString(
    optional int Switch,
    optional PlayerReplicationInfo RelatedPRI_1,
    optional PlayerReplicationInfo RelatedPRI_2,
    optional Object OptionalObject
    )
{
    if ( Switch == 1 )
        return default.WorthItString;
    return default.NiceComboString;
}

defaultproperties
{
    NiceComboString="Nice combo!"
    WorthItString="Worth it!"
    bIsUnique=True
    bFadeMessage=True
    DrawColor=(R=176,G=96,B=255,A=255)
    StackMode=SM_Down
    PosY=0.100000
}