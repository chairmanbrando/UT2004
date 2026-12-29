//==============================================================================
//  Game rules for UT2026.
//  - NetDamage: weapon knockback and damage tweaks. Momentum is passed by
//    reference through ReduceDamage/NetDamage before Pawn.TakeDamage applies
//    it, so changing it here changes the knockback; the returned damage is
//    what's applied.
//  - NetDamage: fall damage is scaled by FallDamageScale, and only applies on
//    landing. Stock wall dodges (xPawn.PerformDodge) also apply it, as if
//    landing, before cutting the fall speed.
//  - NetDamage: landing on someone's head (stock Crushed damage, from
//    Pawn.BaseChange: 1 plus 1 per 400 of fall speed) is redone as
//    DamTypeStomp for its own death message, and multiplied by
//    StompDamageMult when landing at StompBoostSpeed or faster. Doing that
//    while looking nearly straight down, shield up, is a pancake instead
//    (DamTypePancake): an instant gib.
//  - NetDamage: adds up each player's damage dealt for the scoreboard, and
//    the match's (MatchTotals, with its kills, from ScoreKill).
//  - OverridePickupQuery: weapon stay pickups top up the ammo of players who
//    already have the weapon (GiveStayAmmo).
//  - ScoreKill: weapon stats (F3) list replaced weapons under the stock ones
//    (MergeWeaponStats).
//==============================================================================

class UT2026Rules extends GameRules;

var float FallDamageScale;
var bool bWeaponStayAmmo;	// weapon stay pickups give some ammo (GiveStayAmmo)
var bool bTrackDamage;		// players' damage dealt is added up for the scoreboard (AddDamageDealt)
var UT26MatchTotals MatchTotals;    // the match's kills and damage, if the DM scoreboard shows them
var float UDamageMomentumScale;  // knockback of a UDamage holder's hits on others
var float StompBoostSpeed;  // a head stomp landing at least this fast (fall speed)...
var int StompDamageMult;    // ...does this many times the damage
var int PancakeDamage;      // a pancake's damage (IsPancake): plenty to gib through any armor
var float PancakeAimZ;      // how straight down a pancake's aim must be: its vertical part, -1 for exactly down

// when a player can next get ammo from a weapon stay pickup. Per pawn, so
// dying resets a player's waits.
struct StayAmmoTimeout
{
    var Pickup Item;
    var Pawn P;
    var float NextTime;
};
var array<StayAmmoTimeout> StayAmmoTimeouts;

// the weapons UT2026 replaces, for weapon stats (MergeWeaponStats); the
// classic sniper first, in case it's a kind of the other
var array< class<Weapon> > StockWeapons;

// Called by Pickup.ValidTouch (via GameInfo.PickupQuery) when a pawn touches a
// pickup. This rule never decides the pickup itself: it may hand out ammo,
// then leaves the decision to the rest of the chain and the inventory (which
// refuses a weapon stay pickup of a weapon the player already has).
function bool OverridePickupQuery(Pawn Other, Pickup item, out byte bAllowPickup)
{
    if ( bWeaponStayAmmo )
        GiveStayAmmo(Other, WeaponPickup(item));

    if ( NextGameRules != None )
        return NextGameRules.OverridePickupQuery(Other, item, bAllowPickup);
    return false;
}

