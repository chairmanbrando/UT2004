//==============================================================================
//  "You were killed by X!", and with switch 1 or more, " (Nm)" after it: N is
//  the switch less 1 (KillCelebrationsRules). The distance goes at the end, after
//  whatever the player's localization or ini makes of the line, as
//  KillDistanceMessage's does. Unique, so the one with the distance replaces
//  the plain one the death message shows first.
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
    if ( Switch < 1 || S == "" )
        return S;
    while ( Right(S, 1) == " " )
        S = Left(S, Len(S) - 1);
    return S$" ("$(Switch - 1)$"m)";
}