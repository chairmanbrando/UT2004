//==============================================================================
//  Gun Game's bot (GunGame.SpawnBot): fights with whatever its tier gives it.
//  - Weapons: its tier weapon while that has ammo to fire, else the Shield
//    Gun, which as a melee weapon it charges in with (Bot.FightEnemy). Never
//    the Translocator: GunGame.BotTelefrag uses that from its inventory.
//  - Fighting or running: stock bots weigh their weapon against their
//    enemy's and retreat or go looking for a better one when it's weak, as
//    the Assault Rifle and Shield Gun are. Here only health and height count,
//    and there's no falling back to pickups.
//  - Mines go on the floor near the enemy, to chase them (AdjustAim).
//  - The Redeemer only goes off outside its own blast (WeaponFireAgain),
//    unless it's been waiting too long.
//  - Shock balls only up close; at range, the beam (BeamAtRange).
//  - Keen to hop around with the Translocator (SetupSpecialPathAbilities).
//==============================================================================

class GunGameBot extends xBot;

var float MineThrowDist;    // furthest toward an enemy to land a mine (it reaches ~650)
var float RedeemerPatience; // seconds to hold the Redeemer's fire for a safe shot
var float RedeemerHoldStart, RedeemerLastHeld;
var float MinTranslocUse;   // how keen to get around with the Translocator, at least
var float ShockBallRange;   // furthest from a visible enemy to fire Shock balls at

// Bot's, keener on Translocator hops than some characters are (TranslocUse,
// from their roster entry): on the Translocator tier it's that or walking
event SetupSpecialPathAbilities()
{
    if ( bHasTranslocator )
        TranslocUse = FMax(TranslocUse, MinTranslocUse);
    Super.SetupSpecialPathAbilities();
}

simulated function float RateWeapon(Weapon W)
{
    local GunGame G;
    local float Rating;

    Rating = Super.RateWeapon(W);
    G = GunGame(Level.Game);
    if ( G == None || TransLauncher(W) != None )
        return Rating;
    if ( W.Class == G.BackupWeapon )
    {
        // on the Translocator tier, below it (stock: -1), so they hold that
        // and go for telefrags instead of charging in with the Shield Gun
        if ( OnTelefragTier(G) )
            return -2;
        if ( !HasLoadedWeapon(G, W) )
            Rating += 1;
    }
    else if ( !G.IsEmpty(W) )
        Rating += 1;
    return Rating;
}

function bool OnTelefragTier(GunGame G)
{
    local GunGamePRI I;

    I = G.GetInfo(self);
    return I != None && G.GGRI != None && G.GGRI.IsTelefragTier(Min(I.Tier, G.GGRI.NumTiers - 1));
}

// a weapon but the Shield Gun and Translocator with ammo to fire
function bool HasLoadedWeapon(GunGame G, Weapon Except)
{
    local Inventory Inv;
    local Weapon W;

    if ( Pawn == None )
        return false;
    for ( Inv = Pawn.Inventory; Inv != None; Inv = Inv.Inventory )
    {
        W = Weapon(Inv);
        if ( W != None && W != Except && W.Class != G.BackupWeapon && TransLauncher(W) == None && !G.IsEmpty(W) )
            return true;
    }
    return false;
}

// Mines are aimed at the floor: at the enemy's feet, or MineThrowDist toward
// them when further. Stock aims them at the enemy like any toss, and the mine's
// short reach (800 speed, no extra lift) makes that a steep lob into the walls
// and ceiling. Landed, a mine goes after anyone it sees within 750.
function rotator AdjustAim(FireProperties FiredAmmunition, vector ProjStart, int AimError)
{
    local vector Dir, Spot, HitLocation, HitNormal;
    local float Dist;

    if ( Enemy == None || Pawn == None || ONSMineLayer(Pawn.Weapon) == None
        || !ClassIsChildOf(FiredAmmunition.ProjectileClass, class'ONSMineProjectile') )
        return Super.AdjustAim(FiredAmmunition, ProjStart, AimError);

    Dir = Enemy.Location - Pawn.Location;
    Dir.Z = 0;
    Dist = FMin(VSize(Dir), MineThrowDist);
    Spot = Pawn.Location + Dist * Normal(Dir);
    if ( Trace(HitLocation, HitNormal, Spot, Pawn.Location, false) != None )
        Spot = HitLocation - 20 * Normal(Dir);     // short of a wall in the way
    if ( Trace(HitLocation, HitNormal, Spot - vect(0,0,1000), Spot, false) != None )
        Spot = HitLocation + vect(0,0,5);
    Target = Enemy;
    SetRotation(rotator(AdjustToss(FiredAmmunition.ProjectileClass.default.Speed, ProjStart, Spot, true)));
    return Rotation;
}