// Touching a weapon stay pickup of a weapon you already have gives half the
// ammo of that weapon's ammo pickup, rounded up (as Weapon.HandlePickupQuery
// adds an ammo pickup: the mode whose ammo class it holds). Then that pickup
// gives you none until its respawn time (as if weapon stay were off) has
// passed, or you die. Taking the weapon from it starts that wait too: its starting ammo is
// your share. (A pickup checks a touch again right after it's taken, while
// you're still touching it and now have the weapon, which without this gave
// ammo straight away.) Nothing is given, and no wait starts, when that ammo is
// full. Super weapons don't stay; dropped weapons are skipped (their own ammo
// is given as stock), as are weapons without ammo pickups (Shield Gun).
function GiveStayAmmo(Pawn Other, WeaponPickup Item)
{
    local Weapon W;
    local class<Ammo> AmmoPickup;
    local int i, m, Mode;
    local bool bGave;

    if ( Item == None || !Item.bWeaponStay || Item.bDropped || Other.Controller == None )
        return;

    for ( i = 0; i < StayAmmoTimeouts.Length; i++ )
        if ( StayAmmoTimeouts[i].Item == Item && StayAmmoTimeouts[i].P == Other
            && Level.TimeSeconds < StayAmmoTimeouts[i].NextTime )
            return;

    W = Weapon(Other.FindInventoryType(Item.InventoryType));
    if ( W == None || W.Class != Item.InventoryType )
    {
        // about to take the weapon itself
        StartStayAmmoWait(Item, Other);
        return;
    }

    // both modes' ammo can share one pickup (Assault Rifle: grenades); give once
    for ( m = 0; m < 2; m++ )
    {
        AmmoPickup = class<Ammo>(W.AmmoPickupClass(m));
        if ( AmmoPickup == None || (m == 1 && AmmoPickup == class<Ammo>(W.AmmoPickupClass(0))) )
            continue;
        if ( AmmoPickup.default.InventoryType == W.GetAmmoClass(0) )
            Mode = 0;
        else if ( AmmoPickup.default.InventoryType == W.GetAmmoClass(1) )
            Mode = 1;
        else
            continue;
        if ( W.AmmoMaxed(Mode) )
            continue;
        W.AddAmmo((AmmoPickup.default.AmmoAmount + 1) / 2, Mode);
        bGave = true;
    }

    // the Assault Shotgun's ammo boxes also add shells
    if ( UT26AssaultShotgun(W) != None && !W.AmmoMaxed(0) )
    {
        W.AddAmmo((UT26AssaultShotgun(W).BulletsPerAmmoPickup + 1) / 2, 0);
        bGave = true;
    }

    if ( !bGave )
        return;

    // feedback as for an ammo pickup: its sound and message
    AmmoPickup = class<Ammo>(W.AmmoPickupClass(0));
    if ( AmmoPickup == None )
        AmmoPickup = class<Ammo>(W.AmmoPickupClass(1));
    if ( AmmoPickup != None )
    {
        Item.PlaySound(AmmoPickup.default.PickupSound, SLOT_Interact);
        if ( PlayerController(Other.Controller) != None )
            PlayerController(Other.Controller).ReceiveLocalizedMessage(AmmoPickup.default.MessageClass,,,, AmmoPickup);
    }

    StartStayAmmoWait(Item, Other);
}

// P gets no ammo from Item for its respawn time. Drops finished waits and
// those of dead pawns; a wait only exists here while it's running.
function StartStayAmmoWait(WeaponPickup Item, Pawn P)
{
    local int i;

    for ( i = StayAmmoTimeouts.Length - 1; i >= 0; i-- )
        if ( StayAmmoTimeouts[i].P == None || StayAmmoTimeouts[i].P.Health <= 0
            || StayAmmoTimeouts[i].Item == None || Level.TimeSeconds >= StayAmmoTimeouts[i].NextTime )
            StayAmmoTimeouts.Remove(i, 1);
    i = StayAmmoTimeouts.Length;
    StayAmmoTimeouts.Length = i + 1;
    StayAmmoTimeouts[i].Item = Item;
    StayAmmoTimeouts[i].P = P;
    StayAmmoTimeouts[i].NextTime = Level.TimeSeconds + Item.GetRespawnTime();
}

