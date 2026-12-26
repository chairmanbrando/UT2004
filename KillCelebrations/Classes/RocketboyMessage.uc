//==============================================================================
//  "Rocketboy!": an enemy killed by a rocket from 50m or farther
//  (KillCelebrationsRules). Shown as "Rocketman!" is (RocketmanMessage).
//==============================================================================

class RocketboyMessage extends LocalMessage;

var localized string RocketboyString;

static function string GetString(
    optional int Switch,
    optional PlayerReplicationInfo RelatedPRI_1,
    optional PlayerReplicationInfo RelatedPRI_2,
    optional Object OptionalObject
    )
{
    return default.RocketboyString;
}

defaultproperties
{
    RocketboyString="Rocketboy!"
    bIsUnique=True
    bFadeMessage=True
    DrawColor=(B=0,G=0)
    StackMode=SM_Down
    PosY=0.100000
}