//==============================================================================
//  The stock death message with KillDistanceMessage as its "You killed" line
//  and KillDistanceVictimMessage as its "You were killed by" one. The HUD only
//  lets a unique message replace one of its own class, and stock sends the
//  victim's plain line as xVictimMessage by name, so the line with the
//  distance showed as a second message: the victim's case is redone here
//  (otherwise as xDeathMessage.ClientReceive, its console line as
//  LocalMessage.ClientReceive's).
//  A subclass reads its own config section, so the console death messages
//  option is copied over from xDeathMessage's each time.
//==============================================================================

class KillCelebrationsDeathMessage extends xDeathMessage;

static function ClientReceive(
    PlayerController P,
    optional int Switch,
    optional PlayerReplicationInfo RelatedPRI_1,
    optional PlayerReplicationInfo RelatedPRI_2,
    optional Object OptionalObject
    )
{
    default.bNoConsoleDeathMessages = class'xDeathMessage'.default.bNoConsoleDeathMessages;

    if ( Switch != 1 && RelatedPRI_2 != None && RelatedPRI_2 == P.PlayerReplicationInfo
        && RelatedPRI_1 != P.PlayerReplicationInfo )
    {
        P.ReceiveLocalizedMessage(class'KillDistanceVictimMessage', 0, RelatedPRI_1);
        if ( !default.bNoConsoleDeathMessages )
            ConsoleLine(P, Switch, RelatedPRI_1, RelatedPRI_2, OptionalObject);
        return;
    }
    Super.ClientReceive(P, Switch, RelatedPRI_1, RelatedPRI_2, OptionalObject);
}

// as LocalMessage.ClientReceive
static function ConsoleLine(
    PlayerController P,
    optional int Switch,
    optional PlayerReplicationInfo RelatedPRI_1,
    optional PlayerReplicationInfo RelatedPRI_2,
    optional Object OptionalObject
    )
{
    if ( P.myHUD != None )
        P.myHUD.LocalizedMessage(default.Class, Switch, RelatedPRI_1, RelatedPRI_2, OptionalObject);
    if ( P.DemoViewer != None )
        P.DemoViewer.myHUD.LocalizedMessage(default.Class, Switch, RelatedPRI_1, RelatedPRI_2, OptionalObject);
    if ( IsConsoleMessage(Switch) && P.Player != None && P.Player.Console != None )
        P.Player.InteractionMaster.Process_Message(static.GetString(Switch, RelatedPRI_1, RelatedPRI_2, OptionalObject), 6.0, P.Player.LocalInteractions);
}

defaultproperties
{
    ChildMessage=Class'KillCelebrations.KillDistanceMessage'
}
