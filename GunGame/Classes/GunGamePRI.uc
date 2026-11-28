//==============================================================================
//  A player's Gun Game state, linked to their PlayerReplicationInfo
//  (CustomReplicationInfo). Kills replicate for the scoreboard (stock kill
//  counts don't); the rest is the server's.
//==============================================================================

class GunGamePRI extends LinkedReplicationInfo;

var int Kills;

var int Tier;                   // same as the PRI's Score
var bool bAmmoMessagePending;   // out of ammo, but not on the Shield Gun yet: no message till then
var bool bBackup;               // out of ammo, holding the backup Shield Gun too
var bool bWeaponPending;        // promoted: swap to the new tier's weapon next tick
var bool bRearmPending;         // a backup Shield Gun kill: refill next tick
var float LastCreditTime;       // one promotion per tick
var TransBeacon Beacon;             // a bot's telefrag disc (not its travelling ones)
var float NextBotThrow, BeaconTime; // bots' telefrag attempts (GunGame.BotTelefrag)
var int BottomDeaths;               // deaths in a row on tier 1 (GunGame.BoostDeaths)

replication
{
    reliable if ( bNetDirty && Role == ROLE_Authority )
        Kills;
}

static function GunGamePRI Find(PlayerReplicationInfo PRI)
{
    local LinkedReplicationInfo L;

    if ( PRI == None )
        return None;
    for ( L = PRI.CustomReplicationInfo; L != None; L = L.NextReplicationInfo )
        if ( GunGamePRI(L) != None )
            return GunGamePRI(L);
    return None;
}

defaultproperties
{
    LastCreditTime=-1.000000
}
