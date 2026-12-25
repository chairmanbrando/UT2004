//==============================================================================
//  Spawned by UT2026Mutator unless bCrosshairPickupPulse; replicated to every
//  client, where it stops the crosshair growing to twice its size and back for
//  0.4s on every pickup. The stock HUDs (HudCDeathmatch, HudBDeathMatch) scale
//  it by how long ago HUD.LastPickupTime was, which each pickup class's
//  UpdateHUD sets and nothing else reads, so it's pushed back out of that
//  window whenever it's in it. A pickup's own time is set during the frame,
//  and the pulse starts at no growth, so a frame's lag isn't seen. The health,
//  armor, ammo and weapon icons' own pickup times are left alone.
//==============================================================================

class CrosshairPulseFix extends ReplicationInfo;

simulated function Tick(float DeltaTime)
{
    local PlayerController PC;

    if ( Level.NetMode == NM_DedicatedServer )
    {
        Disable('Tick');
        return;
    }

    PC = Level.GetLocalPlayerController();
    if ( PC == None || PC.myHUD == None )
        return;
    if ( PC.myHUD.LastPickupTime > Level.TimeSeconds - 1 )
        PC.myHUD.LastPickupTime = Level.TimeSeconds - 1;
}
