//==============================================================================
//  Server-side: scales each player's ground, air and water speed by their
//  adrenaline, by SpeedBonus (a fraction) per 100 adrenaline, so on past 100
//  up to the cap (UT2026Mutator.MaxAdrenalineAmount). Dodges follow,
//  since they're DodgeSpeedFactor * GroundSpeed. Movement speeds replicate to
//  the owning client, the same way the stock speed combo works.
//  Optionally air control too: AirControlBonus added per 100 adrenaline (it
//  replicates to the owning client likewise).
//
//  Speeds are also set elsewhere (reset to defaults on spawn, species scaling,
//  other mutators), so the speeds written here are remembered per pawn; if a
//  pawn's speeds no longer match them, they were changed by something else and
//  are taken as the new unscaled base. Air control likewise.
//
//  Optionally, players at 100 adrenaline get the speed combo's foot trails
//  (AdrenalineTrail), and anyone moving horizontally faster than BlueTrailSpeed
//  gets blue ones instead (AdrenalineTrailBlue); at max adrenaline they're
//  longer (AdrenalineTrailMax, AdrenalineTrailMaxBlue). They replicate on their own,
//  like the combo's.
//==============================================================================

class AdrenalineSpeed extends Info;

struct PawnSpeeds
{
    var Pawn P;
    var float BaseGround, BaseAir, BaseWater, BaseAirControl;
    var float SetGround, SetAir, SetWater, SetAirControl;
    var AdrenalineTrail LeftTrail, RightTrail;
};

var array<PawnSpeeds> Tracked;
var float SpeedBonus;	// fraction of speed added at 100 adrenaline. Set by UT2026Mutator.
var float AirControlBonus;	// air control added per 100 adrenaline; 0 leaves it alone. Set by UT2026Mutator.
var bool bTrails;	// foot trails at 100 adrenaline. Set by UT2026Mutator.
var float BlueTrailSpeed;	// horizontal speed above which trails are blue
var float MaxAdrenaline;	// the cap, at which trails are longer (AdrenalineTrailMax). Set by UT2026Mutator.

function PostBeginPlay()
{
    Super.PostBeginPlay();
    SetTimer(0.1, true);
}

function Timer()
{
    local Controller C;
    local int i;
    local float Scale;
    local vector HorizVel;

    // forget pawns that are gone or dead
    for ( i = Tracked.Length - 1; i >= 0; i-- )
        if ( Tracked[i].P == None || Tracked[i].P.bDeleteMe || Tracked[i].P.bTearOff )
        {
            RemoveTrails(i);
            Tracked.Remove(i, 1);
        }

    for ( C = Level.ControllerList; C != None; C = C.NextController )
    {
        if ( xPawn(C.Pawn) == None || C.Pawn.bTearOff )
            continue;

        i = FindPawn(C.Pawn);
        if ( i < 0 )
        {
            i = Tracked.Length;
            Tracked.Length = i + 1;
            Tracked[i].P = C.Pawn;
            TakeBase(i);
        }
        else if ( C.Pawn.GroundSpeed != Tracked[i].SetGround || C.Pawn.AirSpeed != Tracked[i].SetAir
            || C.Pawn.WaterSpeed != Tracked[i].SetWater
            || (AirControlBonus > 0 && C.Pawn.AirControl != Tracked[i].SetAirControl) )
            TakeBase(i);

        Scale = 1.0 + SpeedBonus * FMax(C.Adrenaline, 0) / 100.0;
        Tracked[i].SetGround = Tracked[i].BaseGround * Scale;
        Tracked[i].SetAir = Tracked[i].BaseAir * Scale;
        Tracked[i].SetWater = Tracked[i].BaseWater * Scale;

        // only write when different, so unchanged values don't re-replicate
        if ( C.Pawn.GroundSpeed != Tracked[i].SetGround )
            C.Pawn.GroundSpeed = Tracked[i].SetGround;
        if ( C.Pawn.AirSpeed != Tracked[i].SetAir )
            C.Pawn.AirSpeed = Tracked[i].SetAir;
        if ( C.Pawn.WaterSpeed != Tracked[i].SetWater )
            C.Pawn.WaterSpeed = Tracked[i].SetWater;

        if ( AirControlBonus > 0 )
        {
            Tracked[i].SetAirControl = Tracked[i].BaseAirControl + AirControlBonus * FMax(C.Adrenaline, 0) / 100.0;
            if ( C.Pawn.AirControl != Tracked[i].SetAirControl )
                C.Pawn.AirControl = Tracked[i].SetAirControl;
        }

        if ( !bTrails )
            continue;
        HorizVel = C.Pawn.Velocity;
        HorizVel.Z = 0;

        if ( C.Adrenaline < 100 )
            RemoveTrails(i);
        else if ( C.Adrenaline >= MaxAdrenaline && MaxAdrenaline > 100 )
        {
            if ( VSize(HorizVel) > BlueTrailSpeed )
                SetTrails(i, class'AdrenalineTrailMaxBlue');
            else
                SetTrails(i, class'AdrenalineTrailMax');
        }
        else if ( VSize(HorizVel) > BlueTrailSpeed )
            SetTrails(i, class'AdrenalineTrailBlue');
        else
            SetTrails(i, class'AdrenalineTrail');
    }
}

// Gives the pawn foot trails of TrailClass, replacing ones of another class
function SetTrails(int i, class<AdrenalineTrail> TrailClass)
{
    local Pawn P;

    if ( Tracked[i].LeftTrail != None && Tracked[i].LeftTrail.Class != TrailClass )
        RemoveTrails(i);

    P = Tracked[i].P;
    if ( Tracked[i].LeftTrail == None )
    {
        Tracked[i].LeftTrail = Spawn(TrailClass, P,, P.Location, P.Rotation);
        P.AttachToBone(Tracked[i].LeftTrail, 'lfoot');
    }
    if ( Tracked[i].RightTrail == None )
    {
        Tracked[i].RightTrail = Spawn(TrailClass, P,, P.Location, P.Rotation);
        P.AttachToBone(Tracked[i].RightTrail, 'rfoot');
    }
}

function RemoveTrails(int i)
{
    if ( Tracked[i].LeftTrail != None )
        Tracked[i].LeftTrail.Destroy();
    if ( Tracked[i].RightTrail != None )
        Tracked[i].RightTrail.Destroy();
    Tracked[i].LeftTrail = None;
    Tracked[i].RightTrail = None;
}

function TakeBase(int i)
{
    Tracked[i].BaseGround = Tracked[i].P.GroundSpeed;
    Tracked[i].BaseAir = Tracked[i].P.AirSpeed;
    Tracked[i].BaseWater = Tracked[i].P.WaterSpeed;
    Tracked[i].BaseAirControl = Tracked[i].P.AirControl;
}

function int FindPawn(Pawn P)
{
    local int i;

    for ( i = 0; i < Tracked.Length; i++ )
        if ( Tracked[i].P == P )
            return i;
    return -1;
}

defaultproperties
{
    SpeedBonus=0.100000
    BlueTrailSpeed=1000.000000
}
