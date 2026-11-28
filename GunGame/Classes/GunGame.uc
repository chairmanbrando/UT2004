//==============================================================================
//  Gun Game: a deathmatch where everyone climbs a ladder of weapons (Tiers).
//  You hold your tier's weapon and a Shield Gun. A kill with it moves you up a tier
//  and swaps your gun; dying moves you down one (except to the Redeemer). A
//  kill with the last tier's weapon wins. (A Translocator tier's kill, wherever
//  it is on the ladder, is a telefrag.)
//  - Only a kill with your current tier's weapon counts, so one rocket or
//    shock combo that kills several still moves you up once: after the first,
//    your gun is the next tier's, and the rest are the old one's. (Also at most
//    one tier per tick, for tiers sharing a weapon: Assault Rifle, then dual.)
//  - Kill credit checks the tier gun is a subclass of the damage type's weapon.
//  - Everyone always has a Shield Gun (BackupWeapon). Out of ammo, a kill
//    with it refills your tier weapon, but no promotion.
//  - Weapon pickups and lockers are removed, weapon bases hidden
//    (GunGameMutator). Ammo pickups (AmmoPickups) are the map's, none (tier
//    weapons start with double ammo), or any of them ammo for your tier weapon
//    (PickupQuery). Adrenaline is off unless turned on (bAdrenaline); while
//    it's off, dying BoostDeaths times in a row on tier 1 gets you the Booster
//    till you're promoted (GunGameBoost).
//  - Score is your tier (tiers completed), so the stock HUD and scoreboard
//    rank by it; GoalScore is the number of tiers, so the stock CheckScore
//    ends the match on the last tier's kill.
//  - Bots on the Translocator tier throw the disc at enemies and telefrag
//    anyone who's on it (BotTelefrag).
//==============================================================================

class GunGame extends xDeathMatch
    config;

struct TierEntry
{
    var string WeaponClassName;
    var int Ammo, AltAmmo;  // starting ammo for primary and alt fire, if not 0, for the ammo's InitialAmount
};
var config array<TierEntry> Tiers;
var array<TierEntry> DefaultTiers;  // the standard ladder: Tiers' default, and the tier editor's Defaults
var config int AmmoPickups;         // 0 none, 1 the map's, 2 any one is ammo for your tier weapon
var config bool bDeathDemotes;      // any death moves you down a tier, not only suicides
var config bool bAdrenaline;        // adrenaline, its pickups and combos as in Deathmatch; else none
var config int BoostDeaths;         // without bAdrenaline, deaths in a row on tier 1 for the Booster until promoted (0 off)

var GunGameGRI GGRI;
var int TierAmmo[32], TierAltAmmo[32];  // the loaded tiers' Ammo and AltAmmo (GGRI's TierWeapons' indexes)
var class<Weapon> BackupWeapon;         // resolved from BackupWeaponName
var string BackupWeaponName;
var class<DamageType> KillDamageType;   // the current death's, for ScoreKill
var float NextAmmoCheck;
var bool bMakingDual;       // MakeDual's pickup is spawning, for GunGameMutator to let through
var Pickup DualPickup;      // MakeDual's pickup, which nobody can pick up (PickupQuery)

// bots on the Translocator tier (BotTelefrag)
var float BotThrowRange;        // throw the disc at enemies this close and in sight
var float BotThrowInterval;     // at most once per this long
var float BotBeaconLife;        // take a disc back after this long with no one on it

var localized string GunGameGroup;
var localized string AmmoPickupsText, AmmoPickupsDesc, AmmoPickupsOptions;
var localized string AdrenalineText, AdrenalineDesc;
var localized string BoostDeathsText, BoostDeathsDesc;
var localized string DeathDemotesText, DeathDemotesDesc;
var localized string TiersText, TiersDesc;
var string TierPage;

event InitGame(string Options, out string Error)
{
    Super.InitGame(Options, Error);

    bAllowTrans = false;
    bAllowWeaponThrowing = false;
    MaxLives = 0;
}

// (InitGame runs before PreBeginPlay spawns the GRI, so the tiers go here)
function InitGameReplicationInfo()
{
    Super.InitGameReplicationInfo();
    SetupTiers();
}

// A weapon class by name, as the mutators replace it (the stock Sniper Rifles
// mutator's, say): they're all added by now (InitGame)
function class<Weapon> LoadWeapon(string ClassName)
{
    if ( BaseMutator != None )
        ClassName = BaseMutator.GetInventoryClassOverride(ClassName);
    return class<Weapon>(DynamicLoadObject(ClassName, class'Class', true));
}

// A tier's weapon, and whether it's two of them: DualAssaultRifle stands for
// two Assault Rifles, as the mutators replace that
function class<Weapon> LoadTierWeapon(string ClassName, out byte bDual)
{
    local class<Weapon> W;

    W = class<Weapon>(DynamicLoadObject(ClassName, class'Class', true));
    bDual = byte(W != None && ClassIsChildOf(W, class'DualAssaultRifle'));
    if ( bDual != 0 )
        ClassName = "XWeapons.AssaultRifle";
    return LoadWeapon(ClassName);
}

