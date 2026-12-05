//==============================================================================
//  A little shield shard thrown from a body: the 50 shield's model at a third
//  of its size, worth ShieldAmount (set by ArmorRewardRules). Dropped like a
//  weapon (as Pickup.InitDroppedPickupFor), it stays StayTime seconds after
//  landing (the timer starts on the throw and restarts on landing), spinning
//  like a placed one, then fades out (Pickup's FadeOut state, a second).
//  Taken, it's gone (bDropped), not respawned. LifeSpan, twice StayTime, is a
//  backstop for ones that never land.
//  Taken as stock shield packs are (ShieldPickup's Touch): in team games only
//  by someone it gives armor to, otherwise by anyone, full armor or not, to
//  deny it. Every state's Touch is ours: Pickup's FallingPickup and FadeOut
//  states extend its base Pickup state, not ShieldPickup's.
//  Its shard adds to the regular (100 shield's) armor, as AddShieldStrength
//  does for any amount but 50.
//==============================================================================

class ArmorShardPickup extends ShieldPack;

var float StayTime;

function InitDrop(float Seconds)
{
    StayTime = Seconds;                 // before FallingPickup's BeginState sets its timer
    SetPhysics(PHYS_Falling);
    GotoState('FallingPickup');
    bDropped = true;
    bAlwaysRelevant = false;
    bOnlyReplicateHidden = false;
    bUpdateSimulatedPosition = true;
    bIgnoreEncroachers = false;         // lands on lifts
    bIgnoreVehicles = true;
    LifeSpan = 2 * Seconds;
}

function GiveShieldTo(Pawn P)
{
    if ( P.AddShieldStrength(ShieldAmount) || !Level.Game.bTeamGame )
    {
        AnnouncePickup(P);
        SetRespawn();
    }
}

// the amount can be set per server, and clients would show their own default
static function string GetLocalString(
    optional int Switch,
    optional PlayerReplicationInfo RelatedPRI_1,
    optional PlayerReplicationInfo RelatedPRI_2
    )
{
    return default.PickupMessage;
}

auto state Pickup
{
    function Touch( actor Other )
    {
        if ( ValidTouch(Other) )
            GiveShieldTo(Pawn(Other));
    }

    function BeginState()
    {
        Super.BeginState();
        if ( bDropped )
        {
            // landed (Pickup.Landed): spin in place
            Velocity = vect(0,0,0);
            SetPhysics(PHYS_Rotating);
            SetTimer(StayTime, false);
        }
    }
}

state FallingPickup
{
    function Touch( actor Other )
    {
        if ( ValidTouch(Other) )
            GiveShieldTo(Pawn(Other));
    }

    function BeginState()
    {
        Super.BeginState();
        SetTimer(StayTime, false);
    }
}

state FadeOut
{
    function Touch( actor Other )
    {
        if ( ValidTouch(Other) )
            GiveShieldTo(Pawn(Other));
    }
}

defaultproperties
{
    StayTime=8.000000
    ShieldAmount=5
    RespawnTime=0.000000
    PickupMessage="You picked up an Armor Shard"
    PickupSound=Sound'WeaponSounds.BaseImpactAndExplosions.BArmorHit'
    DrawScale=0.400000
    CollisionRadius=20.000000
    CollisionHeight=10.000000
}
