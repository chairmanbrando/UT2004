//==============================================================================
//  UT2026 Gameplay: gameplay tweaks in one mutator. The list of changes is in
//  README.md, at the root of the UT2026 package.
//  Where things live:
//  - Weapons are replaced as whole subclasses (NewWeaponClass), each copying
//    the player's stock weapon settings (WeaponConfigUtil); each subclass's
//    header names its fire modes and projectiles.
//  - Bunny hopping, wall dodges and combo blocking: UT26Player.
//  - Damage tweaks: the game rules class UT2026Rules.
//  - Adrenaline speed and trails: AdrenalineSpeed. Weapon switch times:
//    WeaponSwitchInfo. Player model brightness: PawnBrightness; glow: TeamGlowInfo /
//    TeamGlowInteraction; both can be changed mid-match (Mutate). One model
//    for everyone: ForceModelInfo. Health packs: HealthPackPlus.
//    Hidden weapons' muzzle lights: HiddenWeaponFix. Respawn warning sparks on
//    pickup bases: PickupSpiralInfo. Teleporters keeping your up and down
//    aim: UT26Player.ClientSetRotation. Spectators' dom point colours:
//    DomHudFix. The hold scoreboard key getting stuck: ScoreKeyInfo.
//==============================================================================

class UT2026Mutator extends Mutator
    config;

var config int PawnGlow;		// minimum player model brightness, 40-254
var config bool bFullBrightPawns;	// player models ignore lighting entirely
var config bool bDMTeamSkins;       // team-coloured skins outside team games (GRI.bForceTeamSkins, stock's 'colored DM skins')
var config bool bTeamGlow;          // player models glow softly in their team's colour (TeamGlowInteraction)
var config bool bForceModel;        // everyone shows as ForcedCharacter, or a random one of ForcedSpecies (ForceModelInfo)
var config string ForcedCharacter;  // a character's name as in the character menu; ini only
var config string ForcedSpecies;    // "" for ForcedCharacter, "Any", or a SpeciesName ("Robot" etc.)
var config string ForcedSex;        // with ForcedSpecies: "Any", "Male" or "Female"
var config int BunnyHopWindowMs;	// air jump press buffer for bunny hops; 0 disables
var config int BunnyHopRampBoostPct;	// % of a slope landing's speed gain a hop applies
var config int BunnyHopFallBoostPct;	// % of a drop's fall speed a hop adds
var config bool bMultiWallDodge;	// any number of wall dodges before landing
var config bool bWallDodgeSpeed;	// wall dodges keep your speed along the wall on top of the dodge's (stock); off caps it
var config bool bBoostDodge;		// UT2003 dodges add to vertical speed instead of replacing it
var config bool bKeepTeleportAim;   // teleporters keep players' up and down aim (UT26Player.ClientSetRotation)
var config int FallDamagePct;		// fall damage as a % of stock; wall dodges never deal it
var config bool bQ3WeaponSwitch;    // Quake-style switching: 0.33s down and up for every weapon, after its whole refire (WeaponSwitchInfo)
var config bool bAdrenalineSpeed;	// no combos; adrenaline resets each life and adds speed
var config int AdrenalineSpeedPct;	// % speed bonus at 100 adrenaline
var config bool bAdrenalineTrails;	// speed combo foot trails at 100 adrenaline
var config int MaxAdrenalineAmount;	// adrenaline cap with adrenaline speed, 100-500 (stock 100)
var config bool bAdrenalineAirControl;  // adrenaline speed also adds air control, 0.025 per 100
var config float TranslocatorSpeed;	// translocator disc speed multiplier, 1.0-2.0 (read by TransFireFast)
var config bool bWeaponStayAmmo;	// weapon stay pickups give half an ammo pickup, per player per respawn time
var config int ArmorAbsorbPct;		// armor takes this % of every hit, Quake 3 style; 0 for stock tiers
var config int MaxArmor;			// armor cap with flat armor (stock 150)
var config bool bCrosshairPickupPulse; // the crosshair grows for a moment on every pickup, as stock (off: CrosshairPulseFix)
var config bool bKDRScoreboard;     // the DM scoreboard gets KDR and damage columns (UT26ScoreBoard)
var config bool bRicochetSnipers;   // sniper shots bounce off walls once (read by ClassicSniperFireHeavy)
var config bool bBigStolenCombos;   // combos on someone else's shock ball are 1.5x as big (read by ShockProjectileNoBlock)
var config bool bARGrenadesIgnoreSpeed; // Assault Rifle grenades don't add the shooter's speed along the aim, as stock's do (read by AssaultGrenadeHeavy)
var config bool bMinesIgnoreSpeed;      // Mine Layer mines don't add the thrower's velocity (read by MineThrowFireStill)
var config int FlagAdrenalinePerSec;    // adrenaline a second for carrying a flag or the ball, 0-5; 0 off
var config int UDamageMomentumPct;  // knockback of a UDamage holder's hits, % of normal, 100-300 (read by UT2026Rules)
var config bool bPickupSpirals;     // pickup bases spark for 5s before their pickup spawns, and weapon and wildcard bases only then (PickupSpiralInfo)
// Settled on 3. Not config, and out of the menu (FillPlayInfo), so the
// default always applies; to revisit, make them config again and uncomment
// their PlayInfo lines and descriptions.
var int FlakPattern;     // flak primary chunks: 0 at random (stock), 1 fixed rings, 2 the rings rotated randomly each shot, 3 one at the aim and the rest at random (read by FlakFireFast)
var int ShotgunPattern;  // shotgun pellets: 0 at random, 1 fixed rings, 2 the rings rotated randomly each shot, 3 one at the aim and the rest at random (read by AssaultShotgunFire)
// Landing on someone's head at StompBoostSpeed or faster does StompDamageMult
// times the damage (UT2026Rules), or with the shield up while looking straight
// down, gibs them. Deliberately not in PlayInfo or the README:
// a surprise for whoever finds it.
var config int StompBoostSpeed;
var config int StompDamageMult;

var bool bKillsInfo;                // players get a UT26KillsInfo, for UT26ScoreBoard and UT26StatsScreen
var UT26MatchTotals MatchTotals;      // the match's kills and damage, for UT26ScoreBoard
var class<Pickup> PendingHealthLook; // a placed health pack being replaced (ReplaceWith), for its replacement's look
var array<xPickUpBase> HealthBases;         // bases whose health pack became HealthPackPlus,
var array< class<Pickup> > HealthBaseLooks; // and what each had, for its replacement's look
var PawnBrightness Brightness;      // spawned when either brightness setting is on, at the start or by Mutate
var TeamGlowInfo TeamGlow;          // likewise for the team glow