// The tier weapons, into the GRI (which clients use for names), and the goal
// score: the number of tiers.
function SetupTiers()
{
    local class<Weapon> W;
    local int i, n;
    local byte bDual;

    GGRI = GunGameGRI(GameReplicationInfo);
    if ( GGRI == None )
    {
        log("GunGame: no GunGameGRI", 'Error');
        return;
    }
    if ( Tiers.Length == 0 )
        Tiers = DefaultTiers;
    for ( i = 0; i < Tiers.Length && n < ArrayCount(GGRI.TierWeapons); i++ )
    {
        W = LoadTierWeapon(Tiers[i].WeaponClassName, bDual);
        if ( W == None )
        {
            log("GunGame: can't load tier weapon"@Tiers[i].WeaponClassName, 'Warning');
            continue;
        }
        GGRI.TierWeapons[n] = W;
        GGRI.TierDual[n] = bDual;
        TierAmmo[n] = Tiers[i].Ammo;
        TierAltAmmo[n] = Tiers[i].AltAmmo;
        n++;
    }
    GGRI.NumTiers = n;
    if ( n == 0 )
        log("GunGame: no tier weapons", 'Error');

    BackupWeapon = LoadWeapon(BackupWeaponName);

    GoalScore = n;
    GGRI.GoalScore = n;
}

// ---- players' tiers ----

// C's tier info, made the first time it's needed
function GunGamePRI GetInfo(Controller C)
{
    local GunGamePRI I;

    if ( C == None || C.PlayerReplicationInfo == None )
        return None;
    I = class'GunGamePRI'.static.Find(C.PlayerReplicationInfo);
    if ( I == None )
    {
        I = Spawn(class'GunGamePRI', C);
        I.NextReplicationInfo = C.PlayerReplicationInfo.CustomReplicationInfo;
        C.PlayerReplicationInfo.CustomReplicationInfo = I;
    }
    return I;
}

function Logout(Controller Exiting)
{
    local GunGamePRI I;

    if ( Exiting.PlayerReplicationInfo != None )
    {
        I = class'GunGamePRI'.static.Find(Exiting.PlayerReplicationInfo);
        if ( I != None )
            I.Destroy();
    }
    Super.Logout(Exiting);
}

function SetTier(Controller C, GunGamePRI I, int Tier)
{
    I.Tier = Tier;
    C.PlayerReplicationInfo.Score = Tier;
    C.PlayerReplicationInfo.NetUpdateTime = Level.TimeSeconds - 1;
}

// the center-screen message about C's tier (GunGameMessage)
function TierMessage(Controller C, int Kind, int Tier)
{
    if ( PlayerController(C) != None )
        PlayerController(C).ReceiveLocalizedMessage(class'GunGameMessage', Kind * 100 + Tier, C.PlayerReplicationInfo);
}

// a message about C's tier to everyone else (spectators too)
function TierMessageOthers(Controller C, int Kind, int Tier)
{
    local Controller Other;

    for ( Other = Level.ControllerList; Other != None; Other = Other.NextController )
        if ( Other != C && PlayerController(Other) != None )
            PlayerController(Other).ReceiveLocalizedMessage(class'GunGameMessage', Kind * 100 + Tier, C.PlayerReplicationInfo);
}

// ---- weapons ----

// Called from GameInfo.RestartPlayer on every spawn (by any state's), instead
// of the pawn's own default inventory
function AddDefaultInventory(Pawn PlayerPawn)
{
    local GunGamePRI I;

    if ( !bAdrenaline && PlayerPawn.Controller != None )
    {
        PlayerPawn.Controller.bAdrenalineEnabled = false;
        PlayerPawn.Controller.Adrenaline = 0;
    }
    I = GetInfo(PlayerPawn.Controller);
    if ( I != None && UnrealPawn(PlayerPawn) != None )
        GiveTierWeapon(UnrealPawn(PlayerPawn), I);
    SetPlayerDefaults(PlayerPawn);
    if ( I != None && !bAdrenaline && BoostDeaths > 0 && I.Tier == 0 && I.BottomDeaths >= BoostDeaths )
        StartBoost(xPawn(PlayerPawn), I.BottomDeaths == BoostDeaths);
}

// The Booster for a player who keeps dying on tier 1, till promoted; the
// message the first time
function StartBoost(xPawn P, bool bAnnounce)
{
    if ( P == None || P.CurrentCombo != None )
        return;
    P.CurrentCombo = Spawn(class'GunGameBoost', P);
    if ( bAnnounce && P.CurrentCombo != None )
        TierMessage(P.Controller, 6, 0);
}

function StopBoost(Pawn P)
{
    if ( xPawn(P) != None && GunGameBoost(xPawn(P).CurrentCombo) != None )
        xPawn(P).CurrentCombo.Destroy();
}

