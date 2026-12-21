//==============================================================================
//  Spawned by UT2026Mutator with bTeamGlow (or when "mutate glow" first turns
//  it on); replicated to every client, where it adds TeamGlowInteraction to
//  the local player's viewport, which makes player models glow softly in
//  their team's colour. bGlowOn switches it mid-match: this keeps the
//  interaction's bEnabled in step with it (the interaction, an Object, holds
//  no reference back to this, an Actor).
//==============================================================================

class TeamGlowInfo extends ReplicationInfo;

var bool bGlowOn;
var TeamGlowInteraction Glow;

replication
{
    reliable if ( Role == ROLE_Authority )
        bGlowOn;
}

simulated function Tick(float DeltaTime)
{
    local PlayerController PC;

    if ( Level.NetMode == NM_DedicatedServer )
    {
        Disable('Tick');
        return;
    }

    if ( Glow == None )
    {
        PC = Level.GetLocalPlayerController();
        if ( PC == None || PC.Player == None || PC.Player.InteractionMaster == None )
            return;
        Glow = TeamGlowInteraction(PC.Player.InteractionMaster.AddInteraction("UT2026.TeamGlowInteraction", PC.Player));
        if ( Glow == None )
        {
            Disable('Tick');
            return;
        }
        Glow.Init();
    }
    Glow.bEnabled = bGlowOn;
}

defaultproperties
{
    bGlowOn=True
}
