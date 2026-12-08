//==============================================================================
//  "You killed X", and with switch 1 or more, " (Nm)" after it: N is the
//  switch less 1 (KillCelebrationsRules). Unique, so the one with the distance
//  replaces the plain one the death message shows first.
//  If the line (from the player's XGame.int) has %d in it, N goes there
//  instead, and the plain line, with no distance yet, gets "?" there. Such a
//  line puts YouKilledTrailer straight after the name, as xVictimMessage does
//  its KilledByTrailer, rather than stock's space, so it can start with a comma.
//==============================================================================

class KillDistanceMessage extends xKillerMessagePlus;

static function string GetString(
    optional int Switch,
    optional PlayerReplicationInfo RelatedPRI_1,
    optional PlayerReplicationInfo RelatedPRI_2,
    optional Object OptionalObject
    )
{
    local string S;

    S = Super.GetString(Switch, RelatedPRI_1, RelatedPRI_2, OptionalObject);
    if ( InStr(S, "%d") >= 0 && RelatedPRI_2 != None )
    {
        S = default.YouKilled;
        while ( Right(S, 1) == " " )
            S = Left(S, Len(S) - 1);
        if ( S != "" )
            S = S $ " ";
        S = S $ RelatedPRI_2.PlayerName $ default.YouKilledTrailer;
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