// Replaces P's weapons with its tier's, full of ammo, and the Shield Gun
// everyone has (BackupWeapon, kept if P has it already), on the Translocator
// tier too: shielding up on the way to a telefrag. Bots there stick with the
// Translocator (GunGameBot.RateWeapon).
function GiveTierWeapon(UnrealPawn P, GunGamePRI I)
{
    local Weapon W;
    local int Tier;
    local bool bBackupWeapon;

    I.bBackup = false;
    I.bAmmoMessagePending = false;
    I.bWeaponPending = false;
    I.bRearmPending = false;
    if ( GGRI == None || GGRI.NumTiers == 0 )
    {
        RemoveWeapons(P, None);
        return;
    }
    Tier = Min(I.Tier, GGRI.NumTiers - 1);
    bBackupWeapon = BackupWeapon != None;
    if ( bBackupWeapon )
        RemoveWeapons(P, BackupWeapon);
    else
        RemoveWeapons(P, None);
    if ( bBackupWeapon && P.FindInventoryType(BackupWeapon) == None )
        GiveWeapon(P, BackupWeapon);

    W = Weapon(P.FindInventoryType(GGRI.TierWeapons[Tier]));     // the Shield Gun tier's
    if ( W == None )
        W = GiveWeapon(P, GGRI.TierWeapons[Tier]);
    if ( W != None )
    {
        if ( GGRI.TierDual[Tier] != 0 )
            MakeDual(W);
        FillAmmo(W, Tier);
    }
    SelectWeapon(P, W);
}

// Switches P to W by name: the Shield Gun could rank above it (the
// Translocator's), for "best weapon"
function SelectWeapon(Pawn P, Weapon W)
{
    if ( P.Controller == None )
        return;
    if ( W != None && W.HasAmmo() )
        P.Controller.ClientSetWeapon(W.Class);
    else
        P.Controller.ClientSwitchToBestWeapon();
}

function Weapon GiveWeapon(Pawn P, class<Weapon> WeaponClass)
{
    local Weapon W;

    if ( WeaponClass == None )
        return None;
    W = Spawn(WeaponClass,,, P.Location);
    if ( W != None )
    {
        W.GiveTo(P);
        if ( W != None )
            W.bCanThrow = false;    // nothing drops on death either
    }
    return W;
}

// Destroys P's weapons but those of class Keep. Mines and sticky grenades go
// quietly, where the weapons' own Destroyed would set them off (which could
// kill you just as you're promoted). Firing is stopped first: beams and
// spin-ups (Link Gun, Minigun) loop a sound on the pawn that only their
// StopFiring clears.
function RemoveWeapons(Pawn P, class<Weapon> Keep)
{
    local Inventory Inv, Next;
    local Weapon W;
    local WeaponFire F;
    local int i;
    local bool bRemoved;

    for ( Inv = P.Inventory; Inv != None; Inv = Next )
    {
        Next = Inv.Inventory;
        W = Weapon(Inv);
        if ( W == None || W.Class == Keep )
            continue;
        bRemoved = true;

        for ( i = 0; i < 2; i++ )
        {
            F = W.GetFireMode(i);
            if ( F != None && F.bIsFiring )
            {
                F.bIsFiring = false;
                F.StopFiring();
            }
        }

        if ( ONSMineLayer(W) != None )
        {
            for ( i = 0; i < ONSMineLayer(W).Mines.Length; i++ )
                if ( ONSMineLayer(W).Mines[i] != None )
                    ONSMineLayer(W).Mines[i].Destroy();
            ONSMineLayer(W).Mines.Length = 0;
        }
        else if ( ONSGrenadeLauncher(W) != None )
        {
            for ( i = 0; i < ONSGrenadeLauncher(W).Grenades.Length; i++ )
                if ( ONSGrenadeLauncher(W).Grenades[i] != None )
                {
                    ONSGrenadeLauncher(W).Grenades[i].bNoFX = true;
                    ONSGrenadeLauncher(W).Grenades[i].Destroy();
                }
            ONSGrenadeLauncher(W).Grenades.Length = 0;
        }
        // the dual Assault Rifle's second third-person gun, which only its
        // DetachFromPawn (putting it away) removes
        else if ( AssaultRifle(W) != None && AssaultRifle(W).OffhandActor != None )
        {
            AssaultRifle(W).OffhandActor.Destroy();
            AssaultRifle(W).OffhandActor = None;
        }
        W.Destroy();
    }

    // whatever's left of a weapon's looping sound, and a sniper's zoom (the
    // player's, which only the weapon's own zoom-out resets)
    if ( bRemoved )
    {
        P.AmbientSound = None;
        P.SoundVolume = P.default.SoundVolume;
        P.SoundPitch = P.default.SoundPitch;
        if ( PlayerController(P.Controller) != None )
            PlayerController(P.Controller).EndZoom();
    }
}

