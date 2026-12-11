//==============================================================================
//  "Revenge!": killing the enemy who last killed you, within RevengeSeconds
//  of that death (KillCelebrationsRules). Shown like RocketmanMessage, in
//  orange.
//==============================================================================

class RevengeMessage extends LocalMessage;

var localized string RevengeString;

static function string GetString(
    optional int Switch,
    optional PlayerReplicationInfo RelatedPRI_1,
    optional PlayerReplicationInfo RelatedPRI_2,
    optional Object OptionalObject
    )
{
    return default.RevengeString;
}

defaultproperties
{
    RevengeString="Revenge!"
    bIsUnique=True
    bFadeMessage=True
    DrawColor=(R=255,G=128,B=0,A=255)
    StackMode=SM_Down
    PosY=0.100000
}