// Bot's, but holding the Redeemer's fire till the warhead would hit outside
// its blast (RedeemerTooClose); its AI already has bots back away with it.
// After RedeemerPatience seconds of that (a stand-off, nowhere to back away
// to), it fires anyway: dying by the Redeemer costs no tier.
function bool WeaponFireAgain(float RefireRate, bool bFinishedFire)
{
    local bool bFiring;

    if ( Pawn != None && Redeemer(Pawn.Weapon) != None && !Pawn.IsFiring() && RedeemerTooClose() )
    {
        if ( Level.TimeSeconds - RedeemerLastHeld > 2 )    // a new wait
            RedeemerHoldStart = Level.TimeSeconds;
        RedeemerLastHeld = Level.TimeSeconds;
        if ( Level.TimeSeconds - RedeemerHoldStart < RedeemerPatience )
        {
            StopFiring();
            return false;
        }
    }
    bFiring = Super.WeaponFireAgain(RefireRate, bFinishedFire);
    if ( bFiring )
        BeamAtRange();
    return bFiring;
}

// The Shock Rifle picks its own fire mode (ShockRifle.BestMode): balls for
// combos at up to 3-4x their speed away, and 30% of the time anyway. Slow
// balls at range just get dodged, so past ShockBallRange a visible enemy gets
// the beam. Firing has only been flagged to start at this point (Weapon.
// StartFire), so swapping modes here fires no ball.
function BeamAtRange()
{
    local ShockRifle S;

    S = ShockRifle(Pawn.Weapon);
    if ( S == None || S.BotMode != 1 || !S.GetFireMode(1).bIsFiring || Enemy == None
        || !EnemyVisible() || VSize(Enemy.Location - Pawn.Location) <= ShockBallRange )
        return;
    S.StopFire(1);
    S.bRegisterTarget = false;
    S.ComboTarget = None;
    bFire = 1;
    bAltFire = 0;
    S.BotMode = 0;
    S.StartFire(0);
}

// The warhead flies straight at the target, so it goes off there or at
// whatever's in the way first. Too close: within its damage radius of us.
function bool RedeemerTooClose()
{
    local vector HitLocation, HitNormal, Start, End;

    if ( Target == None )
        Target = Enemy;
    if ( Target == None )
        return true;
    Start = Pawn.Location + Pawn.EyePosition();
    End = Target.Location;
    if ( Trace(HitLocation, HitNormal, End, Start, true) != None )
        End = HitLocation;
    return VSize(End - Pawn.Location) < class'RedeemerProjectile'.default.DamageRadius;
}

// Bot's, without the weapons
function float RelativeStrength(Pawn Other)
{
    local float Compare;

    if ( Pawn == None )
        return 0;
    Compare = 0.01 * (0.5 * (Other.Health + Other.default.Health) - Pawn.Health);
    Compare += Other.AdjustedStrength() - Pawn.AdjustedStrength();
    if ( Other.Location.Z > Pawn.Location.Z + TACTICALHEIGHTADVANTAGE )
        Compare += 0.2;
    else if ( Pawn.Location.Z > Other.Location.Z + TACTICALHEIGHTADVANTAGE )
        Compare -= 0.15;
    return Pawn.ModifyThreat(Compare, Other);
}

// Bot's: retreating only when that much weaker (with stock's threshold for a
// good weapon, less its skill discount), and no falling back to pickups
function ChooseAttackMode()
{
    local float EnemyStrength;

    EnemyStrength = RelativeStrength(Enemy);
    if ( Vehicle(Pawn) != None )
    {
        VehicleFightEnemy(true, EnemyStrength);
        return;
    }
    if ( !bFrustrated && !Squad.MustKeepEnemy(Enemy) && EnemyStrength > Aggressiveness + 0.35 )
    {
        GoalString = "Retreat";
        DoRetreat();
        return;
    }
    GoalString = "ChooseAttackMode FightEnemy";
    FightEnemy(true, EnemyStrength);
}

defaultproperties
{
    MineThrowDist=650.000000
    RedeemerPatience=3.000000
    MinTranslocUse=0.800000
    ShockBallRange=1200.000000
}