// Two at once, as picking up a second one does: through the weapon's own
// HandlePickupQuery, so a subclass's own dual-wielding applies. (Stock fires
// 1.8x as fast; a mutator's rifle may do it its own way, which setting the
// stock rate here would undo.) The pickup is let
// past GunGameMutator, which removes weapon pickups (bMakingDual), but nobody
// can pick it up (DualPickup, PickupQuery): it's only handed to the weapon,
// and goes straight away.
function MakeDual(Weapon W)
{
    local AssaultRifle AR;

    AR = AssaultRifle(W);
    if ( AR == None || AR.bDualMode || AR.PickupClass == None || AR.Owner == None )
        return;

    bMakingDual = true;
    DualPickup = Spawn(AR.PickupClass,,, AR.Owner.Location);
    bMakingDual = false;
    if ( DualPickup == None )
    {
        log("GunGame: couldn't spawn"@AR.PickupClass@"to make"@AR@"dual", 'Warning');
        return;
    }
    AR.HandlePickupQuery(DualPickup);
    if ( !DualPickup.bDeleteMe )
        DualPickup.Destroy();
    DualPickup = None;
}

// W's ammo for fire mode m, unless it has none of its own or shares mode 0's
function bool HasAmmoMode(Weapon W, int m)
{
    return W.AmmoClass[m] != None && (m == 0 || W.AmmoClass[1] != W.AmmoClass[0]);
}

// Weapons whose ammo isn't really ammo: the Shield Gun and Translocator
// recharge on their own, the Redeemer is one shot, and the instagib rifle
// never runs out. No any-weapon pickups for them.
function bool UsesAmmo(class<Weapon> W)
{
    return !ClassIsChildOf(W, class'ShieldGun') && !ClassIsChildOf(W, class'TransLauncher')
        && !ClassIsChildOf(W, class'Redeemer') && !ClassIsChildOf(W, class'SuperShockRifle');
}

// Tier weapon W's starting ammo for mode m: the tier's Ammo or AltAmmo, or
// else its ammo's InitialAmount, doubled for dual weapons and again without
// ammo pickups, at most its max.
function int StartAmmo(Weapon W, int m, int Tier)
{
    local int n;

    if ( m == 0 )
        n = TierAmmo[Tier];
    else
        n = TierAltAmmo[Tier];
    if ( n <= 0 )
        n = W.AmmoClass[m].default.InitialAmount;
    if ( GGRI.TierDual[Tier] != 0 )
        n *= 2;
    if ( AmmoPickups == 0 )
        n *= 2;
    return Min(n, W.MaxAmmo(m));
}

// tops tier weapon W's ammo up to its starting amount
function FillAmmo(Weapon W, int Tier)
{
    local int m, Target;

    for ( m = 0; m < 2; m++ )
    {
        if ( !HasAmmoMode(W, m) )
            continue;
        Target = StartAmmo(W, m, Tier);
        if ( W.AmmoAmount(m) < Target )
            W.AddAmmo(Target - W.AmmoAmount(m), m);
    }
}

// No ammo left to fire. Not Weapon.HasAmmo: the Mine Layer's and Grenade
// Launcher's count their mines and grenades still out as ammo (to keep them in
// hand for steering or detonating them), and mines can be out for good.
function bool IsEmpty(Weapon W)
{
    local int m;

    for ( m = 0; m < 2; m++ )
        if ( HasAmmoMode(W, m) && W.AmmoAmount(m) > 0 )
            return false;
    return true;
}

// With any-weapon ammo pickups, every ammo pickup is ammo for your tier
// weapon: the amount its own pickup gives.
function bool PickupQuery(Pawn Other, Pickup Item)
{
    // MakeDual's, touched as it spawns: only for the weapon it's handed to
    if ( Item != None && Item == DualPickup )
        return false;
    if ( AmmoPickups == 2 && Ammo(Item) != None )
    {
        AnyAmmoPickup(Other, Ammo(Item));
        return false;   // handled here, or left where it is
    }
    return Super.PickupQuery(Other, Item);
}

function AnyAmmoPickup(Pawn P, Ammo Item)
{
    local GunGamePRI I;
    local Weapon W;
    local class<Ammo> PickupClass;
    local int m, n;
    local bool bTaken;

    I = GetInfo(P.Controller);
    if ( I == None )
        return;
    W = FindTierWeapon(P, I);
    if ( W == None || !UsesAmmo(W.Class) )
        return;

    for ( m = 0; m < 2; m++ )
    {
        if ( !HasAmmoMode(W, m) || W.AmmoAmount(m) >= W.MaxAmmo(m) )
            continue;
        if ( AssaultRifle(W) != None && m == 0 )
            n = 50;     // as AssaultRifle.HandlePickupQuery: its pickup is grenades, plus 50 bullets
        else
        {
            PickupClass = class<Ammo>(W.AmmoClass[m].default.PickupClass);
            if ( PickupClass == None )
                continue;
            n = PickupClass.default.AmmoAmount;
        }
        W.AddAmmo(n, m);
        bTaken = true;
    }
    if ( !bTaken )
        return;

    // as Pickup.AnnouncePickup, but the message names the tier weapon's ammo
    P.MakeNoise(0.2);
    if ( P.Controller != None )
    {
        P.Controller.HandlePickup(Item);    // bots: on to the next goal
        PickupClass = class<Ammo>(W.AmmoClass[0].default.PickupClass);
        if ( PickupClass == None )
            PickupClass = Item.Class;
        if ( PlayerController(P.Controller) != None )
            PlayerController(P.Controller).ReceiveLocalizedMessage(Item.MessageClass,,,, PickupClass);
    }
    Item.PlaySound(Item.PickupSound, SLOT_Interact);
    Item.SetRespawn();
}

