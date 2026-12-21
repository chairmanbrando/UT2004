//==============================================================================
//  Assault Rifle primary as a shotgun: NumPellets hitscan traces in a cone,
//  DamagePerPellet each, one bullet per shot. Pellets hitting the same target
//  add up into one hit, so it takes one pain sound, one hit sound and one
//  damage number. Spread is the tangent of the cone's half-angle, and it
//  doesn't grow with rapid fire as the stock spread does. Pellets pass through
//  shock balls (HitscanUtil).
//  Dual-wielding fires both guns at once at the same rate: DualPellets for two
//  bullets (half with one left), with the stock 1.5x spread
//  (AssaultRifle.HandlePickupQuery; UT26AssaultShotgun undoes its faster rate).
//  Pellets fly at random, in a fixed pattern (PelletPattern, shared with the Flak Cannon), or in that pattern
//  turned to a random angle, by the Shotgun Pattern setting. Each comes from a
//  seed the attachment replicates (ShotgunAttachment), negative for the
//  pattern and its angle, so clients redraw the pellets where the server
//  traced them whatever their own config.
//  Used by UT26AssaultShotgun.
//==============================================================================

class AssaultShotgunFire extends AssaultFire;

// the rifle's fire sound, pitched down, with more bass and a sub thump
#exec AUDIO IMPORT FILE=Sounds\ShotgunFire.wav NAME=ShotgunFire GROUP=AssaultShotgun

var int NumPellets;
var int DualPellets;
var int DamagePerPellet;
var float FireSoundPitch;	// the fire sound's pitch (ShotgunFire is already lowered)
var float DualSoundDelay;	// the second gun's sound follows the first by this much
var float DualSoundTime;	// when the pending second gun's sound plays; 0 for none
var float DualSoundPitch;
var float InnerRingScale;   // the fixed pattern's inner ring, as a share of the spread

// Deterministic 0-1 random from a seed, the same on server and clients
static function float PelletRand(out int Seed)
{
    Seed = Seed * 1103515245 + 12345;
    return float((Seed >>> 16) & 32767) / 32767.0;
}

// The next pellet's direction: evenly spread over a disc of radius ConeSpread
// around Dir
static function vector PelletDir(vector Dir, float ConeSpread, out int Seed)
{
    local vector X, Y, Z;
    local float R, A;

    GetAxes(rotator(Dir), X, Y, Z);
    R = ConeSpread * Sqrt(PelletRand(Seed));
    A = 6.283185 * PelletRand(Seed);
    return Normal(X + R * (Cos(A) * Y + Sin(A) * Z));
}

// Pellet i of Count, by the shot's seed (NewShotSeed): negative, the pattern,
// turned by -1 - ShotSeed (0-65535, a full turn; -1 is upright); 65536 and
// up, the first pellet at the aim and the rest at random; otherwise all at
// random. Seed starts as ShotSeed and is the random pellets' running state;
// the mode is read from ShotSeed, since Seed goes anywhere once rolled.
static function vector ShotPelletDir(vector Dir, float ConeSpread, int ShotSeed, out int Seed, int i, int Count)
{
    if ( ShotSeed < 0 )
        return class'PelletPattern'.static.PatternDir(Dir, ConeSpread, default.InnerRingScale, i, Count, 6.283185 * (-1 - ShotSeed) / 65536.0);
    if ( ShotSeed >= 65536 && i == 0 )
        return Dir;
    return PelletDir(Dir, ConeSpread, Seed);
}

// The seed for a shot, by the Shotgun Pattern setting
static function int NewShotSeed()
{
    switch ( class'UT2026Mutator'.default.ShotgunPattern )
    {
        case 1:  return -1;
        case 2:  return -1 - Rand(65536);
        case 3:  return 65536 + Rand(65536);
    }
    return Rand(65536);
}

simulated function bool IsDual()
{
    return ( AssaultRifle(Weapon) != None && AssaultRifle(Weapon).bDualMode );
}

// Two bullets per shot when dual-wielding, or one if that's all that's left
simulated function UpdateLoad()
{
    if ( IsDual() && Weapon.AmmoAmount(ThisModeNum) >= 2 )
        AmmoPerFire = 2;
    else
        AmmoPerFire = 1;
    Load = AmmoPerFire;
}

simulated function bool AllowFire()
{
    UpdateLoad();
    return Super.AllowFire();
}

// skips AssaultFire's spread growth
event ModeDoFire()
{
    Super(InstantFire).ModeDoFire();
    // so HasAmmo doesn't think a last single bullet is too few
    UpdateLoad();
}