function int NetDamage( int OriginalDamage, int Damage, pawn injured, pawn instigatedBy, vector HitLocation, out vector Momentum, class<DamageType> DamageType )
{
    if ( injured != None )
    {
        // Shock Rifle primary: knockback only if the target is airborne. Grounded
        // targets get the Lightning Gun's push instead, which is negligible but
        // still lifts them off the floor (Pawn.AddVelocity), as its hits do.
        // Exact match so InstaGib's DamTypeSuperShockBeam (a subclass) is left alone.
        if ( (DamageType == class'DamTypeShockBeam')
            && (Vehicle(injured) == None) && (injured.Physics != PHYS_Falling) )
            Momentum *= class'SniperFire'.default.Momentum / class'ShockBeamFire'.default.Momentum;

        // UDamage: stock doubles only the damage; scale the knockback too
        if ( instigatedBy != None && instigatedBy.HasUDamage() )
            Momentum *= UDamageMomentumScale;

        // Fall damage. Off the floor, it's from a wall dodge: none.
        if ( DamageType == class'Fell' )
        {
            if ( IsOnFloor(injured) )
                Damage = Round(Damage * FallDamageScale);
            else
                Damage = 0;
        }

        // A head stomp: redone as DamTypeStomp (below), and this one dropped
        // before the rest of the rules see it
        if ( DamageType == class'Crushed' && Damage > 0 && IsStomp(injured, instigatedBy) )
        {
            Momentum = vect(0,0,0);
            Restomp(injured, instigatedBy, HitLocation);
            return 0;
        }

        // the redone stomp, from a hard landing: the stomper is still falling
        // (Pawn.BaseChange bounces them off after)
        if ( DamageType == class'DamTypeStomp' && instigatedBy != None
            && -instigatedBy.Velocity.Z >= StompBoostSpeed )
            Damage *= Max(1, StompDamageMult);
    }

    if ( NextGameRules != None )
        Damage = NextGameRules.NetDamage( OriginalDamage,Damage,injured,instigatedBy,HitLocation,Momentum,DamageType );
    if ( bTrackDamage )
        AddDamageDealt(injured, instigatedBy, Damage);
    return Damage;
}

// Pawn.BaseChange's damage to a pawn landed on, which the lander now stands on
function bool IsStomp(Pawn Injured, Pawn InstigatedBy)
{
    return InstigatedBy != None && InstigatedBy != Injured && InstigatedBy.Base == Injured
        && Vehicle(Injured) == None;
}

// Applies the stomp again as DamTypeStomp, worked out as Pawn.BaseChange does,
// from scratch: TakeDamage doubles it for UDamage, and the game type scales it
// (friendly fire), again. The Crushed hit this is called from then goes on
// with 0 damage, which does nothing; if this one killed, the pawn is dying
// and ignores the second Died.
// A pancake (IsPancake) instead does PancakeDamage as DamTypePancake.
function Restomp(Pawn Injured, Pawn InstigatedBy, vector HitLocation)
{
    local float Damage;

    if ( IsPancake(InstigatedBy) )
    {
        Injured.TakeDamage(PancakeDamage, InstigatedBy, HitLocation, 0.5 * InstigatedBy.Velocity, class'DamTypePancake');
        return;
    }
    Damage = (1 - InstigatedBy.Velocity.Z / 400) * InstigatedBy.Mass / FMax(Injured.Mass, 1);
    Injured.TakeDamage(Damage, InstigatedBy, HitLocation, 0.5 * InstigatedBy.Velocity, class'DamTypeStomp');
}

// Landing at StompBoostSpeed or faster, looking nearly straight down, with the
// Shield Gun's shield up and charged (as ShieldGun.AdjustPlayerDamage checks)
function bool IsPancake(Pawn P)
{
    local ShieldGun SG;
    local WeaponFire Shield;

    if ( -P.Velocity.Z < StompBoostSpeed || vector(P.GetViewRotation()).Z > PancakeAimZ )
        return false;
    SG = ShieldGun(P.Weapon);
    if ( SG == None )
        return false;
    Shield = SG.GetFireMode(1);
    return Shield != None && Shield.bIsFiring && SG.AmmoAmount(1) > 0;
}

// For the scoreboard (UT26KillsInfo): damage to someone else's health and
// armor, without overkill, and not to teammates. Final here: Pawn.TakeDamage
// doubles UDamage before ReduceDamage, and armor after only splits it between
// armor and health.
function AddDamageDealt(Pawn Injured, Pawn InstigatedBy, int Damage)
{
    local UT26KillsInfo K;

    if ( Injured == None || InstigatedBy == None || Injured == InstigatedBy || Injured.Health <= 0 || Damage <= 0 )
        return;
    if ( InstigatedBy.PlayerReplicationInfo == None || InstigatedBy.PlayerReplicationInfo == Injured.PlayerReplicationInfo )
        return;
    if ( Level.Game.bTeamGame && Injured.GetTeamNum() == InstigatedBy.GetTeamNum() )
        return;
    Damage = Min(Damage, Injured.Health + Injured.ShieldStrength);
    K = class'UT26KillsInfo'.static.Find(InstigatedBy.PlayerReplicationInfo);
    if ( K != None )
        K.Damage += Damage;
    if ( MatchTotals != None )
        MatchTotals.Damage += Damage;
}

