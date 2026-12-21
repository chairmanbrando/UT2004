//==============================================================================
//  A player's kill count and damage dealt for clients' scoreboards
//  (UT26ScoreBoard) and F3 stats screens (UT26StatsScreen), linked to their
//  PlayerReplicationInfo (its Owner, CustomReplicationInfo). The stock count,
//  PlayerReplicationInfo.Kills, isn't replicated; the damage is added up by
//  UT2026Rules.NetDamage.
//==============================================================================

class UT26KillsInfo extends LinkedReplicationInfo;

var int Kills;
var int Damage;

replication
{
    reliable if ( bNetDirty && Role == ROLE_Authority )
        Kills, Damage;
}

static function UT26KillsInfo Find(PlayerReplicationInfo PRI)
{
    local LinkedReplicationInfo L;

    if ( PRI == None )
        return None;
    for ( L = PRI.CustomReplicationInfo; L != None; L = L.NextReplicationInfo )
        if ( UT26KillsInfo(L) != None )
            return UT26KillsInfo(L);
    return None;
}

// the server's copy follows the PRI's count, and goes with it
function Tick(float DeltaTime)
{
    local PlayerReplicationInfo PRI;

    PRI = PlayerReplicationInfo(Owner);
    if ( PRI == None || PRI.bDeleteMe )
    {
        Destroy();
        return;
    }
    if ( Kills != PRI.Kills )
        Kills = PRI.Kills;
}

defaultproperties
{
}
