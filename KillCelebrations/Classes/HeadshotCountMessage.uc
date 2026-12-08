//==============================================================================
//  The killer's headshot count on the stock "Head Shot!!": "Head Shot!! (7)".
//  Sent by KillCelebrationsRules after a headshot kill, with the count stock keeps
//  (TeamPlayerReplicationInfo.headcount, the one "Head Hunter" is announced at
//  15 of) as its Switch. It shows nothing itself: on the client it re-posts
//  the "Head Shot!!" line (SpecialKillMessage) with the count added, which,
//  being unique, replaces the stock one sent just before it, announcer and all.
//==============================================================================

class HeadshotCountMessage extends LocalMessage;

static function ClientReceive(
    PlayerController P,
    optional int Switch,
    optional PlayerReplicationInfo RelatedPRI_1,
    optional PlayerReplicationInfo RelatedPRI_2,
    optional Object OptionalObject
    )
{
    if ( P.myHUD != None )
        P.myHUD.LocalizedMessage(class'SpecialKillMessage', 0, RelatedPRI_1,,,
            class'SpecialKillMessage'.default.DecapitationString $ " (" $ Switch $ ")");
}

defaultproperties
{
    bIsConsoleMessage=False
}