var localized string PawnGlowDisplayText, FullBrightDisplayText, PawnGlowDescText, FullBrightDescText;
var localized string DMTeamSkinsDisplayText, DMTeamSkinsDescText;
var localized string TeamGlowDisplayText, TeamGlowDescText;
var localized string BunnyHopDisplayText, BunnyHopDescText, FallBoostDisplayText, FallBoostDescText;
var localized string RampBoostDisplayText, RampBoostDescText;
var localized string MultiWallDodgeDisplayText, MultiWallDodgeDescText;
var localized string WallDodgeSpeedDisplayText, WallDodgeSpeedDescText;
var localized string BoostDodgeDisplayText, BoostDodgeDescText, FallDamageDisplayText, FallDamageDescText;
var localized string TeleportAimDisplayText, TeleportAimDescText;
var localized string AdrenalineSpeedDisplayText, AdrenalineSpeedDescText, AdrenalinePctDisplayText, AdrenalinePctDescText;
var localized string AdrenalineTrailsDisplayText, AdrenalineTrailsDescText;
var localized string MaxAdrenalineDisplayText, MaxAdrenalineDescText;
var localized string AdrenAirControlDisplayText, AdrenAirControlDescText;
var localized string TransSpeedDisplayText, TransSpeedDescText;
var localized string Q3SwitchDisplayText, Q3SwitchDescText;
var localized string StayAmmoDisplayText, StayAmmoDescText;
var localized string ArmorDisplayText, ArmorDescText;
var localized string MaxArmorDisplayText, MaxArmorDescText;
var localized string KDRDisplayText, KDRDescText;
var localized string PickupPulseDisplayText, PickupPulseDescText;
var localized string RicochetDisplayText, RicochetDescText;
var localized string StolenComboDisplayText, StolenComboDescText;
var localized string ARGrenadeSpeedDisplayText, ARGrenadeSpeedDescText;
var localized string MineSpeedDisplayText, MineSpeedDescText;
var localized string FixedPatternDisplayText, FixedPatternDescText;
var localized string FlagAdrenalineDisplayText, FlagAdrenalineDescText;
var localized string FlakPatternDisplayText, FlakPatternDescText;
var localized string UDamageMomentumDisplayText, UDamageMomentumDescText;
var localized string PickupSpiralsDisplayText, PickupSpiralsDescText;
var localized string ForceModelDisplayText, ForceModelDescText;
var localized string ForcedSpeciesDisplayText, ForcedSpeciesDescText, ForcedSpeciesOptions;
var localized string ForcedSexDisplayText, ForcedSexDescText, ForcedSexOptions;
var localized string BrightnessMessage, UnlitMessage, TeamGlowMessage, OnText, OffText, StockText;

// Never in game types with vehicles (Onslaught, Assault, Vehicle CTF): bunny
// hopping outruns them, and objective distances are made for stock speeds.
// Checked by Mutator.PreBeginPlay, which destroys a disallowed mutator before
// it changes anything (and before its package joins the server packages);
// GameInfo.AddMutator then skips it.
function bool MutatorIsAllowed()
{
    if ( Level.Game.bAllowVehicles )
    {
        log(self$" not running: game type"@Level.Game.Class@"has vehicles");
        return false;
    }
    return Super.MutatorIsAllowed();
}

event PostBeginPlay()
{
    local UT2026Rules G;
    local AdrenalineSpeed AS;

    Super.PostBeginPlay();

    if ( bDeleteMe )
        return;

    // The stock Sniper Rifles mutator rejects every weapon base it's asked
    // about (MutUseSniper.CheckReplacement falls through to "return false").
    // Bases are static, so they survive, but the mutators after it are never
    // asked, and these bases would spawn stock pickups. Replacing those with
    // ReplaceWith zeroes their respawn time (no navigation marker), so they
    // vanish when taken instead of staying. If it's ahead of this mutator
    // (already added), swap the bases' weapons now: map actors begin play
    // after every mutator is added, so before any base spawns its pickup.
    if ( UsesClassicSniper() )
        ReplaceBaseWeapons();

    // clients set their own weapons' switch times; see CheckReplacement
    if ( bQ3WeaponSwitch )
        Spawn(class'WeaponSwitchInfo');

    Spawn(class'HiddenWeaponFix');
    Spawn(class'ScoreKeyInfo');
    if ( Level.Game.IsA('xDoubleDom') )
        Spawn(class'DomHudFix');
    if ( !bCrosshairPickupPulse )
        Spawn(class'CrosshairPulseFix');

    if ( bAdrenalineSpeed )
    {
        AS = Spawn(class'AdrenalineSpeed');
        AS.SpeedBonus = AdrenalineSpeedPct / 100.0;
        AS.bTrails = bAdrenalineTrails;
        AS.MaxAdrenaline = GetMaxAdrenaline();
        if ( bAdrenalineAirControl )
            AS.AirControlBonus = 0.025;
    }

    if ( FlagAdrenalinePerSec > 0 && Level.Game.bTeamGame )
        Spawn(class'FlagAdrenaline').Start(Clamp(FlagAdrenalinePerSec, 1, 5));

    // Bunny hopping, multiple wall dodges and ignoring combo requests live in
    // the player controller. Only replace the stock one, leaving game types and
    // mods with their own controllers alone. Players log in after this, and
    // Login loads PlayerControllerClass on first use.
    if ( BunnyHopWindowMs > 0 || bMultiWallDodge || !bWallDodgeSpeed || bAdrenalineSpeed || bKeepTeleportAim )
    {
        if ( Level.Game.PlayerControllerClassName ~= "XGame.xPlayer" )
        {
            Level.Game.PlayerControllerClassName = string(class'UT26Player');
            Level.Game.PlayerControllerClass = class'UT26Player';
        }
        else
            log(self$" bunny hopping and multiple wall dodges disabled: game uses player controller"@Level.Game.PlayerControllerClassName);
    }

    // Quake 3 style armor lives in the player character (UT26Pawn). Only
    // replace the stock one; players log in after this and get it from
    // DefaultPlayerClassName (GameInfo.Login), bots via CheckReplacement.
    if ( ArmorAbsorbPct > 0 )
    {
        if ( Level.Game.DefaultPlayerClassName ~= "XGame.xPawn" )
            Level.Game.DefaultPlayerClassName = string(class'UT26Pawn');
        else
            log(self$" flat armor disabled: game uses player class"@Level.Game.DefaultPlayerClassName);
    }

    // The KDR and damage scoreboard, in place of the stock DM one only (players
    // log in after this, getting the scoreboard class with their HUD). Kill
    // counts and damage totals are kept for every player in every game type,
    // for it and for the F3 stats screen's damage (UT26StatsScreen, which
    // players' PlayerReplicationInfos take from the game as they're made)
    if ( bKDRScoreboard && Level.Game.ScoreBoardType ~= "XInterface.ScoreBoardDeathMatch" )
    {
        Level.Game.ScoreBoardType = string(class'UT26ScoreBoard');
        MatchTotals = Spawn(class'UT26MatchTotals');
    }
    bKillsInfo = true;
    if ( UnrealMPGameInfo(Level.Game) != None && UnrealMPGameInfo(Level.Game).LocalStatsScreenClass == class'DMStatsScreen' )
        UnrealMPGameInfo(Level.Game).LocalStatsScreenClass = class'UT26StatsScreen';

    G = Spawn(class'UT2026Rules');
    G.FallDamageScale = FallDamagePct / 100.0;
    G.bWeaponStayAmmo = bWeaponStayAmmo;
    G.bTrackDamage = bKillsInfo;
    G.MatchTotals = MatchTotals;
    G.UDamageMomentumScale = Clamp(UDamageMomentumPct, 100, 300) / 100.0;
    G.StompBoostSpeed = StompBoostSpeed;
    G.StompDamageMult = Max(1, StompDamageMult);

    // Insert at the head of the chain rather than using AddGameModifier (which
    // appends). Some third-party rules (e.g. QFeedback) declare Momentum without
    // 'out', so any rule after them only ever modifies a copy.
    G.NextGameRules = Level.Game.GameRulesModifiers;
    Level.Game.GameRulesModifiers = G;

    if ( PawnGlow > 0 || bFullBrightPawns )
        UpdateBrightness();
    if ( bTeamGlow )
        UpdateTeamGlow();

    if ( bForceModel )
        Spawn(class'ForceModelInfo').SetCharacters(ForcedCharacter, ForcedSpecies, ForcedSex);

    if ( bPickupSpirals )
        AddPickupSpirals();

    if ( bDMTeamSkins && !Level.Game.bTeamGame )
        Spawn(class'DMTeamSkinInfo');
}

