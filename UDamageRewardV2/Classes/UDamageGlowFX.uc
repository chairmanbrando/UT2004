//==============================================================================
//  Spawned by UDamageRewardV2Mutator; replicated to every client, where it adds
//  UDamageGlowInteraction to the local player's viewport so UDamage holders'
//  characters glow: purple, or teal when UDamage is defensive.
//  It also plays the UDamage fire sound (CheckFire): stock xPawn.StartFiring
//  plays it at 1.5x the pawn's sound volume, and only where the pawn's
//  UDamageTime is known: the holder's own machine and the server, so online
//  nobody else hears it. Here holders are found by HasUDamage or their
//  attachment's glow, their stock copy is muted (UDamageSound = None), and
//  ours plays at FireSoundScale on each new shot (the attachment's FlashCount
//  changing), at most every 0.25s, as stock. Kept here, not in the
//  interaction: as an Actor, references to destroyed attachments are cleared.
//==============================================================================

class UDamageGlowFX extends ReplicationInfo;

struct FireRecord
{
    var xWeaponAttachment A;
    var byte FlashCount;
    var float LastSoundTime;
};

var bool bDefensive;
var bool bAddedInteraction;
var Material StockGlow;
var array<FireRecord> Fires;
var float FireSoundScale;    // UDamage fire sound volume, times the pawn's (stock 1.5)

replication
{
    reliable if ( bNetInitial && Role == ROLE_Authority )
        bDefensive;
}

simulated function Tick(float DeltaTime)
{
    local xWeaponAttachment W;
    local int i;

    if ( Level.NetMode == NM_DedicatedServer )
    {
        Disable('Tick');
        return;
    }

    if ( !bAddedInteraction )
        AddInteraction();

    if ( StockGlow == None )
        StockGlow = Material(DynamicLoadObject("XGameShaders.PlayerShaders.WeaponUDamageShader", class'Material', true));

    for ( i = Fires.Length - 1; i >= 0; i-- )
        if ( Fires[i].A == None || Fires[i].A.bDeleteMe )
            Fires.Remove(i, 1);
    foreach DynamicActors(class'xWeaponAttachment', W)
        CheckFire(W);
}

simulated function AddInteraction()
{
    local PlayerController PC;
    local UDamageGlowInteraction I;

    PC = Level.GetLocalPlayerController();
    if ( PC == None || PC.Player == None || PC.Player.InteractionMaster == None )
        return;

    I = UDamageGlowInteraction(PC.Player.InteractionMaster.AddInteraction("UDamageRewardV2.UDamageGlowInteraction", PC.Player));
    if ( I != None )
        I.Init(bDefensive);
    bAddedInteraction = true;
}

// the UDamage fire sound for W's holder, if W has just fired
simulated function CheckFire(xWeaponAttachment W)
{
    local xPawn H;
    local int i;
    local bool bFired;

    for ( i = 0; i < Fires.Length; i++ )
        if ( Fires[i].A == W )
            break;
    if ( i == Fires.Length )
    {
        Fires.Length = i + 1;
        Fires[i].A = W;
        Fires[i].FlashCount = W.FlashCount;
    }
    bFired = ( W.FlashCount != Fires[i].FlashCount && W.FlashCount != 0 );
    Fires[i].FlashCount = W.FlashCount;

    H = xPawn(W.Instigator);
    if ( H == None || (!H.HasUDamage() && (StockGlow == None || W.OverlayMaterial != StockGlow)) )
        return;

    H.UDamageSound = None;
    if ( bFired && Level.TimeSeconds - Fires[i].LastSoundTime > 0.25 )
    {
        Fires[i].LastSoundTime = Level.TimeSeconds;
        H.PlaySound(H.default.UDamageSound, SLOT_None, FireSoundScale * H.TransientSoundVolume,, 700);
    }
}

defaultproperties
{
    FireSoundScale=2.000000
}