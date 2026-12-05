//==============================================================================
//  Measures each kill, killer's pawn to victim's, as the victim dies
//  (ScoreKill comes before the victim's controller lets go of its pawn), and
//  sends the "You killed" line with it to the killer, and the "You were
//  killed by" line (KillDistanceVictimMessage) to the victim: switch 1 + whole
//  meters. Spectators viewing either get theirs.
//  A killer who has died since firing (their rocket landed after they died)
//  has no pawn to measure from: dying unpossesses it, though the kill is still
//  theirs through the projectile's InstigatorController. So every death's
//  spot is noted here (Deaths), and such a kill is measured from where the
//  killer died, which is close to where they fired from.
//  Meters are UnitsPerMeter units: a player's collision is 88 tall, 1.68m,
//  and running speed (440) is 8.4 m/s.
//==============================================================================

class KillDistanceRules extends GameRules;

struct Death
{
    var Controller C;
    var vector Spot;
};

var array<Death> Deaths;
var float UnitsPerMeter;

// where C last died; false if never
function bool FindDeath(Controller C, out vector Spot)
{
    local int i;

    for ( i = 0; i < Deaths.Length; i++ )
        if ( Deaths[i].C == C )
        {
            Spot = Deaths[i].Spot;
            return true;
        }
    return false;
}

function NoteDeath(Controller C, vector Spot)
{
    local int i;

    for ( i = Deaths.Length - 1; i >= 0; i-- )
        if ( Deaths[i].C == None )
            Deaths.Remove(i, 1);
    for ( i = 0; i < Deaths.Length; i++ )
        if ( Deaths[i].C == C )
            break;
    if ( i == Deaths.Length )
    {
        Deaths.Length = i + 1;
        Deaths[i].C = C;
    }
    Deaths[i].Spot = Spot;
}

// PC is a spectator viewing C's pawn
function bool IsWatching(PlayerController PC, Controller C)
{
    return ( PC.PlayerReplicationInfo != None && PC.PlayerReplicationInfo.bOnlySpectator
        && Pawn(PC.ViewTarget) != None && Pawn(PC.ViewTarget).PlayerReplicationInfo == C.PlayerReplicationInfo );
}

function ScoreKill(Controller Killer, Controller Killed)
{
    local Controller C;
    local PlayerController PC;
    local vector From;
    local bool bMeasured;
    local int Meters;

    if ( Killer != None && Killed != None && Killer != Killed && Killed.Pawn != None
        && Killer.PlayerReplicationInfo != None && Killed.PlayerReplicationInfo != None )
    {
        if ( Killer.Pawn != None )
        {
            From = Killer.Pawn.Location;
            bMeasured = true;
        }
        else
            bMeasured = FindDeath(Killer, From);
    }

    if ( bMeasured )
    {
        Meters = Round(VSize(From - Killed.Pawn.Location) / UnitsPerMeter);
        for ( C = Level.ControllerList; C != None; C = C.NextController )
        {
            PC = PlayerController(C);
            if ( PC == None )
                continue;
            if ( PC == Killer || IsWatching(PC, Killer) )
                PC.ReceiveLocalizedMessage(class'KillDistanceMessage', Meters + 1, Killer.PlayerReplicationInfo, Killed.PlayerReplicationInfo);
            else if ( PC == Killed || IsWatching(PC, Killed) )
                PC.ReceiveLocalizedMessage(class'KillDistanceVictimMessage', Meters + 1, Killer.PlayerReplicationInfo);
        }
    }

    if ( Killed != None && Killed.Pawn != None )
        NoteDeath(Killed, Killed.Pawn.Location);

    Super.ScoreKill(Killer, Killed);
}

defaultproperties
{
    UnitsPerMeter=52.500000
}