// A respawn warning on every visible weapon, wildcard, health, shield, UDamage
// and keg base. Map actors haven't begun play yet, so weapon and wildcard
// bases haven't set their pickup class: they're told by class.
function AddPickupSpirals()
{
    local xPickUpBase B;

    foreach AllActors(class'xPickUpBase', B)
        if ( !B.bHidden && (xWeaponBase(B) != None || WildcardBase(B) != None || IsChargerPickup(B.PowerUp)) )
            Spawn(class'PickupSpiralInfo',,, B.Location).SetPickupBase(B);
}

static function bool IsChargerPickup(class<Pickup> C)
{
    return ( C != None && (ClassIsChildOf(C, class'ShieldPickup') || ClassIsChildOf(C, class'UDamagePack')
        || ClassIsChildOf(C, class'TournamentHealth')) );
}

// the brightness settings out to every client, spawning what does it if need be
function UpdateBrightness()
{
    if ( Brightness == None )
        Brightness = Spawn(class'PawnBrightness');
    if ( PawnGlow > 0 )
        Brightness.PawnGlow = Clamp(PawnGlow, 40, 254);
    else
        Brightness.PawnGlow = 0;
    Brightness.bFullBright = bFullBrightPawns;
}

function UpdateTeamGlow()
{
    if ( TeamGlow == None )
    {
        if ( !bTeamGlow )
            return;
        TeamGlow = Spawn(class'TeamGlowInfo');
    }
    TeamGlow.bGlowOn = bTeamGlow;
}

// "mutate <string>" from a player's console. The visuals can be changed
// mid-match, each saved as its setting, so it sticks for later matches:
//   mutate brightness [<0, 40-254> | up | down]   minimum brightness (PawnGlow);
//       up and down go 10 at a time, and down from 40 turns it off (0, stock)
//   mutate unlit [on | off]    models ignore lighting; toggles without either
//   mutate glow [on | off]     team glow; likewise
// Without an argument, brightness just shows its value.
function Mutate(string MutateString, PlayerController Sender)
{
    local string Cmd, Arg;

    if ( !Divide(MutateString, " ", Cmd, Arg) )
    {
        Cmd = MutateString;
        Arg = "";
    }

    if ( Cmd ~= "Brightness" && CanChangeVisuals(Sender) )
        ChangeBrightness(Arg);
    else if ( Cmd ~= "Unlit" && CanChangeVisuals(Sender) )
    {
        bFullBrightPawns = OnOff(Arg, bFullBrightPawns);
        SaveConfig();
        UpdateBrightness();
        Level.Game.Broadcast(self, UnlitMessage@OnOffText(bFullBrightPawns));
    }
    else if ( Cmd ~= "Glow" && CanChangeVisuals(Sender) )
    {
        bTeamGlow = OnOff(Arg, bTeamGlow);
        SaveConfig();
        UpdateTeamGlow();
        Level.Game.Broadcast(self, TeamGlowMessage@OnOffText(bTeamGlow));
    }

    Super.Mutate(MutateString, Sender);
}

// offline, the listen server's host (who has a local viewport), or an admin
function bool CanChangeVisuals(PlayerController Sender)
{
    if ( Sender == None )
        return false;
    return ( Level.NetMode == NM_Standalone || Viewport(Sender.Player) != None
        || (Sender.PlayerReplicationInfo != None && Sender.PlayerReplicationInfo.bAdmin) );
}

function ChangeBrightness(string Arg)
{
    local int NewGlow;
    local bool bDown;

    NewGlow = PawnGlow;
    if ( Arg ~= "up" || Arg == "+" )
        NewGlow += 10;
    else if ( Arg ~= "down" || Arg == "-" )
    {
        NewGlow -= 10;
        bDown = true;
    }
    else if ( Arg ~= "off" )
        NewGlow = 0;
    else if ( Arg != "" )
        NewGlow = int(Arg);

    // below stock's 40 does nothing: off going down, else up to 40
    if ( NewGlow < 40 )
    {
        if ( bDown || NewGlow <= 0 )
            NewGlow = 0;
        else
            NewGlow = 40;
    }
    NewGlow = Min(NewGlow, 254);

    if ( Arg != "" )
    {
        PawnGlow = NewGlow;
        SaveConfig();
        UpdateBrightness();
    }
    if ( NewGlow > 0 )
        Level.Game.Broadcast(self, BrightnessMessage@NewGlow);
    else
        Level.Game.Broadcast(self, BrightnessMessage@StockText);
}

// "on" or "off", or neither to toggle
function bool OnOff(string Arg, bool bCurrent)
{
    if ( Arg ~= "on" || Arg == "1" || Arg ~= "true" )
        return true;
    if ( Arg ~= "off" || Arg == "0" || Arg ~= "false" )
        return false;
    return !bCurrent;
}

function string OnOffText(bool bOn)
{
    if ( bOn )
        return OnText;
    return OffText;
}