function Weapon FindTierWeapon(Pawn P, GunGamePRI I)
{
    if ( GGRI == None || I.Tier >= GGRI.NumTiers )
        return None;
    return Weapon(P.FindInventoryType(GGRI.TierWeapons[I.Tier]));
}

// The Shield Gun and Translocator recharge on their own (and the
// Translocator's charge isn't ammo IsEmpty sees): no running out, no refills
function bool SelfCharging(class<Weapon> W)
{
    return W == None || W == BackupWeapon || ClassIsChildOf(W, class'ShieldGun')
        || ClassIsChildOf(W, class'TransLauncher');
}

// Out of ammo (bBackup): on the Shield Gun everyone has, whose kills refill
// the tier weapon (Rearm), as ammo for it from a pickup does. (Switching off
// the empty weapon is the stock auto-switch.)
function CheckAmmo(UnrealPawn P, GunGamePRI I)
{
    local Weapon W;

    W = FindTierWeapon(P, I);
    if ( W == None || SelfCharging(W.Class) )
        return;
    if ( !I.bBackup )
    {
        if ( IsEmpty(W) )
        {
            I.bBackup = true;
            I.bAmmoMessagePending = true;
        }
    }
    else if ( !IsEmpty(W) )
    {
        EndBackup(P, I, W);
        return;
    }

    // bots off the empty weapon, which the Mine Layer and Grenade Launcher
    // don't auto-switch from while their mines or grenades are out
    if ( I.bBackup && Bot(P.Controller) != None && P.Weapon == W && P.PendingWeapon == None )
        P.Controller.SwitchToBestWeapon();

    // the message once they're on the Shield Gun, not while they're still
    // steering mines or setting off grenades
    if ( I.bAmmoMessagePending && P.Weapon != None && P.Weapon.Class == BackupWeapon )
    {
        I.bAmmoMessagePending = false;
        TierMessage(P.Controller, 2, I.Tier);
    }
}

// a Shield Gun kill: the tier weapon refilled. Out of ammo, back to it;
// otherwise the message only if that added any (they keep the Shield Gun
// they switched to).
function Rearm(UnrealPawn P, GunGamePRI I)
{
    local Weapon W;
    local int OldAmmo;

    I.bRearmPending = false;
    W = FindTierWeapon(P, I);
    if ( W == None )
    {
        GiveTierWeapon(P, I);
        return;
    }
    OldAmmo = W.AmmoAmount(0) + W.AmmoAmount(1);
    FillAmmo(W, I.Tier);
    if ( I.bBackup )
        EndBackup(P, I, W);
    else if ( W.AmmoAmount(0) + W.AmmoAmount(1) > OldAmmo )
        TierMessage(P.Controller, 3, I.Tier);
}

// back from the Shield Gun to the tier weapon, if it's the one in hand
function EndBackup(UnrealPawn P, GunGamePRI I, Weapon W)
{
    I.bBackup = false;
    I.bAmmoMessagePending = false;
    if ( P.Weapon == None || P.Weapon.Class == BackupWeapon )
        SelectWeapon(P, W);
    TierMessage(P.Controller, 3, I.Tier);
}

// ---- kills ----

function Killed(Controller Killer, Controller Killed, Pawn KilledPawn, class<DamageType> damageType)
{
    KillDamageType = damageType;
    Super.Killed(Killer, Killed, KilledPawn, damageType);
    KillDamageType = None;
}

// DeathMatch's and GameInfo's, with tiers for scores
function ScoreKill(Controller Killer, Controller Other)
{
    local PlayerReplicationInfo OtherPRI;
    local GunGamePRI I;
    local class<DamageType> DamageType;

    DamageType = KillDamageType;
    KillDamageType = None;

    if ( Other != None )
    {
        OtherPRI = Other.PlayerReplicationInfo;
        if ( OtherPRI != None )
            OtherPRI.NumLives++;
    }

    if ( bAllowTaunts && (Killer != None) && (Killer != Other) && Killer.AutoTaunt()
        && (Killer.PlayerReplicationInfo != None) && (Killer.PlayerReplicationInfo.VoiceType != None) )
    {
        if ( Killer.IsA('PlayerController') )
            Killer.SendMessage(OtherPRI, 'AUTOTAUNT', Killer.PlayerReplicationInfo.VoiceType.static.PickRandomTauntFor(Killer, false, false), 10, 'GLOBAL');
        else
            Killer.SendMessage(OtherPRI, 'AUTOTAUNT', Killer.PlayerReplicationInfo.VoiceType.static.PickRandomTauntFor(Killer, false, true), 10, 'GLOBAL');
    }

    if ( Killer != None && Killer != Other && Killer.PlayerReplicationInfo != None )
    {
        Killer.PlayerReplicationInfo.Kills++;
        I = GetInfo(Killer);
        if ( I != None )
            I.Kills++;
        ScoreEvent(Killer.PlayerReplicationInfo, 1, "frag");
    }

    if ( Other != None )
        Demote(Other, DamageType, Killer == None || Killer == Other);
    if ( Killer != None && Killer != Other )
        CreditKill(Killer, DamageType);

    if ( GameRulesModifiers != None )
        GameRulesModifiers.ScoreKill(Killer, Other);

    if ( Killer != None && Killer.PlayerReplicationInfo != None )
        CheckScore(Killer.PlayerReplicationInfo);

    if ( bAdjustSkill && Killer != None && Other != None
        && (Killer.IsA('PlayerController') || Other.IsA('PlayerController')) )
    {
        if ( Killer.IsA('AIController') )
            AdjustSkill(AIController(Killer), PlayerController(Other), true);
        if ( Other.IsA('AIController') )
            AdjustSkill(AIController(Other), PlayerController(Killer), false);
    }
}

