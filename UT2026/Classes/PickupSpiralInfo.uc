//==============================================================================
//  A respawn warning for one pickup base: the weapon bases' spiral of sparks
//  (XEffects.Spiral, 40 above the base as there) shows for the last WarnTime
//  seconds before its pickup spawns, and fades when it does. UT2026Mutator
//  spawns one per weapon, wildcard, health, shield, UDamage and keg base
//  (bPickupSpirals).
//  - Only the server knows when: a pickup waits out its respawn time in its
//    Sleeping state, and LatentFloat is what's left of that wait (as bots'
//    ReadyToPickup reads it). The last RespawnEffectTime (0.5s, the stock
//    respawn flash) is a second wait, so it counts as well. The match start
//    delay of the bigger pickups waits there too.
//  - Bases are static and don't replicate, so this does, always relevant, its
//    one changing value bCharging. Info doesn't replicate its location, so the
//    base's comes as BaseLoc.
//  - Weapon and wildcard bases spawn their own spiral on each client and keep
//    it for good: the first time a client sees this, it removes that one.
//  - With weapon stay on, a weapon pickup never sleeps (WeaponPickup's
//    StartSleeping), so its base shows nothing. Those that never stay
//    (Redeemer, Ion Painter) warn as the rest do.
//==============================================================================

class PickupSpiralInfo extends ReplicationInfo;

var xPickUpBase PickupBase; // server only
var vector BaseLoc;
var bool bCharging;
var float WarnTime;
var float CullDist;         // the spiral's draw distance (stock's, on weapon bases, 2000)
var Emitter Spiral;
var bool bCheckedBase;      // clients: the base's own spiral is dealt with

replication
{
    reliable if ( bNetInitial && Role == ROLE_Authority )
        BaseLoc;
    reliable if ( Role == ROLE_Authority )
        bCharging;
}

function SetPickupBase(xPickUpBase B)
{
    PickupBase = B;
    BaseLoc = B.Location;
}

simulated event Tick(float DeltaTime)
{
    if ( Role == ROLE_Authority )
        bCharging = IsCharging();
    if ( Level.NetMode == NM_DedicatedServer )
        return;

    if ( !bCheckedBase )
        RemoveBaseSpiral();

    if ( bCharging && Spiral == None )
    {
        Spiral = Spawn(class'Spiral',,, BaseLoc + vect(0,0,40));
        if ( Spiral != None )
            Spiral.CullDistance = CullDist;
    }
    else if ( !bCharging && Spiral != None )
    {
        // stops new sparks; the ones out fade on their own
        Spiral.Kill();
        Spiral = None;
    }
}

function bool IsCharging()
{
    local Pickup P;

    if ( PickupBase == None )
        return false;
    P = PickupBase.myPickUp;
    return ( P != None && P.IsInState('Sleeping') && P.LatentFloat <= WarnTime - P.RespawnEffectTime );
}

// Done once BaseLoc has arrived: the info can reach a client a tick before
// its properties do, at the world origin.
simulated function RemoveBaseSpiral()
{
    local xPickUpBase W;

    if ( Role < ROLE_Authority && BaseLoc == vect(0,0,0) )
        return;
    bCheckedBase = true;
    foreach AllActors(class'xPickUpBase', W)
        if ( VSize(W.Location - BaseLoc) < 8 && W.myEmitter != None )
        {
            W.myEmitter.Destroy();
            W.myEmitter = None;
        }
}

simulated event Destroyed()
{
    if ( Spiral != None )
        Spiral.Kill();
    Super.Destroyed();
}

defaultproperties
{
    WarnTime=5.000000
    CullDist=6000.000000
    NetUpdateFrequency=4.000000
}