// Called after a player's spawn inventory is given. Spawn with one Assault
// Rifle grenade instead of four; grenade pickups still refill them. In
// adrenaline speed mode, every life starts with 0 adrenaline.
function ModifyPlayer(Pawn Other)
{
    local Inventory Inv;
    local AssaultRifle AR;

    if ( bAdrenalineSpeed && Other.Controller != None )
        Other.Controller.Adrenaline = 0;

    for ( Inv = Other.Inventory; Inv != None; Inv = Inv.Inventory )
    {
        AR = AssaultRifle(Inv);
        if ( AR != None && AR.AmmoAmount(1) > 1 )
            AR.ConsumeAmmo(1, AR.AmmoAmount(1) - 1, true);
    }

    Super.ModifyPlayer(Other);
}

// the adrenaline cap in adrenaline speed mode (stock 100)
function int GetMaxAdrenaline()
{
    return Clamp(MaxAdrenalineAmount, 100, 500);
}

// The UT2026 subclass replacing a stock weapon class, or None. Weapons are
// replaced as whole classes (not by swapping fire modes on the spawned weapon)
// so that clients, which create fire modes from the class, match the server.
function class<Weapon> NewWeaponClass(class<Weapon> Old)
{
    if ( Old == class'AssaultRifle' )
        return class'UT26AssaultShotgun';
    if ( Old == class'FlakCannon' )
        return class'UT26FlakCannon';
    if ( Old == class'RocketLauncher' )
        return class'UT26RocketLauncher';
    if ( Old == class'ShieldGun' )
        return class'UT26ShieldGun';
    if ( Old == class'ShockRifle' )
        return class'UT26ShockRifle';
    if ( Old == class'BioRifle' )
        return class'UT26BioRifle';
    if ( Old == class'Minigun' )
        return class'UT26Minigun';
    if ( Old == class'SniperRifle' )
    {
        // the stock Sniper Rifles mutator only swaps stock Lightning Guns, so
        // whichever of us sees them first, they end up classic sniper rifles
        if ( UsesClassicSniper() )
            return class'UT26ClassicSniperRifle';
        return class'UT26SniperRifle';
    }
    if ( Old == class'ClassicSniperRifle' )
        return class'UT26ClassicSniperRifle';
    if ( Old == class'TransLauncher' )
        return class'UT26Translauncher';
    if ( Old == class'LinkGun' )
        return class'UT26LinkGun';
    if ( Old == class'ONSMineLayer' )
        return class'UT26MineLayer';
    if ( Old == class'ONSGrenadeLauncher' )
        return class'UT26GrenadeLauncher';
    return None;
}

// Every weapon base's weapon, as CheckReplacement would swap it
function ReplaceBaseWeapons()
{
    local xWeaponBase B;
    local class<Weapon> W;

    foreach AllActors(class'xWeaponBase', B)
    {
        W = NewWeaponClass(B.WeaponType);
        if ( W != None )
            B.WeaponType = W;
    }
}

// Whether the stock Sniper Rifles mutator (UTClassic.MutUseSniper) is running.
// Mutators are all added (GameInfo.InitGame) before map actors begin play.
function bool UsesClassicSniper()
{
    local Mutator M;

    for ( M = Level.Game.BaseMutator; M != None; M = M.NextMutator )
        if ( MutUseSniper(M) != None )
            return true;
    return false;
}

// Spawn inventory (e.g. the starting Assault Rifle) is created by class name
function string GetInventoryClassOverride(string InventoryClassName)
{
    local class<Weapon> W;

    W = NewWeaponClass(class<Weapon>(DynamicLoadObject(InventoryClassName, class'Class', true)));
    if ( W != None )
        InventoryClassName = string(W);

    return Super.GetInventoryClassOverride(InventoryClassName);
}