// After each death's stats are recorded (GameInfo.Killed: KillEvent, then
// ScoreKill), fix the victim's weapon stats (F3): kills go under the damage
// type's weapon, which for replaced weapons is still the stock one, but
// deaths while holding go under the weapon held, the UT2026 subclass, so
// each showed up twice, its kills and its deaths apart.
function ScoreKill(Controller Killer, Controller Killed)
{
    if ( Killed != None )
        MergeWeaponStats(TeamPlayerReplicationInfo(Killed.PlayerReplicationInfo));
    // a kill as the stock count has it (DeathMatch.Killed: not a suicide)
    if ( MatchTotals != None && Killer != None && Killer != Killed && Killer.PlayerReplicationInfo != None )
        MatchTotals.Kills++;
    if ( NextGameRules != None )
        NextGameRules.ScoreKill(Killer, Killed);
}

// moves the stats of UT2026 weapons onto the stock weapons they replace
function MergeWeaponStats(TeamPlayerReplicationInfo PRI)
{
    local class<Weapon> W;
    local int i, j;

    if ( PRI == None )
        return;
    for ( i = PRI.WeaponStatsArray.Length - 1; i >= 0; i-- )
    {
        W = StockWeapon(PRI.WeaponStatsArray[i].WeaponClass);
        if ( W == PRI.WeaponStatsArray[i].WeaponClass )
            continue;
        for ( j = 0; j < PRI.WeaponStatsArray.Length; j++ )
            if ( PRI.WeaponStatsArray[j].WeaponClass == W )
                break;
        if ( j == PRI.WeaponStatsArray.Length )
        {
            PRI.WeaponStatsArray.Length = j + 1;
            PRI.WeaponStatsArray[j].WeaponClass = W;
        }
        PRI.WeaponStatsArray[j].Kills += PRI.WeaponStatsArray[i].Kills;
        PRI.WeaponStatsArray[j].Deaths += PRI.WeaponStatsArray[i].Deaths;
        PRI.WeaponStatsArray[j].DeathsHolding += PRI.WeaponStatsArray[i].DeathsHolding;
        PRI.WeaponStatsArray.Remove(i, 1);
    }
}

// the stock weapon a UT2026 weapon replaces; others (and the Assault
// Shotgun, whose own damage type names it) as they are
function class<Weapon> StockWeapon(class<Weapon> W)
{
    local int i;

    if ( W == None || W.Outer != class'UT2026Rules'.Outer || W == class'UT26AssaultShotgun' )
        return W;
    for ( i = 0; i < StockWeapons.Length; i++ )
        if ( ClassIsChildOf(W, StockWeapons[i]) )
            return StockWeapons[i];
    return W;
}

// Whether P is resting on something, as when Pawn.Landed applies fall damage.
// A wall dodge happens in the air, beside a wall, which a short downward sweep
// of P's collision box doesn't touch.
function bool IsOnFloor(Pawn P)
{
    local vector HitLocation, HitNormal, Extent;

    Extent.X = P.CollisionRadius;
    Extent.Y = P.CollisionRadius;
    Extent.Z = P.CollisionHeight;
    return P.Trace(HitLocation, HitNormal, P.Location - vect(0,0,8), P.Location, true, Extent) != None;
}

defaultproperties
{
    FallDamageScale=1.100000
    UDamageMomentumScale=1.500000
    StompBoostSpeed=1200.000000
    StompDamageMult=10
    PancakeDamage=1000
    PancakeAimZ=-0.940000
    StockWeapons(0)=Class'UTClassic.ClassicSniperRifle'
    StockWeapons(1)=Class'XWeapons.SniperRifle'
    StockWeapons(2)=Class'XWeapons.AssaultRifle'
    StockWeapons(3)=Class'XWeapons.BioRifle'
    StockWeapons(4)=Class'XWeapons.FlakCannon'
    StockWeapons(5)=Class'XWeapons.LinkGun'
    StockWeapons(6)=Class'XWeapons.Minigun'
    StockWeapons(7)=Class'XWeapons.RocketLauncher'
    StockWeapons(8)=Class'XWeapons.ShieldGun'
    StockWeapons(9)=Class'XWeapons.ShockRifle'
    StockWeapons(10)=Class'XWeapons.TransLauncher'
}
