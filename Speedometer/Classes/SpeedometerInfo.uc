//==============================================================================
//  Adds a SpeedometerOverlay to the local player's HUD on every client (and
//  listen server / offline). The HUD only exists on the client, and can be
//  created after this actor arrives, so it's checked on a timer; AddHudOverlay
//  ignores an overlay it already has.
//==============================================================================

class SpeedometerInfo extends ReplicationInfo;

var SpeedometerOverlay Overlay;

simulated function PostBeginPlay()
{
    Super.PostBeginPlay();
    if ( Level.NetMode != NM_DedicatedServer )
        SetTimer(0.5, true);
}

simulated function Timer()
{
    local PlayerController PC;

    PC = Level.GetLocalPlayerController();
    if ( PC == None || PC.myHUD == None )
        return;

    if ( Overlay == None || Overlay.bDeleteMe )
        Overlay = Spawn(class'SpeedometerOverlay');
    if ( Overlay != None )
        PC.myHUD.AddHudOverlay(Overlay);
}

simulated function Destroyed()
{
    if ( Overlay != None )
        Overlay.Destroy();
    Super.Destroyed();
}

defaultproperties
{
}