// Called from each actor's PreBeginPlay: before weapon bases and health
// chargers spawn their pickups (PostBeginPlay). Dropped weapons need nothing
// here, since UT2026 weapons drop their own pickup classes.
function bool CheckReplacement(Actor Other, out byte bSuperRelevant)
{
    local class<Weapon> W;
    local UT26KillsInfo K;
    local int i;

    // Team-coloured skins outside team games, as with stock's "colored DM
    // skins" (DeathMatch.bColoredDMSkins); DMTeamSkinInfo then splits the
    // colours between players.
    // DeathMatch sets the flag in its PostBeginPlay, after this mutator's, so
    // it's set when the first controller spawns, before anyone's skins load.
    if ( bDMTeamSkins && Controller(Other) != None && !Level.Game.bTeamGame && Level.Game.GameReplicationInfo != None )
        Level.Game.GameReplicationInfo.bForceTeamSkins = true;

    if ( bKillsInfo && PlayerReplicationInfo(Other) != None )
    {
        K = Spawn(class'UT26KillsInfo', Other);
        K.NextReplicationInfo = PlayerReplicationInfo(Other).CustomReplicationInfo;
        PlayerReplicationInfo(Other).CustomReplicationInfo = K;
        return true;
    }

    // Bots' roster entries name the stock character class outright
    // (xRosterEntry), so their pawns spawn as xPawn. Refusing it makes
    // GameInfo.RestartPlayer spawn GetDefaultPlayerClass instead (for bots,
    // DefaultPlayerClassName: UT26Pawn), which the bot then keeps using.
    if ( Other.Class == class'xPawn' && Level.Game.DefaultPlayerClassName == string(class'UT26Pawn') )
        return false;
    if ( UT26Pawn(Other) != None )
        UT26Pawn(Other).SetArmor(ArmorAbsorbPct / 100.0, MaxArmor);

    // every weapon, stock or UT2026, as it spawns on the server
    if ( bQ3WeaponSwitch && Weapon(Other) != None )
        class'WeaponSwitchInfo'.static.SetWeapon(Weapon(Other));

    // also from the stock "UT2003 Style" mutator; the flag replicates, and
    // xPawn.PerformDodge then adds DodgeSpeedZ to the current vertical speed
    // instead of replacing it. (The stock mutator sets it in a Startup state it
    // leaves on seeing the GRI, which spawns before any pawn, so there it never
    // takes effect.)
    if ( bBoostDodge && xPawn(Other) != None )
        xPawn(Other).bCanBoostDodge = true;

    if ( bAdrenalineSpeed )
    {
        // no combos for anyone: xPawn.DoCombo spawns the Combo actor (for
        // players and bots alike), and refusing it here means none starts
        if ( Combo(Other) != None )
            return false;

        // Everyone's adrenaline goes up to MaxAdrenalineAmount.
        // Bots only try combos at AdrenalineMax (Bot.TryCombo checks
        // NeedsAdrenaline). Adrenaline is clamped to a whole number, so it still
        // tops out at the max but never reaches the extra 0.5. Not for players: UnrealPlayer
        // announces "Adrenaline!" on crossing AdrenalineMax, which every gain at
        // 100 would then do (UT26Player skips that announcement instead).
        if ( Bot(Other) != None )
            Bot(Other).AdrenalineMax = GetMaxAdrenaline() + 0.5;
        else if ( PlayerController(Other) != None )
            PlayerController(Other).AdrenalineMax = GetMaxAdrenaline();
        if ( UT26Player(Other) != None )
            UT26Player(Other).MaxAdrenaline = GetMaxAdrenaline();
    }

    if ( UT26Player(Other) != None )
    {
        UT26Player(Other).bNoCombos = bAdrenalineSpeed;
        UT26Player(Other).BunnyHopWindow = BunnyHopWindowMs / 1000.0;
        UT26Player(Other).BunnyHopRampBoost = BunnyHopRampBoostPct / 100.0;
        UT26Player(Other).BunnyHopFallBoost = BunnyHopFallBoostPct / 100.0;
        UT26Player(Other).bMultiWallDodge = bMultiWallDodge;
        UT26Player(Other).bWallDodgeSpeed = bWallDodgeSpeed;
        UT26Player(Other).bKeepTeleportPitch = bKeepTeleportAim;
    }
    else if ( xWeaponBase(Other) != None )
    {
        W = NewWeaponClass(xWeaponBase(Other).WeaponType);
        if ( W != None )
            xWeaponBase(Other).WeaponType = W;
    }
    else if ( WeaponLocker(Other) != None )
    {
        // only the server hands out locker weapons; clients just draw the
        // (identical) stock pickup meshes
        for ( i = 0; i < WeaponLocker(Other).Weapons.Length; i++ )
        {
            W = NewWeaponClass(WeaponLocker(Other).Weapons[i].WeaponClass);
            if ( W != None )
                WeaponLocker(Other).Weapons[i].WeaponClass = W;
        }
    }
    else if ( WeaponPickup(Other) != None )
    {
        // weapon pickups placed directly in a map
        W = NewWeaponClass(class<Weapon>(WeaponPickup(Other).InventoryType));
        if ( W != None )
        {
            ReplaceWith(Other, string(W.default.PickupClass));
            return false;
        }
    }
    else if ( Other.Class == class'AssaultAmmoPickup' )
    {
        ReplaceWith(Other, string(class'AssaultShotgunAmmoPickup'));
        return false;
    }
    else if ( HealthPackPlus(Other) != None )
        KeepHealthLook(HealthPackPlus(Other));
    else if ( xPickupBase(Other) != None && IsHealthPack(xPickupBase(Other).PowerUp) )
    {
        HealthBases[HealthBases.Length] = xPickupBase(Other);
        HealthBaseLooks[HealthBaseLooks.Length] = xPickupBase(Other).PowerUp;
        xPickupBase(Other).PowerUp = class'HealthPackPlus';
    }
    else if ( Pickup(Other) != None && IsHealthPack(Pickup(Other).Class) )
    {
        // health packs placed directly in a map, not on a base
        PendingHealthLook = Pickup(Other).Class;
        ReplaceWith(Other, string(class'HealthPackPlus'));
        PendingHealthLook = None;
        return false;
    }

    return true;
}

// The pickups HealthPackPlus replaces: the stock +25 health pack, and maps'
// own reskins of stock ones, in their own packages: My2k6TournamentHealth, a
// TournamentHealth (+20) that some Q3 conversions (DM-Q3-HellsGate and others)
// have, on their own base (My2k6HealthCharger), and UC2HealthPack, a
// HealthPack in the UCBP maps (DM-UCBP-Legacy, DM-UCBP-Prism). Those are
// checked by name, as they're in each map rather than a package this could
// depend on.
static function bool IsHealthPack(class<Pickup> C)
{
    return ( C == class'HealthPack'
        || (C != None && (C.Name == 'My2k6TournamentHealth' || C.Name == 'UC2HealthPack')) );
}

// A map's own health pack (My2k6TournamentHealth, UC2HealthPack) keeps its look
// as a HealthPackPlus: P is given the mesh and sound of the pack it replaces.
// A placed one's is noted while ReplaceWith spawns P, which comes here at once.
// A base's pickup spawns on the base's PostBeginPlay, after its PowerUp was
// swapped here (and the original noted, HealthBaseLooks: a map can set it per
// base), so the base is found by where P spawned (SpawnHeight above it).
function KeepHealthLook(HealthPackPlus P)
{
    local xPickUpBase B;
    local int i;

    if ( PendingHealthLook != None )
    {
        if ( PendingHealthLook != class'HealthPack' )
            P.CopyLook(PendingHealthLook);
        return;
    }
    foreach AllActors(class'xPickUpBase', B)
    {
        if ( B.PowerUp == class'HealthPackPlus' && B.myPickUp == None
            && VSize(B.Location + B.SpawnHeight * vect(0,0,1) - P.Location) < 1 )
        {
            for ( i = 0; i < HealthBases.Length; i++ )
                if ( HealthBases[i] == B )
                {
                    if ( HealthBaseLooks[i] != class'HealthPack' )
                        P.CopyLook(HealthBaseLooks[i]);
                    break;
                }
            return;
        }
    }
}

