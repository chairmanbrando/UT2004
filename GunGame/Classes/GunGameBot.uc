//==============================================================================
//  Gun Game's bot (GunGame.SpawnBot): fights with whatever its tier gives it.
//  - Weapons: its tier weapon while that has ammo to fire, else the Shield
//    Gun, which as a melee weapon it charges in with (Bot.FightEnemy). Never
//    the Translocator: GunGame.BotTelefrag uses that from its inventory.
//  - Fighting or running: stock bots weigh their weapon against their
//    enemy's and retreat or go looking for a better one when it's weak, as
//    the Assault Rifle and Shield Gun are. Here only health and height count.
//  - Pickups mid-fight (FightPickup): stock bots break off a fight for any
//    pickup at all, health vials and ammo included (ChooseAttackMode's
//    fallback). Here only for power-ups (super items: UDamage, the big
//    shield, keg, super health) within SuperFightDist, unless the enemy is
//    out of the bot's weapon's reach (WeaponRanges: a flak shot across the
//    map does nothing), when anything within OutOfRangePickupDist will do.
//    They keep shooting on the way (FallBack). In deathmatch that fallback is
//    the only pickup search a bot with an enemy makes; without it, they only
//    took power-ups with nobody in sight.
//  - Out of reach: no shots at anything past the weapon's range (TooFar,
//    FireWeaponAt, WeaponFireAgain), and with no pickup to go for, a visible
//    enemy that far is closed in on (ClosingIn), watching for nearer ones.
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
var float SuperFightDist;       // furthest a power-up can be to break off a fight for it
var float OutOfRangePickupDist; // likewise for any pickup, with the enemy out of reach
struct WeaponRange
{
    var name WeaponClass;   // this class or a subclass
    var float Range;        // past this, the weapon's not worth fighting with
};
var array<WeaponRange> WeaponRanges;   // weapons not listed reach anywhere
var bool bFightSearch;      // in FightPickup's search
var bool bAnyPickup;        // and it takes any pickup, not just power-ups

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

    // a burst under way stops once its target's out of reach
    if ( Target != None && TooFar(Target) )
    {
        StopFiring();
        return false;
    }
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
// good weapon, less its skill discount), and falling back only to the pickups
// FightPickup allows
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
    if ( FightPickup() )
        return;
    if ( EnemyVisible() && TooFar(Enemy) && Pawn.bCanWalk && !Enemy.PhysicsVolume.bWaterVolume )
    {
        GoalString = "Close in";
        GotoState('ClosingIn');
        return;
    }
    GoalString = "ChooseAttackMode FightEnemy";
    FightEnemy(true, EnemyStrength);
}

// Charging, holding fire (FireWeaponAt) while the enemy's out of reach, and
// still watching for others: stock charging ignores sightings, so a bot only
// switches enemies when shot. A sighting goes through the squad's threat
// assessment as usual, nearer enemies counting for more, and a new enemy
// starts the decision over (Bot.SeePlayer: WhatToDoNext). Every path node
// reached decides again too, so once in reach it fights as usual.
state ClosingIn extends Charging
{
    event SeePlayer(Pawn SeenPlayer)
    {
        Global.SeePlayer(SeenPlayer);
    }
}

// No shots at anything out of the weapon's reach (TooFar): stock bots fire
// at whatever they can see, however far.
function bool FireWeaponAt(Actor A)
{
    if ( A == None )
        A = Enemy;
    if ( A != None && TooFar(A) )
    {
        if ( Pawn != None && Pawn.IsFiring() )
            StopFiring();
        return false;
    }
    return Super.FireWeaponAt(A);
}

// Stock's fallback to a pickup (ChooseAttackMode, as skilled: Skill + Tactics
// over 2), for a power-up within SuperFightDist or, with the enemy out of the
// weapon's reach, any pickup within OutOfRangePickupDist (straight-line).
// Desireability hides the rest from the search.
function bool FightPickup()
{
    local Actor OldMoveTarget, OldRouteGoal;
    local Pickup P;
    local float MaxDist;

    if ( Skill + Tactics <= 2 || Pawn == None || Pawn.Weapon == None )
        return false;
    OldMoveTarget = MoveTarget;
    OldRouteGoal = RouteGoal;
    bAnyPickup = TooFar(Enemy);
    bFightSearch = true;
    if ( !FindInventoryGoal(0) )
    {
        bFightSearch = false;
        return false;
    }
    bFightSearch = false;

    if ( InventorySpot(RouteGoal) != None )
        P = InventorySpot(RouteGoal).markedItem;
    else
        P = Pickup(RouteGoal);
    if ( P != None && P.IsSuperItem() )
        MaxDist = SuperFightDist;
    else if ( P != None && bAnyPickup )
        MaxDist = OutOfRangePickupDist;
    if ( P == None || VSize(P.Location - Pawn.Location) > MaxDist )
    {
        MoveTarget = OldMoveTarget;
        RouteGoal = OldRouteGoal;
        return false;
    }
    GoalString = "Fight pickup"@P;
    GotoState('FallBack');
    return true;
}

// FightPickup's search: power-ups only, unless any pickup will do
event float Desireability(Pickup P)
{
    if ( bFightSearch && !bAnyPickup && !P.IsSuperItem() )
        return 0;
    return Super.Desireability(P);
}

// A is further than the weapon reaches (WeaponRanges). The Shield Gun is a
// melee weapon bots charge in with: never too far.
function bool TooFar(Actor A)
{
    local int i;

    if ( A == None || Pawn == None || Pawn.Weapon == None || Pawn.Weapon.bMeleeWeapon )
        return false;
    for ( i = 0; i < WeaponRanges.Length; i++ )
        if ( Pawn.Weapon.IsA(WeaponRanges[i].WeaponClass) )
            return VSize(A.Location - Pawn.Location) > WeaponRanges[i].Range;
    return false;
}

defaultproperties
{
    MineThrowDist=650.000000
    RedeemerPatience=3.000000
    MinTranslocUse=0.800000
    ShockBallRange=1200.000000
    SuperFightDist=2500.000000
    OutOfRangePickupDist=1500.000000
    WeaponRanges(0)=(WeaponClass="FlakCannon",Range=1500.000000)
    WeaponRanges(1)=(WeaponClass="AssaultRifle",Range=1800.000000)
    WeaponRanges(2)=(WeaponClass="BioRifle",Range=1500.000000)
    WeaponRanges(3)=(WeaponClass="LinkGun",Range=1800.000000)
    WeaponRanges(4)=(WeaponClass="Minigun",Range=2000.000000)
    WeaponRanges(5)=(WeaponClass="RocketLauncher",Range=3000.000000)
    WeaponRanges(6)=(WeaponClass="ONSMineLayer",Range=1000.000000)
    WeaponRanges(7)=(WeaponClass="ONSGrenadeLauncher",Range=1500.000000)
}
