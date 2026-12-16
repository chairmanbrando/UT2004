//==============================================================================
//  The second half's other line, "Shoot the <enemy> guys!", where the killing
//  spree messages go, sent with CTFHalftimeMessage's. Switch is 1 + the
//  player's (new) team index; CTF has two teams, so the enemy is the other
//  one, named in its colour.
//==============================================================================

class CTFHalftimeEnemyMessage extends CriticalEventPlus;

var localized string ShootText, ShootTrailer;
var color EnemyColors[2];

static function string GetString(optional int Switch, optional PlayerReplicationInfo RelatedPRI_1,
    optional PlayerReplicationInfo RelatedPRI_2, optional Object OptionalObject)
{
    local int Enemy;

    if ( Switch < 1 || Switch > 2 )
        return "";
    Enemy = 2 - Switch;
    // the enemy's colour name in their colour, then back to the message's
    return default.ShootText @ class'GameInfo'.static.MakeColorCode(default.EnemyColors[Enemy])
        $ class'TeamInfo'.default.ColorNames[Enemy] $ class'GameInfo'.static.MakeColorCode(default.DrawColor)
        $ default.ShootTrailer;
}

defaultproperties
{
    ShootText="Shoot the"
    ShootTrailer=" guys!"
    EnemyColors(0)=(R=255,G=64,B=64,A=255)
    EnemyColors(1)=(R=64,G=128,B=255,A=255)
    // the spree messages' spot (LocalMessage's PosY) and CriticalEventPlus's
    // size; CTFHalftimeMessage's colour and time
    Lifetime=4
    DrawColor=(B=0,G=255,R=255,A=255)
}