function DoFireEffect()
{
    local vector Start, Dir, End, HitLocation, HitNormal;
    local Actor Other, Victims[16];
    local vector VictimHitLocs[16];
    local int VictimHits[16];
    local int Seed, ShotSeed, Pellets, i, j, NumVictims;

    Instigator.MakeNoise(1.0);
    MaxRange();

    if ( IsDual() )
        Pellets = DualPellets * Load / 2;
    else
        Pellets = NumPellets;

    // the to-hit traces always start right in front of the eye
    Start = Instigator.Location + Instigator.EyePosition();
    Dir = vector(AdjustAim(Start, AimError));
    ShotSeed = NewShotSeed();
    Seed = ShotSeed;

    for ( i = 0; i < Pellets; i++ )
    {
        End = Start + TraceRange * ShotPelletDir(Dir, Spread, ShotSeed, Seed, i, Pellets);
        Other = class'HitscanUtil'.static.TraceShot(Weapon, HitLocation, HitNormal, End, Start);
        if ( Other == None || Other == Instigator || Other.bWorldGeometry )
            continue;

        for ( j = 0; j < NumVictims; j++ )
            if ( Victims[j] == Other )
                break;
        if ( j == NumVictims )
        {
            if ( NumVictims == ArrayCount(Victims) )
                continue;
            Victims[j] = Other;
            VictimHitLocs[j] = HitLocation;
            NumVictims++;
        }
        VictimHits[j]++;
    }

    for ( j = 0; j < NumVictims; j++ )
        if ( Victims[j] != None && !Victims[j].bDeleteMe )
            Victims[j].TakeDamage(VictimHits[j] * DamagePerPellet * DamageAtten, Instigator, VictimHitLocs[j],
                VictimHits[j] * Momentum * Dir, DamageType);

    // tracers and impacts, drawn by clients from the seed
    if ( ShotgunAttachment(Weapon.ThirdPersonActor) != None )
        ShotgunAttachment(Weapon.ThirdPersonActor).SetShot(Start, Start + TraceRange * Dir, Spread, ShotSeed, Pellets);
}

// The fire sound, at FireSoundPitch (scaled up by berserk, as stock), and
// when dual-wielding the second gun's a moment later. PlayOwnedSound is heard
// by everyone but the owner, who plays it locally: PlayFiring on the owner's
// machine, ServerPlayFiring on the server for everyone else.
function PlayFireSound()
{
    local float Pitch;

    Pitch = FireSoundPitch * default.FireAnimRate / FireAnimRate;
    Weapon.PlayOwnedSound(FireSound, SLOT_None, TransientSoundVolume,, TransientSoundRadius, Pitch, false);
    if ( IsDual() && Load > 1 )
    {
        DualSoundTime = Level.TimeSeconds + DualSoundDelay;
        DualSoundPitch = Pitch;
    }
}

function ModeTick(float DeltaTime)
{
    Super.ModeTick(DeltaTime);

    if ( DualSoundTime > 0 && Level.TimeSeconds >= DualSoundTime )
    {
        DualSoundTime = 0;
        if ( Weapon != None )
            Weapon.PlayOwnedSound(FireSound, SLOT_None, TransientSoundVolume,, TransientSoundRadius, DualSoundPitch, false);
    }
}

function ServerPlayFiring()
{
    PlayFireSound();
}

// WeaponFire's, with PlayFireSound for its sound
function PlayFiring()
{
    if ( Weapon.Mesh != None )
    {
        if ( FireCount > 0 && Weapon.HasAnim(FireLoopAnim) )
            Weapon.PlayAnim(FireLoopAnim, FireLoopAnimRate, 0.0);
        else
            Weapon.PlayAnim(FireAnim, FireAnimRate, TweenTime);
    }
    PlayFireSound();
    ClientPlayForceFeedback(FireForce);

    FireCount++;
}

function StartBerserk()
{
    DamagePerPellet = default.DamagePerPellet * 1.33;
}

function StopBerserk()
{
    DamagePerPellet = default.DamagePerPellet;
}

function StartSuperBerserk()
{
    FireRate = default.FireRate * 1.5/Level.GRI.WeaponBerserk;
    FireAnimRate = default.FireAnimRate * 0.667 * Level.GRI.WeaponBerserk;
    DamagePerPellet = default.DamagePerPellet * 1.5;
}

defaultproperties
{
    NumPellets=9
    DualPellets=16
    DamagePerPellet=8
    FireSoundPitch=1.000000
    FireSound=Sound'UT2026.AssaultShotgun.ShotgunFire'
    DualSoundDelay=0.100000
    InnerRingScale=0.500000
    DamageType=Class'UT2026.DamTypeShotgun'
    AmmoClass=Class'UT2026.AssaultShotgunAmmo'
    bPawnRapidFireAnim=False
    FireRate=1.000000
    Spread=0.080000
}
