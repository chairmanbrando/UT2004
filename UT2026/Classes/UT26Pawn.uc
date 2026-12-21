//==============================================================================
//  Player character with Quake 3 style armor: one pool that absorbs the same
//  share of every hit (ArmorAbsorb, rounded up, as much as is left), whichever
//  pickups it came from, up to MaxArmor, with small shields stacking freely.
//  Stock (xPawn) has tiers instead: above 100 absorbs it all, the big shield's
//  part 75%, the small shield's 50%, and a hit too big for the big shield skips
//  the small one; small shields only top up to 50, and the max is 150.
//  ArmorAbsorb 0 keeps all of stock.
//  Used in place of xPawn by UT2026Mutator, which calls SetArmor.
//==============================================================================

class UT26Pawn extends xPawn;

var float ArmorAbsorb;	// share of each hit the armor takes, 0-1; 0 for stock
var int ArmorMax;		// ShieldStrengthMax, sent to clients for the HUD's armor display

replication
{
    reliable if ( bNetInitial && Role == ROLE_Authority )
        ArmorMax;
}

// called by UT2026Mutator as the pawn spawns, before it's first replicated
function SetArmor(float Absorb, int Max)
{
    ArmorAbsorb = Absorb;
    if ( ArmorAbsorb > 0 )
    {
        ArmorMax = Max;
        ShieldStrengthMax = ArmorMax;
    }
}

// the HUD caps the armor it shows at ShieldStrengthMax
simulated function PostNetBeginPlay()
{
    Super.PostNetBeginPlay();
    if ( ArmorMax > 0 )
        ShieldStrengthMax = ArmorMax;
}

function int CanUseShield(int ShieldAmount)
{
    if ( ArmorAbsorb <= 0 )
        return Super.CanUseShield(ShieldAmount);
    ShieldStrength = Max(ShieldStrength, 0);
    return Max(0, Min(ShieldStrengthMax, ShieldStrength + ShieldAmount) - ShieldStrength);
}

function bool AddShieldStrength(int ShieldAmount)
{
    local int Add;

    if ( ArmorAbsorb <= 0 )
        return Super.AddShieldStrength(ShieldAmount);
    Add = CanUseShield(ShieldAmount);
    ShieldStrength += Add;
    return ( Add > 0 );
}

function int ShieldAbsorb(int Dam)
{
    local float Save;

    if ( ArmorAbsorb <= 0 )
        return Super.ShieldAbsorb(Dam);
    if ( ShieldStrength <= 0 )
        return Dam;

    // as stock: the armor's hit flash and sound
    SetOverlayMaterial(ShieldHitMat, ShieldHitMatTime, false);
    PlaySound(sound'WeaponSounds.ArmorHit', SLOT_Pain, 2 * TransientSoundVolume,, 400);

    Save = FMin(int(Dam * ArmorAbsorb + 0.999), ShieldStrength);
    ShieldStrength -= Save;
    return Max(0, Dam - Round(Save));
}

defaultproperties
{
    SuperHealthMax=200.000000
}
