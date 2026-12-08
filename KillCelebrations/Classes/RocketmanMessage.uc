//==============================================================================
//  "Rocketman!": an enemy killed by a direct rocket hit in midair
//  (KillCelebrationsRules). Shown like the sniper's "Head Shot!!"
//  (SpecialKillMessage), less its announcer.
//==============================================================================

class RocketmanMessage extends LocalMessage;

var localized string RocketmanString;

static function string GetString(
    optional int Switch,
    optional PlayerReplicationInfo RelatedPRI_1,
    optional PlayerReplicationInfo RelatedPRI_2,
    optional Object OptionalObject
    )
{
    return default.RocketmanString;
}

defaultproperties
{
    RocketmanString="Rocketman!"
    bIsUnique=True
    bFadeMessage=True
    DrawColor=(B=0,G=0)
    StackMode=SM_Down
    PosY=0.100000
}