// Any death but the Redeemer's moves you down a tier (only suicides, without
// bDeathDemotes). A suicide on the tier after the Redeemer's (which would get
// you the Redeemer back, again and again) moves you to the bottom; not one by
// the Redeemer, which doesn't move you down (your own blast, killing someone
// and you, the kill moving you up first).
function Demote(Controller C, class<DamageType> DamageType, bool bSuicide)
{
    local GunGamePRI I;

    I = GetInfo(C);
    if ( I == None )
        return;
    if ( I.Tier == 0 && !bSuicide )     // suicides don't, or you could start with the Booster
        I.BottomDeaths++;
    I.bBackup = false;
    I.bAmmoMessagePending = false;
    I.bWeaponPending = false;
    I.bRearmPending = false;
    if ( DamageType != None && ClassIsChildOf(DamageType, class'DamTypeRedeemer') )
        return;
    if ( bSuicide && GGRI != None && I.Tier > 0 && I.Tier < GGRI.NumTiers
        && ClassIsChildOf(GGRI.TierWeapons[I.Tier - 1], class'Redeemer') )
    {
        SetTier(C, I, 0);
        TierMessage(C, 4, 0);
        TierMessageOthers(C, 5, 0);
        return;
    }
    if ( !bDeathDemotes && !bSuicide )
        return;
    if ( I.Tier > 0 && (GGRI == None || I.Tier < GGRI.NumTiers) )
    {
        SetTier(C, I, I.Tier - 1);
        TierMessage(C, 1, I.Tier);
    }
}

// The weapon a kill was made with: the damage type's. Telefrags are the
// Translocator's.
function class<Weapon> KillWeapon(class<DamageType> DamageType)
{
    if ( DamageType == None )
        return None;
    if ( ClassIsChildOf(DamageType, class'DamTypeTelefragged') )
        return class'TransLauncher';
    if ( class<WeaponDamageType>(DamageType) != None )
        return class<WeaponDamageType>(DamageType).default.WeaponClass;
    return None;
}

// A kill with your tier's weapon moves you up (and swaps your gun next tick,
// outside whatever's dealing the damage); one with the backup Shield Gun
// refills your tier weapon, out of ammo or not.
function CreditKill(Controller C, class<DamageType> DamageType)
{
    local GunGamePRI I;
    local class<Weapon> W;

    I = GetInfo(C);
    if ( I == None || GGRI == None || I.Tier >= GGRI.NumTiers || I.LastCreditTime == Level.TimeSeconds )
        return;
    W = KillWeapon(DamageType);
    if ( W == None )
        return;

    if ( ClassIsChildOf(GGRI.TierWeapons[I.Tier], W) )
    {
        I.LastCreditTime = Level.TimeSeconds;
        SetTier(C, I, I.Tier + 1);
        I.BottomDeaths = 0;
        StopBoost(C.Pawn);
        if ( I.Tier < GGRI.NumTiers )
        {
            I.bWeaponPending = true;
            TierMessage(C, 0, I.Tier);
        }
    }
    else if ( BackupWeapon != None && ClassIsChildOf(BackupWeapon, W) && !SelfCharging(GGRI.TierWeapons[I.Tier]) )
    {
        I.LastCreditTime = Level.TimeSeconds;
        I.bRearmPending = true;
    }
}

// ---- every tick: weapon swaps, ammo, bots ----

function Tick(float DeltaTime)
{
    local Controller C;
    local UnrealPawn P;
    local GunGamePRI I;
    local bool bCheckAmmo;

    Super.Tick(DeltaTime);
    if ( bGameEnded )
        return;

    if ( Level.TimeSeconds >= NextAmmoCheck )
    {
        bCheckAmmo = true;
        NextAmmoCheck = Level.TimeSeconds + 0.25;
    }

    for ( C = Level.ControllerList; C != None; C = C.NextController )
    {
        // a player guiding a Redeemer warhead is its pawn: wait
        P = UnrealPawn(C.Pawn);
        if ( P == None || P.Health <= 0 || C.PlayerReplicationInfo == None )
            continue;
        I = class'GunGamePRI'.static.Find(C.PlayerReplicationInfo);
        if ( I == None )
            continue;

        if ( I.bWeaponPending )
            GiveTierWeapon(P, I);
        else if ( I.bRearmPending )
            Rearm(P, I);
        else if ( bCheckAmmo )
            CheckAmmo(P, I);


        if ( Bot(C) != None )
            BotTelefrag(Bot(C), P, I);
    }
}

