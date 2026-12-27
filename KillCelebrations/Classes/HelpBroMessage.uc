//==============================================================================
//  "Thanks I Could Help, Bro!": one Lightning Gun shot that killed two or more
//  enemies (KillCelebrationsRules; Switch is how many). Shown as "Rocketman!"
//  is (RocketmanMessage).
//==============================================================================

class HelpBroMessage extends LocalMessage;

var localized string HelpBroString;

static function string GetString(
    optional int Switch,
    optional PlayerReplicationInfo RelatedPRI_1,
    optional PlayerReplicationInfo RelatedPRI_2,
    optional Object OptionalObject
    )
{
    return default.HelpBroString;
}

defaultproperties
{
    HelpBroString="Thanks I Could Help, Bro!"
    bIsUnique=True
    bFadeMessage=True
    DrawColor=(R=128,G=192,B=255)
    StackMode=SM_Down
    PosY=0.100000
}
