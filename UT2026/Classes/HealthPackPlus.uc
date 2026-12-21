//==============================================================================
//  +25 health pack that can overheal to 125, and heals more the hurt you are:
//  +50 at 25 health or less, scaling down linearly to the stock +25 at 75 or
//  more. Healing is server-side and Health already replicates. The pickup
//  message shows the amount actually healed: it's sent as the message's Switch,
//  which reaches the client and is passed to GetLocalString.
//  One replacing a map's own health pack takes its look (CopyLook, from
//  UT2026Mutator.KeepHealthLook).
//==============================================================================

class HealthPackPlus extends HealthPack
    notplaceable;

var int OverhealMax;
var int LowHealth, HighHealth;	// heal MaxHealingAmount at or below LowHealth, HealingAmount at or above HighHealth
var int MaxHealingAmount;
var int LastHealed;		// health actually added by the last pickup, for the message

static function string GetLocalString(
    optional int Switch,
    optional PlayerReplicationInfo RelatedPRI_1,
    optional PlayerReplicationInfo RelatedPRI_2
    )
{
    return Default.PickupMessage$Switch;
}

// Same as Pickup.AnnouncePickup -> Pawn/PlayerController.HandlePickup, but with
// LastHealed as the message Switch. Bots still go through HandlePickup, which
// updates their movement.
function AnnouncePickup( Pawn Receiver )
{
    if ( PlayerController(Receiver.Controller) != None )
    {
        Receiver.MakeNoise(0.2);
        PlayerController(Receiver.Controller).ReceiveLocalizedMessage(MessageClass, LastHealed,,, class);
    }
    else
        Receiver.HandlePickup(self);
    PlaySound( PickupSound,SLOT_Interact );
}

// C's mesh, draw style and pickup sound, server-side: the display properties
// replicate (assigning them marks P for it), and the sound plays from here
function CopyLook(class<Pickup> C)
{
    SetDrawType(C.default.DrawType);
    if ( C.default.StaticMesh != None )
        SetStaticMesh(C.default.StaticMesh);
    SetDrawScale(C.default.DrawScale);
    Style = C.default.Style;
    PickupSound = C.default.PickupSound;
    TransientSoundVolume = C.default.TransientSoundVolume;
}

function int HealAmountFor(Pawn P)
{
    local float Alpha;

    Alpha = FClamp(float(HighHealth - P.Health) / float(HighHealth - LowHealth), 0.0, 1.0);
    return HealingAmount + Round(Alpha * (MaxHealingAmount - HealingAmount));
}

// also lets bots value the pack as an overheal
function int GetHealMax(Pawn P)
{
    return OverhealMax;
}

auto state Pickup
{
    function Touch( actor Other )
    {
        local Pawn P;
        local int OldHealth;

        if ( ValidTouch(Other) )
        {
            P = Pawn(Other);
            OldHealth = P.Health;
            if ( P.GiveHealth(HealAmountFor(P), GetHealMax(P)) )
            {
                LastHealed = P.Health - OldHealth;
                AnnouncePickup(P);
                SetRespawn();
            }
        }
    }
}

defaultproperties
{
    OverhealMax=125
    LowHealth=25
    HighHealth=75
    MaxHealingAmount=50
}
