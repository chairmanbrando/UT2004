//==============================================================================
//  The whole match's kills and damage dealt, for the bottom of the DM
//  scoreboard (UT26ScoreBoard). Counted by UT2026Rules as they happen, so
//  players who've left still count. One per game, spawned by UT2026Mutator
//  with the scoreboard.
//==============================================================================

class UT26MatchTotals extends ReplicationInfo;

var int Kills;
var int Damage;

replication
{
    reliable if ( bNetDirty && Role == ROLE_Authority )
        Kills, Damage;
}

defaultproperties
{
    bAlwaysRelevant=True
    NetUpdateFrequency=2.000000
}
