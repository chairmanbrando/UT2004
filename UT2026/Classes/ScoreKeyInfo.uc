//==============================================================================
//  Spawned by UT2026Mutator; replicated to every client, where it adds
//  ScoreKeyInteraction (the "hold" scoreboard key fix) to the local player's
//  viewport once, then stops ticking.
//==============================================================================

class ScoreKeyInfo extends ReplicationInfo;

simulated function Tick(float DeltaTime)
{
    local PlayerController PC;

    if ( Level.NetMode == NM_DedicatedServer )
    {
        Disable('Tick');
        return;
    }
    PC = Level.GetLocalPlayerController();
    if ( PC == None || PC.Player == None || PC.Player.InteractionMaster == None )
        return;
    PC.Player.InteractionMaster.AddInteraction("UT2026.ScoreKeyInteraction", PC.Player);
    Disable('Tick');
}

defaultproperties
{
}