// DeathMatch's, with a GunGameBot for the roster's controller class
function Bot SpawnBot(optional string BotName)
{
    local Bot NewBot;
    local RosterEntry Chosen;
    local UnrealTeamInfo BotTeam;

    BotTeam = GetBotTeam();
    Chosen = BotTeam.ChooseBotClass(BotName);
    if ( Chosen.PawnClass == None )
        Chosen.Init();
    NewBot = Spawn(class'GunGameBot');
    if ( NewBot != None )
        InitializeBot(NewBot, BotTeam, Chosen);
    return NewBot;
}

// A bot with the Translocator throws its disc at an enemy in sight and close
// (BotThrowRange), then translocates when anyone is standing on it: the warp
// telefrags them. A disc of these no one gets onto is taken back after a
// while. Further off, bots get around with the Translocator as stock bots do
// (hopping along their paths, GunGameBot making them keen to), and those
// discs are theirs to manage, but for a telefrag if one lands on someone.
function BotTelefrag(Bot B, UnrealPawn P, GunGamePRI I)
{
    local TransLauncher T;
    local TransBeacon Beacon;
    local WeaponFire F;
    local Controller C;
    local Pawn E;
    local vector Diff;
    local float DiffZ;

    T = TransLauncher(P.FindInventoryType(class'TransLauncher'));
    if ( T == None )
        return;

    if ( T.TransBeacon == None )
    {
        E = B.Enemy;
        if ( E == None || E.Health <= 0 || Level.TimeSeconds < I.NextBotThrow || T.AmmoChargeF < 1 || B.bPreparingMove )
            return;
        if ( VSize(E.Location - P.Location) > BotThrowRange || !B.LineOfSightTo(E) )
            return;

        // as TransLauncher.FireHack, at the enemy (leading them a little)
        F = T.GetFireMode(0);
        if ( P.Weapon == T )
        {
            F.PlayFiring();
            F.FlashMuzzleFlash();
            F.StartMuzzleSmoke();
            T.IncrementFlashCount(0);
        }
        Beacon = TransBeacon(ProjectileFire(F).SpawnProjectile(P.Location, rotator(E.Location - P.Location)));
        if ( Beacon != None )
        {
            Beacon.bNoAI = true;
            Beacon.Velocity = B.AdjustToss(Beacon.Speed, Beacon.Location, E.Location + 0.4 * E.Velocity, false);
        }
        I.NextBotThrow = Level.TimeSeconds + BotThrowInterval;
        I.BeaconTime = Level.TimeSeconds;
        I.Beacon = Beacon;
        return;
    }

    Beacon = T.TransBeacon;
    if ( Beacon.Disrupted() )
    {
        Beacon.Destroy();
        T.TransBeacon = None;
        return;
    }

    // anyone whose collision the bot would overlap there
    for ( C = Level.ControllerList; C != None; C = C.NextController )
    {
        E = C.Pawn;
        if ( E == None || E == P || E.Health <= 0 )
            continue;
        Diff = Beacon.Location - E.Location;
        DiffZ = Diff.Z;
        Diff.Z = 0;
        if ( VSize(Diff) < E.CollisionRadius + P.CollisionRadius && Abs(DiffZ) < E.CollisionHeight + P.CollisionHeight )
        {
            F = T.GetFireMode(1);
            if ( F.AllowFire() )
                F.DoFireEffect();
            return;
        }
    }

    if ( Beacon == I.Beacon && Level.TimeSeconds - I.BeaconTime > BotBeaconLife )
    {
        Beacon.Destroy();
        T.TransBeacon = None;
    }
}

// ---- settings ----

static function FillPlayInfo(PlayInfo PlayInfo)
{
    Super.FillPlayInfo(PlayInfo);
    PlayInfo.AddSetting(default.GunGameGroup, "bDeathDemotes", default.DeathDemotesText, 0, 0, "Check");
    PlayInfo.AddSetting(default.GunGameGroup, "AmmoPickups", default.AmmoPickupsText, 0, 1, "Select", default.AmmoPickupsOptions);
    PlayInfo.AddSetting(default.GunGameGroup, "bAdrenaline", default.AdrenalineText, 0, 2, "Check");
    PlayInfo.AddSetting(default.GunGameGroup, "BoostDeaths", default.BoostDeathsText, 0, 2, "Text", "2;0:99");
    PlayInfo.AddSetting(default.GunGameGroup, "Tiers", default.TiersText, 0, 3, "Custom", ";;" $ default.TierPage);
}

static event string GetDescriptionText(string PropName)
{
    switch ( PropName )
    {
        case "AmmoPickups":     return default.AmmoPickupsDesc;
        case "bAdrenaline":     return default.AdrenalineDesc;
        case "BoostDeaths":     return default.BoostDeathsDesc;
        case "bDeathDemotes":   return default.DeathDemotesDesc;
        case "Tiers":           return default.TiersDesc;
    }
    return Super.GetDescriptionText(PropName);
}