// In the order the README lists them, each name led by its section (the menu
// has no headers). PlayInfo sorts by group, then weight, then control type,
// then name, so the weights (counting up) set the order.
static function FillPlayInfo(PlayInfo PlayInfo)
{
    Super.FillPlayInfo(PlayInfo);

    // Weapons
    PlayInfo.AddSetting(default.RulesGroup, "bARGrenadesIgnoreSpeed", default.ARGrenadeSpeedDisplayText, 0, 1, "Check");
    PlayInfo.AddSetting(default.RulesGroup, "bBigStolenCombos", default.StolenComboDisplayText, 0, 2, "Check");
    PlayInfo.AddSetting(default.RulesGroup, "bRicochetSnipers", default.RicochetDisplayText, 0, 3, "Check");
    // PlayInfo.AddSetting(default.RulesGroup, "ShotgunPattern", default.FixedPatternDisplayText, 0, 1, "Select", "0;Random;1;Fixed;2;Rotated;3;Center + Random");
    // PlayInfo.AddSetting(default.RulesGroup, "FlakPattern", default.FlakPatternDisplayText, 0, 1, "Select", "0;Random;1;Fixed;2;Rotated;3;Center + Random");
    // a decimal range makes the menu use a float spin box (0.1 steps); it has
    // no slider control
    PlayInfo.AddSetting(default.RulesGroup, "TranslocatorSpeed", default.TransSpeedDisplayText, 0, 8, "Text", "3;1.0:2.0");
    PlayInfo.AddSetting(default.RulesGroup, "bMinesIgnoreSpeed", default.MineSpeedDisplayText, 0, 9, "Check");
    PlayInfo.AddSetting(default.RulesGroup, "bQ3WeaponSwitch", default.Q3SwitchDisplayText, 0, 11, "Check");

    // Movement
    PlayInfo.AddSetting(default.RulesGroup, "BunnyHopWindowMs", default.BunnyHopDisplayText, 0, 12, "Text", "3;0:500");
    PlayInfo.AddSetting(default.RulesGroup, "BunnyHopRampBoostPct", default.RampBoostDisplayText, 0, 13, "Text", "3;0:100");
    PlayInfo.AddSetting(default.RulesGroup, "BunnyHopFallBoostPct", default.FallBoostDisplayText, 0, 14, "Text", "3;0:100");
    PlayInfo.AddSetting(default.RulesGroup, "bMultiWallDodge", default.MultiWallDodgeDisplayText, 0, 15, "Check");
    PlayInfo.AddSetting(default.RulesGroup, "bWallDodgeSpeed", default.WallDodgeSpeedDisplayText, 0, 15, "Check");
    PlayInfo.AddSetting(default.RulesGroup, "bBoostDodge", default.BoostDodgeDisplayText, 0, 16, "Check");
    PlayInfo.AddSetting(default.RulesGroup, "FallDamagePct", default.FallDamageDisplayText, 0, 17, "Text", "3;0:300");
    PlayInfo.AddSetting(default.RulesGroup, "bKeepTeleportAim", default.TeleportAimDisplayText, 0, 17, "Check");

    // Adrenaline
    PlayInfo.AddSetting(default.RulesGroup, "bAdrenalineSpeed", default.AdrenalineSpeedDisplayText, 0, 18, "Check");
    PlayInfo.AddSetting(default.RulesGroup, "MaxAdrenalineAmount", default.MaxAdrenalineDisplayText, 0, 19, "Text", "3;100:500");
    PlayInfo.AddSetting(default.RulesGroup, "AdrenalineSpeedPct", default.AdrenalinePctDisplayText, 0, 20, "Text", "3;0:100");
    PlayInfo.AddSetting(default.RulesGroup, "bAdrenalineAirControl", default.AdrenAirControlDisplayText, 0, 21, "Check");
    PlayInfo.AddSetting(default.RulesGroup, "FlagAdrenalinePerSec", default.FlagAdrenalineDisplayText, 0, 22, "Text", "1;0:5");
    PlayInfo.AddSetting(default.RulesGroup, "bAdrenalineTrails", default.AdrenalineTrailsDisplayText, 0, 23, "Check");

    // Pickups
    PlayInfo.AddSetting(default.RulesGroup, "ArmorAbsorbPct", default.ArmorDisplayText, 0, 24, "Text", "3;0:100");
    PlayInfo.AddSetting(default.RulesGroup, "MaxArmor", default.MaxArmorDisplayText, 0, 25, "Text", "3;50:500");
    PlayInfo.AddSetting(default.RulesGroup, "UDamageMomentumPct", default.UDamageMomentumDisplayText, 0, 26, "Text", "3;100:300");
    PlayInfo.AddSetting(default.RulesGroup, "bWeaponStayAmmo", default.StayAmmoDisplayText, 0, 27, "Check");
    PlayInfo.AddSetting(default.RulesGroup, "bPickupSpirals", default.PickupSpiralsDisplayText, 0, 27, "Check");

    // HUD and visuals
    PlayInfo.AddSetting(default.RulesGroup, "bKDRScoreboard", default.KDRDisplayText, 0, 28, "Check");
    PlayInfo.AddSetting(default.RulesGroup, "bCrosshairPickupPulse", default.PickupPulseDisplayText, 0, 29, "Check");
    PlayInfo.AddSetting(default.RulesGroup, "PawnGlow", default.PawnGlowDisplayText, 0, 30, "Text", "3;40:254");
    PlayInfo.AddSetting(default.RulesGroup, "bFullBrightPawns", default.FullBrightDisplayText, 0, 31, "Check");
    PlayInfo.AddSetting(default.RulesGroup, "bDMTeamSkins", default.DMTeamSkinsDisplayText, 0, 32, "Check");
    PlayInfo.AddSetting(default.RulesGroup, "bTeamGlow", default.TeamGlowDisplayText, 0, 32, "Check");
    PlayInfo.AddSetting(default.RulesGroup, "bForceModel", default.ForceModelDisplayText, 0, 33, "Check");
    PlayInfo.AddSetting(default.RulesGroup, "ForcedSpecies", default.ForcedSpeciesDisplayText, 0, 34, "Select", default.ForcedSpeciesOptions);
    PlayInfo.AddSetting(default.RulesGroup, "ForcedSex", default.ForcedSexDisplayText, 0, 35, "Select", default.ForcedSexOptions);
}

static event string GetDescriptionText(string PropName)
{
    switch (PropName)
    {
        case "bARGrenadesIgnoreSpeed":  return default.ARGrenadeSpeedDescText;
        case "bBigStolenCombos":        return default.StolenComboDescText;
        case "bRicochetSnipers":        return default.RicochetDescText;
        // case "ShotgunPattern":       return default.FixedPatternDescText;
        // case "FlakPattern":          return default.FlakPatternDescText;
        case "TranslocatorSpeed":       return default.TransSpeedDescText;
        case "bMinesIgnoreSpeed":       return default.MineSpeedDescText;
        case "bQ3WeaponSwitch":         return default.Q3SwitchDescText;
        case "BunnyHopWindowMs":        return default.BunnyHopDescText;
        case "BunnyHopRampBoostPct":    return default.RampBoostDescText;
        case "BunnyHopFallBoostPct":    return default.FallBoostDescText;
        case "bMultiWallDodge":         return default.MultiWallDodgeDescText;
        case "bWallDodgeSpeed":         return default.WallDodgeSpeedDescText;
        case "bBoostDodge":             return default.BoostDodgeDescText;
        case "FallDamagePct":           return default.FallDamageDescText;
        case "bKeepTeleportAim":        return default.TeleportAimDescText;
        case "bAdrenalineSpeed":        return default.AdrenalineSpeedDescText;
        case "MaxAdrenalineAmount":     return default.MaxAdrenalineDescText;
        case "AdrenalineSpeedPct":      return default.AdrenalinePctDescText;
        case "bAdrenalineAirControl":   return default.AdrenAirControlDescText;
        case "FlagAdrenalinePerSec":    return default.FlagAdrenalineDescText;
        case "bAdrenalineTrails":       return default.AdrenalineTrailsDescText;
        case "ArmorAbsorbPct":          return default.ArmorDescText;
        case "MaxArmor":                return default.MaxArmorDescText;
        case "UDamageMomentumPct":      return default.UDamageMomentumDescText;
        case "bWeaponStayAmmo":         return default.StayAmmoDescText;
        case "bPickupSpirals":          return default.PickupSpiralsDescText;
        case "bKDRScoreboard":          return default.KDRDescText;
        case "bCrosshairPickupPulse":   return default.PickupPulseDescText;
        case "PawnGlow":                return default.PawnGlowDescText;
        case "bFullBrightPawns":        return default.FullBrightDescText;
        case "bDMTeamSkins":            return default.DMTeamSkinsDescText;
        case "bTeamGlow":               return default.TeamGlowDescText;
        case "bForceModel":             return default.ForceModelDescText;
        case "ForcedSpecies":           return default.ForcedSpeciesDescText;
        case "ForcedSex":               return default.ForcedSexDescText;
    }

    return Super.GetDescriptionText(PropName);
}

