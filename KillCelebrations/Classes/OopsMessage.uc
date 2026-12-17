//==============================================================================
//  "Oops...": a blast (a rocket's, a flak shell's, a grenade's...) that killed
//  an enemy and its maker too (KillCelebrationsRules). A shock combo's gets
//  "Worth it!" instead (NiceComboMessage). Shown like NiceComboMessage, in a
//  sheepish grey.
//==============================================================================

class OopsMessage extends LocalMessage;

var localized string OopsString;

static function string GetString(
    optional int Switch,
    optional PlayerReplicationInfo RelatedPRI_1,
    optional PlayerReplicationInfo RelatedPRI_2,
    optional Object OptionalObject
    )
{
    return default.OopsString;
}

defaultproperties
{
    OopsString="Oops..."
    bIsUnique=True
    bFadeMessage=True
    DrawColor=(R=200,G=200,B=200,A=255)
    StackMode=SM_Down
    PosY=0.100000
}