// settings that tiers decide
static event bool AcceptPlayInfoProperty(string PropertyName)
{
    if ( PropertyName == "GoalScore" || PropertyName == "MaxLives" || PropertyName == "LateEntryLives"
        || PropertyName == "bWeaponStay" || PropertyName == "bAllowTrans" || PropertyName == "bAllowWeaponThrowing" )
        return false;
    return Super.AcceptPlayInfoProperty(PropertyName);
}

defaultproperties
{
    Tiers(0)=(WeaponClassName="GunGame.DualAssaultRifle")
    Tiers(1)=(WeaponClassName="XWeapons.Minigun")
    Tiers(2)=(WeaponClassName="XWeapons.LinkGun")
    Tiers(3)=(WeaponClassName="Onslaught.ONSMineLayer")
    Tiers(4)=(WeaponClassName="Onslaught.ONSGrenadeLauncher")
    Tiers(5)=(WeaponClassName="XWeapons.Redeemer")
    Tiers(6)=(WeaponClassName="XWeapons.FlakCannon")
    Tiers(7)=(WeaponClassName="XWeapons.RocketLauncher")
    Tiers(8)=(WeaponClassName="XWeapons.ShockRifle")
    Tiers(9)=(WeaponClassName="UTClassic.ClassicSniperRifle")
    Tiers(10)=(WeaponClassName="XWeapons.SniperRifle")
    Tiers(11)=(WeaponClassName="XWeapons.SuperShockRifle")
    Tiers(12)=(WeaponClassName="XWeapons.BioRifle")
    Tiers(13)=(WeaponClassName="XWeapons.TransLauncher")
    DefaultTiers(0)=(WeaponClassName="GunGame.DualAssaultRifle")
    DefaultTiers(1)=(WeaponClassName="XWeapons.Minigun")
    DefaultTiers(2)=(WeaponClassName="XWeapons.LinkGun")
    DefaultTiers(3)=(WeaponClassName="Onslaught.ONSMineLayer")
    DefaultTiers(4)=(WeaponClassName="Onslaught.ONSGrenadeLauncher")
    DefaultTiers(5)=(WeaponClassName="XWeapons.Redeemer")
    DefaultTiers(6)=(WeaponClassName="XWeapons.FlakCannon")
    DefaultTiers(7)=(WeaponClassName="XWeapons.RocketLauncher")
    DefaultTiers(8)=(WeaponClassName="XWeapons.ShockRifle")
    DefaultTiers(9)=(WeaponClassName="UTClassic.ClassicSniperRifle")
    DefaultTiers(10)=(WeaponClassName="XWeapons.SniperRifle")
    DefaultTiers(11)=(WeaponClassName="XWeapons.SuperShockRifle")
    DefaultTiers(12)=(WeaponClassName="XWeapons.BioRifle")
    DefaultTiers(13)=(WeaponClassName="XWeapons.TransLauncher")
    AmmoPickups=1
    bDeathDemotes=True
    BoostDeaths=3
    BackupWeaponName="XWeapons.ShieldGun"
    BotThrowRange=800.000000
    BotThrowInterval=1.000000
    BotBeaconLife=4.000000
    GunGameGroup="Gun Game"
    AmmoPickupsText="Ammo Pickups"
    AmmoPickupsDesc="None: tier weapons start with double ammo. Default: ammo pickups as usual. Any Weapon: every ammo pickup is ammo for your tier weapon (not the Shield Gun, Translocator or Redeemer)."
    AmmoPickupsOptions="0;None;1;Default;2;Any Weapon"
    BoostDeathsText="Boost After Deaths"
    AdrenalineText="Enable Adrenaline"
    AdrenalineDesc="Adrenaline, its pickups and combos, as in Deathmatch. Off: none of them."
    BoostDeathsDesc="Without adrenaline: get killed this many times in a row on tier 1 (suicides don't count) and you respawn with the Booster combo (health regeneration) until you move up a tier. 0 is off."
    DeathDemotesText="Deaths Demote"
    TiersText="Tiers"
    TiersDesc="The ladder of weapons, from the first tier to the last. Add, remove and reorder them; a weapon can be on it more than once, for a longer game. A kill with the last tier's weapon wins. A Translocator tier takes a telefrag."
    TierPage="GunGame.GunGameTierPage"
    DeathDemotesDesc="Any death moves you down a tier (except to the Redeemer). Without it, only suicides do. A suicide right after a Redeemer kill always sends you back to tier 1."
    GoalScore=15
    ScoreBoardType="GunGame.GunGameScoreboard"
    MutatorClass="GunGame.GunGameMutator"
    GameReplicationInfoClass=Class'GunGame.GunGameGRI'
    GameName="Gun Game"
    Description="Climb a ladder of weapons: every kill with yours moves you up to the next, every death moves you down. A kill with the last weapon wins."
    Acronym="GG"
}