defaultproperties
{
    PawnGlow=99
    bFullBrightPawns=True
    BunnyHopWindowMs=150
    BunnyHopRampBoostPct=16
    BunnyHopFallBoostPct=32
    bMultiWallDodge=True
    bWallDodgeSpeed=False
    bBoostDodge=True
    FallDamagePct=120
    bAdrenalineSpeed=True
    AdrenalineSpeedPct=10
    bAdrenalineTrails=True
    MaxAdrenalineAmount=200
    bAdrenalineAirControl=True
    TranslocatorSpeed=1.250000
    bQ3WeaponSwitch=True
    PickupPulseDisplayText="HUD: Crosshair Pulse on Pickups"
    PickupPulseDescText="The crosshair grows to twice its size and back for a moment whenever you pick something up, as stock. Off, it stays put, so a pickup mid-fight doesn't throw off your aim."
    PawnGlowDisplayText="Visuals: Player Model Minimum Brightness"
    FullBrightDisplayText="Visuals: Player Models Unaffected by Light"
    PawnGlowDescText="Minimum brightness of player models in dark areas, 40-254 (stock is 40). Change it mid-match with 'mutate brightness <number>', 'up' or 'down'."
    FullBrightDescText="Player models ignore level lighting and always show at full brightness, without shading. Toggle it mid-match with 'mutate unlit'."
    bDMTeamSkins=True
    DMTeamSkinsDisplayText="Visuals: Team Skins Outside Team Games"
    DMTeamSkinsDescText="In deathmatch and other non-team games, everyone wears their model's team-coloured skin, red and blue split evenly between players, in the bright versions where the model has them (the UT2003 characters)."
    bTeamGlow=True
    TeamGlowDisplayText="Visuals: Player Model Team Glow"
    TeamGlowDescText="Player models glow softly in their skin's team colour (white without a team skin), a faint version of the UDamage glow, so they're easier to spot without bright skins. Toggle it mid-match with 'mutate glow'."
    bForceModel=True
    ForcedCharacter="Reinha"
    ForcedSpecies="Juggernaut"
    ForceModelDisplayText="Visuals: Force Player Models"
    ForceModelDescText="Everyone, players and bots, shows as a character set here in their team's colours, whoever they picked: one character for all, or with Forced Model Species, a random one of a species for each player. The one character is ForcedCharacter in the [UT2026.UT2026Mutator] section of UT2004.ini, Reinha by default."
    ForcedSex="Any"
    ForcedSpeciesDisplayText="Visuals: Forced Model Species"
    ForcedSpeciesDescText="With forced player models, each player shows as a random character of this species, the same one for everyone and all match, instead of everyone as ForcedCharacter."
    ForcedSpeciesOptions=";One Character;Any;Any Species;Mercenary;Mercenary;Juggernaut;Juggernaut;Egyptian;Egyptian;Robot;Robot;Night;Nightmare;Alien;Gen Mo'Kai;Skaarj;Skaarj"
    ForcedSexDisplayText="Visuals: Forced Model Sex"
    ForcedSexDescText="With a forced model species, only its male or female characters. A species with none of that sex falls back to ForcedCharacter."
    ForcedSexOptions="Any;Any;Male;Male;Female;Female"
    BrightnessMessage="Player model brightness:"
    UnlitMessage="Player models unlit:"
    TeamGlowMessage="Player model team glow:"
    OnText="on"
    OffText="off"
    StockText="stock"
    BunnyHopDisplayText="Movement: Bunny Hop Timing Window (ms)"
    BunnyHopDescText="Press jump within this many milliseconds before landing to jump again on touchdown, keeping your speed (including out of a dodge). 0 disables bunny hopping."
    RampBoostDisplayText="Movement: Bunny Hop Ramp Boost (%)"
    RampBoostDescText="Bunny hopping off a slope you landed on while moving down it turns part of your fall into speed along the slope, as ramps work in Quake. This is how much of that gain you get: Hopping up a slope keeps your speed and launches you higher instead. 100 is full ramp physics, 0 disables both."
    FallBoostDisplayText="Movement: Bunny Hop Fall Boost (%)"
    FallBoostDescText="Bunny hopping after landing faster than you can move on your own (900, more with adrenaline) adds this percentage of your fall speed beyond what your own jumps land with (about 490). Steep falls add less, straight down adds nothing. Hops on level ground just keep your speed. 0 disables it."
    MultiWallDodgeDisplayText="Movement: Multiple Wall Dodges"
    MultiWallDodgeDescText="Wall dodge any number of times before landing, instead of one dodge per jump."
    WallDodgeSpeedDisplayText="Movement: Wall Dodges Add Speed"
    WallDodgeSpeedDescText="A wall dodge keeps all your speed along the wall and adds the dodge's own speed away from it, so it leaves you faster than you came in, and bunny hopping keeps that speed (stock). Off, a wall dodge only changes your direction: you leave as fast as you came in, or at dodge speed if you were slower."
    BoostDodgeDisplayText="Movement: UT2003 Boost Dodging"
    BoostDodgeDescText="Dodges add to your current vertical speed instead of resetting it, so dodging while rising (off a ramp or lift) launches you higher, as in UT2003."
    FallDamageDisplayText="Movement: Fall Damage (%)"
    FallDamageDescText="Fall damage as a percentage of stock (stock is 1 per 12 units/s of landing speed over 1200). Applies only on landing; wall dodges no longer deal fall damage."
    bKeepTeleportAim=True
    TeleportAimDisplayText="Movement: Teleporters Keep Your Aim"
    TeleportAimDescText="Teleporters keep your up and down aim, so you come out aimed as you went in, turned to face out of the destination as usual. Stock ones level your view."
    Q3SwitchDisplayText="Weapons: Quake-Style Switching"
    Q3SwitchDescText="Every weapon lowers and raises in 0.33 seconds, and one you just fired stays up until it could fire again, as in Quake III Arena. Off is stock: switch times vary by weapon, and most can be lowered halfway through their refire."
    AdrenalineSpeedDisplayText="Adrenaline: Speed (No Combos)"
    AdrenalineSpeedDescText="Disables adrenaline combos. Instead, every life starts with 0 adrenaline, and each point you collect makes you a little faster."
    AdrenalinePctDisplayText="Adrenaline: Speed Bonus At 100 (%)"
    AdrenalinePctDescText="How much faster you move at 100 adrenaline, scaling evenly from 0. The default of 10 is 0.1% per point."
    AdrenalineTrailsDisplayText="Adrenaline: Speed Trails"
    AdrenalineTrailsDescText="Players at 100 adrenaline get the speed combo's foot trails, and anyone moving faster than 1000 gets blue ones. Needs Adrenaline Speed."
    AdrenAirControlDisplayText="Adrenaline: Air Control"
    AdrenAirControlDescText="Adrenaline also adds a hint of air control: 0.025 per 100 adrenaline, on top of the stock 0.35. Needs Adrenaline Speed."
    MaxAdrenalineDisplayText="Adrenaline: Max"
    MaxAdrenalineDescText="The most adrenaline you can have, 100-500 (stock 100), so long killing sprees keep adding speed. The speed bonus keeps scaling past 100 at the same rate. Needs Adrenaline Speed."
    TransSpeedDisplayText="Weapons: Translocator Disc Speed"
    TransSpeedDescText="How fast the translocator disc is launched, as a multiple of the stock speed."
    bWeaponStayAmmo=True
    ArmorAbsorbPct=67
    MaxArmor=200
    ArmorDisplayText="Pickups: Flat Armor Absorption (%)"
    ArmorDescText="Armor takes this percentage of every hit, as much as it has left, the rest going to health, as in Quake 3. Every point of armor protects the same, whichever pickup it came from, and small shields stack freely. 0 keeps stock armor, which takes all of a hit above 100 armor, 75% for the big shield's part and 50% for the small shield's, and only tops small shields up to 50."
    MaxArmorDisplayText="Pickups: Max Armor"
    MaxArmorDescText="The most armor you can have, with flat armor on (stock 150)."
    bKDRScoreboard=True
    KDRDisplayText="HUD: KDR And Damage On Scoreboard"
    RicochetDisplayText="Weapons: Ricochet Sniper Shots"
    bBigStolenCombos=True
    ShotgunPattern=3
    FlakPattern=3
    FlakPatternDisplayText="Weapons: Flak Pattern"
    FlakPatternDescText="How the Flak Cannon's primary chunks spread. Random: scattered anywhere in the spread, as stock. Fixed: the same pattern every shot, one at your aim and two rings around it, so a shot that should hit does. Rotated: that pattern, turned to a random angle each shot. Center + Random: one always at your aim, the rest scattered as stock."
    FlagAdrenalinePerSec=2
    bRicochetSnipers=True
    UDamageMomentumPct=150
    StompBoostSpeed=1200
    StompDamageMult=10
    UDamageMomentumDisplayText="Pickups: UDamage Knockback (%)"
    bPickupSpirals=True
    PickupSpiralsDisplayText="Pickups: Respawn Warning Sparks"
    PickupSpiralsDescText="Every pickup base shows the weapon bases' spiral of sparks for the last 5 seconds before its pickup spawns, instead of weapon and wildcard bases showing it all the time. With weapon stay on, weapon bases show none."
    UDamageMomentumDescText="Knockback of hits by a player with UDamage, as a % of normal, 100-300. Stock UDamage only doubles damage."
    FlagAdrenalineDisplayText="Adrenaline: Per Second Carrying a Flag"
    FlagAdrenalineDescText="Adrenaline a flag carrier (or Bombing Run ball carrier) gains each second they hold it, 0-5; 0 turns it off."
    FixedPatternDisplayText="Weapons: Shotgun Pattern"
    FixedPatternDescText="How shotgun pellets spread. Random: scattered anywhere in the cone. Fixed: the same pattern every shot, one in the center and two rings around it, so damage at a given range is predictable. Rotated: that pattern, turned to a random angle each shot, so its gaps aren't always in the same place. Center + Random: one always at your aim, the rest scattered anywhere in the cone."
    bARGrenadesIgnoreSpeed=True
    ARGrenadeSpeedDisplayText="Weapons: Assault Rifle Grenades Ignore Your Speed"
    ARGrenadeSpeedDescText="Assault Rifle grenades leave at their own speed along your aim (20% faster than stock), whatever you're doing. Stock grenades add your speed along your aim, so running forward throws them farther and backing off shorter."
    bMinesIgnoreSpeed=True
    MineSpeedDisplayText="Weapons: Mines Ignore Your Speed"
    MineSpeedDescText="Mine Layer mines leave at their own speed along your aim. Stock mines add all of your movement, so running, jumping or falling throws them off where you aimed."
    StolenComboDisplayText="Weapons: Big Stolen Shock Combos"
    StolenComboDescText="A shock combo set off on someone else's shock ball, an enemy's or a teammate's, is 1.5x as big: damage (300), radius, knockback and explosion."
    RicochetDescText="Sniper Rifle (the classic one) shots that hit a wall, floor or ceiling bounce off it once, mirrored off the surface, out to full range. A bounced shot that hits someone does half damage (headshots included), and that includes the shooter if it comes back at them."
    KDRDescText="The deathmatch scoreboard shows each player's kills per death (KDR) and the total damage they've dealt to others' health and armor, not counting overkill. Other game types' scoreboards are unchanged."
    StayAmmoDisplayText="Pickups: Weapon Stay Ammo"
    StayAmmoDescText="With weapon stay on, touching a weapon you already have gives half the ammo of its ammo pickup (5 Shock Rifle cores, 25 Link Gun charges). Each player can then only get ammo from that weapon again after its respawn time (30 seconds) has passed, which taking the weapon from it also starts. Dying resets the wait. Super weapons don't stay, so are unaffected."
    GroupName="UT2026"
    FriendlyName="UT2026 Gameplay"
    Description="Gameplay tweaks for faster, punchier matches. Most weapons are reworked: a Lightning Gun that pierces players, a bouncier classic Sniper Rifle, bigger combos off others' shock balls, an Assault Rifle shotgun, and more. Movement gets bunny hopping, multiple wall dodges and adrenaline speed in place of combos. Plus Quake 3 style flat armor, overhealing health packs and HUD extras. Most of it can be turned off in the settings. Details: https://github.com/chairmanbrando/UT2004/blob/main/UT2026/README.md"
    bAddToServerPackages=True
}
