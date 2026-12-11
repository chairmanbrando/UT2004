//==============================================================================
//  "You were killed by X!", and with switch 1 or more, " (Nm)" after it: N is
//  the switch less 1 (KillCelebrationsRules). The distance goes at the end, after
//  whatever the player's localization or ini makes of the line, as
//  KillDistanceMessage's does. Unique, so the one with the distance replaces
//  the plain one the death message shows first. A %d in the line takes N
//  instead, as in KillDistanceMessage.
//==============================================================================

class KillDistanceVictimMessage extends xVictimMessage;

static function string GetString(
    optional int Switch,
    optional PlayerReplicationInfo RelatedPRI_1,
    optional PlayerReplicationInfo RelatedPRI_2,
    optional Object OptionalObject
    )
{
    local string S;

    S = Super.GetString(Switch, RelatedPRI_1, RelatedPRI_2, OptionalObject);
    if ( InStr(S, "%d") >= 0 )
    {
        if ( Switch < 1 )
            return Repl(S, "%d", "?");
        return Repl(S, "%d", Switch - 1);
    }
    if ( Switch < 1 || S == "" )
        return S;
    while ( Right(S, 1) == " " )
        S = Left(S, Len(S) - 1);
    return S$" ("$(Switch - 1)$"m)";
}
