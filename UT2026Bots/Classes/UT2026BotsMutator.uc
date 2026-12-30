//==============================================================================
//  UT2026 Bots: bot behaviour tweaks.
//  - Bots only crouch to get through low passages, never to aim, camp, shield
//    or advance cautiously (BotCrouchControl, one per bot, spawned with it).
//  - Console command to change bot skill mid-match: "mutate botskill up",
//    "mutate botskill down", "mutate botskill <0-7>", or "mutate botskill" to
//    show it. Offline, from a listen server's host, or from an admin.
//  - "mutate idlebots" (same people) toggles idle bots: they stay alive,
//    animated and aware of you, turning to face you, but can't move, jump,
//    dodge, fire or start combos, so they make test targets. Their speeds are
//    zeroed (kept per pawn and put back when toggled off), their weapons' next
//    shot is held off, and their adrenaline is kept below a combo. Works on any
//    bot class. Knockback still moves them. Bots in vehicles are left alone.
//  - Bots don't yell at teammates hitting them when friendly fire is off
//    (UT26Bot, made the stock character's controller class, which bots spawn
//    as: DeathMatch.SpawnBot).
//  - Bots wait as long as players to dodge again after landing from a dodge
//    (UT26Bot too).
//  - Bots' strafe jumps keep the speed they have, as players' do, instead of
//    leaving at full speed in any direction (UT26Bot too).
//  - Bots take UDamage into account when sizing up a fight (UT26Bot too).
//  - Bots stop trying a map's dodge-up jump once one misses it (UT26Bot too).
//  - Bots pick Minigun modes by range, mid-burst too (UT26Bot too).
//  - Bots stuck in midair get kicked loose, or suicide (UT26Bot too).
//  - Bots don't go for adrenaline pills mid-fight (UT26Bot too).
//  - Bots don't break off close fights with an enemy in sight for pickups,
//    save big ones, very near ones and ones on the way (UT26Bot too).
//  - Bots heading for a pickup mid-fight keep facing and shooting their
//    enemy on the way (UT26Bot too).
//  - Bots stuck scraping along the top edge of a steep slope get pushed off
//    it toward the lower goal they want (UT26Bot too).
//  - Bots heading downstairs past a lift drop into its shaft instead of
//    waiting for the lift to come up (UT26Bot too).
//  - Flag carriers route around enemies they've seen or heard recently
//    (UT26Bot too).
//  - Hurt defenders go for health and shields before taking up their post
//    again (UT26Bot too).
//  - Bots only pull out the Ion Painter when its cannon can reach the target:
//    not indoors (UT26Bot too).
//  - Players walking into teammate bots shove them aside (UT26Bot too).
//  - Bots don't pick the Assault Rifle over Flak or Bio at range (UT26Bot too).
//  - Bots lob Flak shells at mid range (UT26Bot too).
//  - Bots dodge a Flak chunk as if it were the whole volley (UT26Bot too).
//  - Bots aim at where they saw their target a reaction time ago, not where
//    it is this instant (UT26Bot too).
//  - Bots react to seeing someone only after a reaction time (UT26Bot too).
//  - Bots dodge instant-hit shots only after a reaction time (UT26Bot too).
//  - Shock Rifle and Lightning Gun pickups (and the classic Sniper Rifle's)
//    are worth HitscanDesirePct % of the usual to bots: their MaxDesireability,
//    stock 1.2 times the weapon's AIRating (WeaponPickup.PostBeginPlay), which
//    is what bots weigh pickups by when picking one to go for. The weapons'
//    own ratings, which also pick what bots fire and size up fights with, are
//    left alone. Only matters when bots choose pickups by worth: hunting for a
//    weapon, falling back mid-fight, retreating or roaming; detours off a
//    team objective's route rate all weapons the same (WeaponPickup.DetourWeight).
//==============================================================================

class UT2026BotsMutator extends Mutator
    config;

var config bool bNoBotCrouch;
var config bool bBotSkillCommand;
var config bool bQuietTeamHits;
var config bool bHumanDodgeTiming;
var config bool bHumanJumps;
var config bool bRespectUDamage;
var config bool bDropFailedDodgeUps;
var config bool bMinigunRange;
var config bool bUnstickHovering;
var config bool bIgnoreFightAdrenaline;
var config bool bStayInFights;
var config bool bFaceEnemyForPickups;
var config bool bUnstickLedges;
var config bool bAimReaction;
var config bool bSpotReaction;
var config bool bWarnReaction;
var config bool bHearReaction;
var config bool bDropDownLifts;
var config bool bEarlyDoors;
var config bool bCarrierAvoidance;
var config bool bHealBeforeDefending;
var config bool bIonPainterSky;
var config bool bPushableBots;
var config bool bShortRangeAR;
var config bool bFlakShellBand;
var config bool bFlakVolleyDodge;
var config int ReactionPct;     // bots' aim reaction time, % of the built-in (UT26Bot.AimDelay)
var config int HitscanDesirePct;    // hitscan weapon pickups' worth to bots, % of stock

var bool bBotClassSet;      // xPawn's controller class is UT26Bot, ours to put back
var array<WeaponPickup> NewHitscanPickups;  // spawned since the last tick, worth not yet scaled

var localized string NoCrouchDisplayText, NoCrouchDescText;
var localized string SkillCommandDisplayText, SkillCommandDescText;
var localized string QuietTeamHitsDisplayText, QuietTeamHitsDescText;
var localized string DodgeTimingDisplayText, DodgeTimingDescText;
var localized string HumanJumpsDisplayText, HumanJumpsDescText;
var localized string RespectUDamageDisplayText, RespectUDamageDescText;
var localized string DodgeUpDisplayText, DodgeUpDescText;
var localized string MinigunDisplayText, MinigunDescText;
var localized string UnstickDisplayText, UnstickDescText;
var localized string FightAdrenalineDisplayText, FightAdrenalineDescText;
var localized string StayInFightsDisplayText, StayInFightsDescText;
var localized string FaceEnemyDisplayText, FaceEnemyDescText;
var localized string LedgesDisplayText, LedgesDescText;
var localized string AimReactionDisplayText, AimReactionDescText;
var localized string SpotReactionDisplayText, SpotReactionDescText;
var localized string WarnReactionDisplayText, WarnReactionDescText;
var localized string HearReactionDisplayText, HearReactionDescText;
var localized string DropLiftsDisplayText, DropLiftsDescText;
var localized string EarlyDoorsDisplayText, EarlyDoorsDescText;
var localized string CarrierDisplayText, CarrierDescText;
var localized string HealDefendDisplayText, HealDefendDescText;
var localized string IonPainterDisplayText, IonPainterDescText;
var localized string PushDisplayText, PushDescText;
var localized string ShortARDisplayText, ShortARDescText;
var localized string FlakShellDisplayText, FlakShellDescText;
var localized string FlakVolleyDisplayText, FlakVolleyDescText;
var localized string ReactionPctDisplayText, ReactionPctDescText;
var localized string HitscanDesireDisplayText, HitscanDesireDescText;
var localized string SkillMessage, SkillNames[8];

// an idled bot's pawn's own movement values, to put back
struct HeldPawn
{
    var Pawn P;
    var float GroundSpeed, WaterSpeed, LadderSpeed, AirControl, JumpZ, DodgeSpeedZ, MultiJumpBoost;
};

var bool bIdleBots;
var array<HeldPawn> Held;
var localized string IdleBotsOnText, IdleBotsOffText;

// Bots spawn as their character class's controller class, the stock one's
// xBot. Changing a class default lasts past this match, so it's put back when
// the map changes; a UT26Bot without this mutator acts as stock anyway.
function PostBeginPlay()
{
    Super.PostBeginPlay();
    if ( (bQuietTeamHits || bHumanDodgeTiming || bHumanJumps || bRespectUDamage || bDropFailedDodgeUps || bMinigunRange || bUnstickHovering || bIgnoreFightAdrenaline || bStayInFights || bFaceEnemyForPickups || bUnstickLedges || bAimReaction || bSpotReaction || bWarnReaction || bHearReaction || bDropDownLifts || bEarlyDoors || bCarrierAvoidance || bHealBeforeDefending || bIonPainterSky || bPushableBots || bShortRangeAR || bFlakShellBand || bFlakVolleyDodge) && class'xPawn'.default.ControllerClass == class'xBot' )
    {
        class'xPawn'.default.ControllerClass = class'UT26Bot';
        bBotClassSet = true;
    }
}

function RestoreBotClass()
{
    if ( bBotClassSet )
    {
        class'xPawn'.default.ControllerClass = class'xBot';
        bBotClassSet = false;
    }
}

function ServerTraveling(string URL, bool bItems)
{
    RestoreBotClass();
    Super.ServerTraveling(URL, bItems);
}

function Destroyed()
{
    RestoreBotClass();
    Super.Destroyed();
}

// Called from each actor's PreBeginPlay, so for a bot before its first pawn
// spawns; see BotCrouchControl for why that matters
function bool CheckReplacement(Actor Other, out byte bSuperRelevant)
{
    if ( bNoBotCrouch && Bot(Other) != None )
        Spawn(class'BotCrouchControl', Other);
    if ( UT26Bot(Other) != None )
    {
        UT26Bot(Other).bQuietTeamHits = bQuietTeamHits;
        UT26Bot(Other).bHumanDodgeTiming = bHumanDodgeTiming;
        UT26Bot(Other).bHumanJumps = bHumanJumps;
        UT26Bot(Other).bRespectUDamage = bRespectUDamage;
        UT26Bot(Other).bDropFailedDodgeUps = bDropFailedDodgeUps;
        UT26Bot(Other).bMinigunRange = bMinigunRange;
        UT26Bot(Other).bUnstickHovering = bUnstickHovering;
        UT26Bot(Other).bIgnoreFightAdrenaline = bIgnoreFightAdrenaline;
        UT26Bot(Other).bStayInFights = bStayInFights;
        UT26Bot(Other).bFaceEnemyForPickups = bFaceEnemyForPickups;
        UT26Bot(Other).bUnstickLedges = bUnstickLedges;
        UT26Bot(Other).bDropDownLifts = bDropDownLifts;
        UT26Bot(Other).bEarlyDoors = bEarlyDoors;
        UT26Bot(Other).bCarrierAvoidance = bCarrierAvoidance;
        UT26Bot(Other).bHealBeforeDefending = bHealBeforeDefending;
        UT26Bot(Other).bIonPainterSky = bIonPainterSky;
        UT26Bot(Other).bPushableBots = bPushableBots;
        UT26Bot(Other).bShortRangeAR = bShortRangeAR;
        UT26Bot(Other).bFlakShellBand = bFlakShellBand;
        UT26Bot(Other).bFlakVolleyDodge = bFlakVolleyDodge;
        UT26Bot(Other).bAimReaction = bAimReaction && ReactionPct > 0;
        UT26Bot(Other).bSpotReaction = bSpotReaction && ReactionPct > 0;
        UT26Bot(Other).bWarnReaction = bWarnReaction && ReactionPct > 0;
        UT26Bot(Other).bHearReaction = bHearReaction && ReactionPct > 0;
        UT26Bot(Other).ReactionScale = Clamp(ReactionPct, 0, 300) / 100.0;
        UT26Bot(Other).bMultiWallDodge = PlayersMultiWallDodge();
    }
    // its worth is set in its PostBeginPlay, still to come: scaled next tick
    if ( HitscanDesirePct != 100 && IsHitscanPickup(Other) )
        NewHitscanPickups[NewHitscanPickups.Length] = WeaponPickup(Other);

    return true;
}

// Shock Rifle (instagib's too), Lightning Gun, classic Sniper Rifle, and
// replacements made from them
function bool IsHitscanPickup(Actor Other)
{
    return ( WeaponPickup(Other) != None && (Other.IsA('ShockRiflePickup')
        || Other.IsA('SniperRiflePickup') || Other.IsA('ClassicSniperRiflePickup')) );
}

function ScaleHitscanPickups()
{
    local int i;

    for ( i = 0; i < NewHitscanPickups.Length; i++ )
        if ( NewHitscanPickups[i] != None && !NewHitscanPickups[i].bDeleteMe )
            NewHitscanPickups[i].MaxDesireability *= Clamp(HitscanDesirePct, 0, 300) / 100.0;
    NewHitscanPickups.Length = 0;
}

// Whether players can wall dodge more than once a jump: UT2026's setting, read
// from its mutator by name so as not to need its package
function bool PlayersMultiWallDodge()
{
    local Mutator M;

    for ( M = Level.Game.BaseMutator; M != None; M = M.NextMutator )
        if ( M.IsA('UT2026Mutator') )
            return M.GetPropertyText("bMultiWallDodge") ~= "True";
    return false;
}

// "mutate <string>" from a player's console
function Mutate(string MutateString, PlayerController Sender)
{
    local string Cmd, Arg;

    if ( !Divide(MutateString, " ", Cmd, Arg) )
    {
        Cmd = MutateString;
        Arg = "";
    }

    if ( bBotSkillCommand && Cmd ~= "BotSkill" && CanCommandBots(Sender) )
        ChangeBotSkill(Arg);
    else if ( Cmd ~= "IdleBots" && CanCommandBots(Sender) )
        ToggleIdleBots(Sender);

    Super.Mutate(MutateString, Sender);
}

// offline, the listen server's host (who has a local viewport), or an admin
function bool CanCommandBots(PlayerController Sender)
{
    if ( Sender == None || DeathMatch(Level.Game) == None )
        return false;
    return ( Level.NetMode == NM_Standalone || Viewport(Sender.Player) != None
        || (Sender.PlayerReplicationInfo != None && Sender.PlayerReplicationInfo.bAdmin) );
}

// Sets the skill new bots get (DeathMatch.AdjustedDifficulty) and re-initializes
// every bot at it, as SpawnBot does, so turn rate, target leading, dodging and
// double jumping follow. The stock auto-adjust option (bAdjustSkill) can still
// move it afterwards.
function ChangeBotSkill(string Arg)
{
    local DeathMatch DM;
    local Controller C;
    local int NewSkill;

    DM = DeathMatch(Level.Game);
    NewSkill = Round(DM.AdjustedDifficulty);
    if ( Arg ~= "up" || Arg == "+" )
        NewSkill++;
    else if ( Arg ~= "down" || Arg == "-" )
        NewSkill--;
    else if ( Arg != "" )
        NewSkill = int(Arg);
    NewSkill = Clamp(NewSkill, 0, 7);

    if ( Arg != "" )
    {
        DM.AdjustedDifficulty = NewSkill;
        for ( C = Level.ControllerList; C != None; C = C.NextController )
            if ( Bot(C) != None )
                Bot(C).InitializeSkill(NewSkill);
    }

    Level.Game.Broadcast(self, SkillMessage@NewSkill@"("$SkillNames[NewSkill]$")");
}

function ToggleIdleBots(PlayerController Sender)
{
    bIdleBots = !bIdleBots;
    if ( bIdleBots )
        Sender.ClientMessage(IdleBotsOnText);
    else
    {
        ReleaseBots();
        Sender.ClientMessage(IdleBotsOffText);
    }
}

// Every frame while idling, so new spawns are caught and nothing (a combo
// ending, another mutator's speed boost) gets a held bot's speed back
event Tick(float DeltaTime)
{
    local Controller C;
    local Weapon W;
    local WeaponFire F;
    local int i;

    if ( NewHitscanPickups.Length > 0 )
        ScaleHitscanPickups();
    if ( !bIdleBots )
        return;

    for ( i = Held.Length - 1; i >= 0; i-- )
        if ( Held[i].P == None || Held[i].P.bDeleteMe )
            Held.Remove(i, 1);

    for ( C = Level.ControllerList; C != None; C = C.NextController )
    {
        if ( Bot(C) == None || C.Pawn == None || Vehicle(C.Pawn) != None || C.Pawn.Health <= 0 )
            continue;

        if ( FindHeld(C.Pawn) < 0 )
            HoldPawn(C.Pawn);
        StopPawn(C.Pawn);

        // no combos: bots start one at AdrenalineMax
        if ( C.Adrenaline >= C.AdrenalineMax )
            C.Adrenaline = C.AdrenalineMax - 1;

        // Weapon.ReadyToFire and the fire loop both wait for NextFireTime
        W = C.Pawn.Weapon;
        if ( W != None )
            for ( i = 0; i < 2; i++ )
            {
                F = W.GetFireMode(i);
                if ( F != None )
                    F.NextFireTime = Level.TimeSeconds + 1.0;
            }
    }
}

function int FindHeld(Pawn P)
{
    local int i;

    for ( i = 0; i < Held.Length; i++ )
        if ( Held[i].P == P )
            return i;
    return -1;
}

function HoldPawn(Pawn P)
{
    local int i;

    i = Held.Length;
    Held.Length = i + 1;
    Held[i].P = P;
    Held[i].GroundSpeed = P.GroundSpeed;
    Held[i].WaterSpeed = P.WaterSpeed;
    Held[i].LadderSpeed = P.LadderSpeed;
    Held[i].AirControl = P.AirControl;
    Held[i].JumpZ = P.JumpZ;
    if ( xPawn(P) != None )
    {
        Held[i].DodgeSpeedZ = xPawn(P).DodgeSpeedZ;
        Held[i].MultiJumpBoost = xPawn(P).MultiJumpBoost;
    }
}

// Dodges are DodgeSpeedFactor * GroundSpeed across, DodgeSpeedZ up
function StopPawn(Pawn P)
{
    P.GroundSpeed = 0;
    P.WaterSpeed = 0;
    P.LadderSpeed = 0;
    P.AirControl = 0;
    P.JumpZ = 0;
    if ( xPawn(P) != None )
    {
        xPawn(P).DodgeSpeedZ = 0;
        xPawn(P).MultiJumpBoost = 0;
    }
}

function ReleaseBots()
{
    local int i;
    local Pawn P;

    for ( i = 0; i < Held.Length; i++ )
    {
        P = Held[i].P;
        if ( P == None || P.bDeleteMe )
            continue;
        P.GroundSpeed = Held[i].GroundSpeed;
        P.WaterSpeed = Held[i].WaterSpeed;
        P.LadderSpeed = Held[i].LadderSpeed;
        P.AirControl = Held[i].AirControl;
        P.JumpZ = Held[i].JumpZ;
        if ( xPawn(P) != None )
        {
            xPawn(P).DodgeSpeedZ = Held[i].DodgeSpeedZ;
            xPawn(P).MultiJumpBoost = Held[i].MultiJumpBoost;
        }
    }
    Held.Length = 0;
}

static function FillPlayInfo(PlayInfo PlayInfo)
{
    Super.FillPlayInfo(PlayInfo);

    PlayInfo.AddSetting(default.RulesGroup, "bNoBotCrouch", default.NoCrouchDisplayText, 0, 1, "Check");
    PlayInfo.AddSetting(default.RulesGroup, "bBotSkillCommand", default.SkillCommandDisplayText, 0, 1, "Check");
    PlayInfo.AddSetting(default.RulesGroup, "bQuietTeamHits", default.QuietTeamHitsDisplayText, 0, 1, "Check");
    PlayInfo.AddSetting(default.RulesGroup, "bHumanDodgeTiming", default.DodgeTimingDisplayText, 0, 1, "Check");
    PlayInfo.AddSetting(default.RulesGroup, "bHumanJumps", default.HumanJumpsDisplayText, 0, 1, "Check");
    PlayInfo.AddSetting(default.RulesGroup, "bRespectUDamage", default.RespectUDamageDisplayText, 0, 1, "Check");
    PlayInfo.AddSetting(default.RulesGroup, "bDropFailedDodgeUps", default.DodgeUpDisplayText, 0, 1, "Check");
    PlayInfo.AddSetting(default.RulesGroup, "bMinigunRange", default.MinigunDisplayText, 0, 1, "Check");
    PlayInfo.AddSetting(default.RulesGroup, "bUnstickHovering", default.UnstickDisplayText, 0, 1, "Check");
    PlayInfo.AddSetting(default.RulesGroup, "bIgnoreFightAdrenaline", default.FightAdrenalineDisplayText, 0, 1, "Check");
    PlayInfo.AddSetting(default.RulesGroup, "bStayInFights", default.StayInFightsDisplayText, 0, 1, "Check");
    PlayInfo.AddSetting(default.RulesGroup, "bFaceEnemyForPickups", default.FaceEnemyDisplayText, 0, 1, "Check");
    PlayInfo.AddSetting(default.RulesGroup, "bUnstickLedges", default.LedgesDisplayText, 0, 1, "Check");
    PlayInfo.AddSetting(default.RulesGroup, "bDropDownLifts", default.DropLiftsDisplayText, 0, 1, "Check");
    PlayInfo.AddSetting(default.RulesGroup, "bEarlyDoors", default.EarlyDoorsDisplayText, 0, 1, "Check");
    PlayInfo.AddSetting(default.RulesGroup, "bCarrierAvoidance", default.CarrierDisplayText, 0, 1, "Check");
    PlayInfo.AddSetting(default.RulesGroup, "bHealBeforeDefending", default.HealDefendDisplayText, 0, 1, "Check");
    PlayInfo.AddSetting(default.RulesGroup, "bIonPainterSky", default.IonPainterDisplayText, 0, 1, "Check");
    PlayInfo.AddSetting(default.RulesGroup, "bPushableBots", default.PushDisplayText, 0, 1, "Check");
    PlayInfo.AddSetting(default.RulesGroup, "bShortRangeAR", default.ShortARDisplayText, 0, 1, "Check");
    PlayInfo.AddSetting(default.RulesGroup, "bFlakShellBand", default.FlakShellDisplayText, 0, 1, "Check");
    PlayInfo.AddSetting(default.RulesGroup, "bFlakVolleyDodge", default.FlakVolleyDisplayText, 0, 1, "Check");
    PlayInfo.AddSetting(default.RulesGroup, "bAimReaction", default.AimReactionDisplayText, 0, 1, "Check");
    PlayInfo.AddSetting(default.RulesGroup, "bSpotReaction", default.SpotReactionDisplayText, 0, 1, "Check");
    PlayInfo.AddSetting(default.RulesGroup, "bWarnReaction", default.WarnReactionDisplayText, 0, 1, "Check");
    PlayInfo.AddSetting(default.RulesGroup, "bHearReaction", default.HearReactionDisplayText, 0, 1, "Check");
    PlayInfo.AddSetting(default.RulesGroup, "ReactionPct", default.ReactionPctDisplayText, 0, 1, "Text", "3;0:300");
    PlayInfo.AddSetting(default.RulesGroup, "HitscanDesirePct", default.HitscanDesireDisplayText, 0, 1, "Text", "3;0:300");
}

static event string GetDescriptionText(string PropName)
{
    switch (PropName)
    {
        case "bNoBotCrouch":        return default.NoCrouchDescText;
        case "bBotSkillCommand":    return default.SkillCommandDescText;
        case "bQuietTeamHits":      return default.QuietTeamHitsDescText;
        case "bHumanDodgeTiming":   return default.DodgeTimingDescText;
        case "bHumanJumps":         return default.HumanJumpsDescText;
        case "bRespectUDamage":     return default.RespectUDamageDescText;
        case "bDropFailedDodgeUps": return default.DodgeUpDescText;
        case "bMinigunRange":       return default.MinigunDescText;
        case "bUnstickHovering":    return default.UnstickDescText;
        case "bIgnoreFightAdrenaline": return default.FightAdrenalineDescText;
        case "bStayInFights":       return default.StayInFightsDescText;
        case "bFaceEnemyForPickups": return default.FaceEnemyDescText;
        case "bUnstickLedges":      return default.LedgesDescText;
        case "bDropDownLifts":      return default.DropLiftsDescText;
        case "bEarlyDoors":         return default.EarlyDoorsDescText;
        case "bCarrierAvoidance":   return default.CarrierDescText;
        case "bHealBeforeDefending": return default.HealDefendDescText;
        case "bIonPainterSky":      return default.IonPainterDescText;
        case "bPushableBots":       return default.PushDescText;
        case "bShortRangeAR":       return default.ShortARDescText;
        case "bFlakShellBand":      return default.FlakShellDescText;
        case "bFlakVolleyDodge":    return default.FlakVolleyDescText;
        case "bAimReaction":        return default.AimReactionDescText;
        case "bSpotReaction":       return default.SpotReactionDescText;
        case "bWarnReaction":       return default.WarnReactionDescText;
        case "bHearReaction":       return default.HearReactionDescText;
        case "ReactionPct":         return default.ReactionPctDescText;
        case "HitscanDesirePct":    return default.HitscanDesireDescText;
    }

    return Super.GetDescriptionText(PropName);
}

defaultproperties
{
    bNoBotCrouch=True
    bBotSkillCommand=True
    NoCrouchDisplayText="Bots Only Crouch To Navigate"
    NoCrouchDescText="Bots crouch only to get through low passages, instead of crouching to aim, camp, or advance cautiously."
    SkillCommandDisplayText="Bot Skill Console Command"
    SkillCommandDescText="Allows changing bot skill mid-match from the console, e.g. bound to keys: 'mutate botskill up', 'mutate botskill down', or 'mutate botskill 0'-'7'. Online, only admins and a listen server's host can use it."
    bQuietTeamHits=True
    QuietTeamHitsDisplayText="Bots Ignore Harmless Team Hits"
    QuietTeamHitsDescText="With friendly fire off, bots don't yell 'I'm on your team!' at teammates who hit them."
    bHumanDodgeTiming=True
    DodgeTimingDisplayText="Bots Dodge At Human Pace"
    DodgeTimingDescText="Bots dodge by players' rules instead of chaining dodges back to back: landing from a dodge slows them, they wait 0.35 seconds before dodging again, and wall dodges follow the same limits."
    bHumanJumps=True
    HumanJumpsDisplayText="Bots Jump With Their Own Speed"
    HumanJumpsDescText="In fights, stock bots jump sideways by setting their speed outright: full running speed in whichever direction they like, so one running right can jump straight off to the left, a dodge in all but name. With this, their jumps keep the speed they have, as players' do, and change it in the air only as air control allows. Jumps along their paths are unchanged."
    bRespectUDamage=True
    RespectUDamageDisplayText="Bots Respect UDamage"
    RespectUDamageDescText="Bots count UDamage as doubling its holder's weapon when sizing up a fight, which stock bots ignore: they rate UDamaged enemies as bigger threats and fight them more warily, and press harder with UDamage themselves. Team objectives, like running the flag home, still come first."
    bDropFailedDodgeUps=True
    DodgeUpDisplayText="Bots Give Up Broken Dodge Jumps"
    DodgeUpDescText="Maps can mark spots that bots should reach with a dodge then double jump, which bots attempt untested, over and over if it can't be done. Once bots have missed one 3 times without being hurt, they stop treating it as a dodge jump for the rest of the match and judge it like any other jump: they may double jump, impact jump or translocate there, or go another way."
    bMinigunRange=True
    MinigunDisplayText="Bots Switch Minigun Modes By Range"
    MinigunDescText="Bots use the Minigun's alt-fire from 1500 units away instead of 2000, and switch modes mid-burst when their target crosses that range, instead of keeping the mode they started with until they stop firing."
    bUnstickHovering=True
    UnstickDisplayText="Bots Escape Midair Snags"
    UnstickDescText="A bot stuck hovering in midair (falling but not moving for 2 seconds, e.g. after a jump spot goes wrong) gets kicked loose with a random hop. After 5 kicks without landing, it suicides. Stock bots hover until killed."
    bIgnoreFightAdrenaline=True
    FightAdrenalineDisplayText="Bots Skip Adrenaline In Fights"
    FightAdrenalineDescText="Bots don't back off from a fight, or retreat, toward adrenaline pills: within 2 seconds of seeing their enemy, pills are worth nothing to them. They still pick up any they run over, and go for them as usual otherwise."
    bStayInFights=True
    StayInFightsDisplayText="Bots Stay In Close Fights"
    StayInFightsDescText="Bots don't turn away from a close fight (enemy in sight and within 2000 units) to go for a pickup, unless it's a big one (UDamage, shields, keg, superweapons), within 400 units, or on the way to the enemy. Retreating bots, and ones without a weapon worth fighting with, still head for pickups as usual."
    bFaceEnemyForPickups=True
    FaceEnemyDisplayText="Bots Shoot On Pickup Runs"
    FaceEnemyDescText="A bot heading for a pickup mid-fight, or retreating to one, keeps facing its enemy and shooting on the way, strafing and backpedalling there. Stock bots below Godlike often turn their backs to face where they're going, and stop firing."
    bUnstickLedges=True
    LedgesDisplayText="Bots Get Past Ledges And Curbs"
    LedgesDescText="A bot heading down from the top of a slope too steep to walk (a dodge ramp, a slanted ledge) scrapes sideways along the edge, sometimes for seconds; after 0.4 seconds without headway, with a clear drop ahead, it's pushed off. A bot walking into a curb a little too tall to step up stares into it until something changes its plans; after 0.5 seconds without headway, it jumps up, double jumping if it must."
    bDropDownLifts=True
    DropLiftsDisplayText="Bots Drop Down Lift Shafts"
    DropLiftsDescText="A bot heading downstairs past a lift whose platform is below drops into the shaft and walks off at the bottom, instead of waiting at the top for the lift to come up, which some only do when someone below steps on them. Only for falls that don't hurt."
    bEarlyDoors=True
    EarlyDoorsDisplayText="Bots Go Through Opening Doors"
    EarlyDoorsDescText="Stock bots wait for a door to finish opening before going through, however slow it is. With this, they go as soon as the gap is big enough to walk through standing up."
    bCarrierAvoidance=True
    CarrierDisplayText="Flag Carriers Avoid Known Enemies"
    CarrierDescText="Stock flag carriers take the cheapest route home whoever's on it. With this, they route around enemies they've seen or heard in the last 6 seconds, where they were at the time, steering clear of paths those enemies could see. Higher-skill bots go further out of their way. The bomb carrier in Bombing Run too."
    bHealBeforeDefending=True
    HealDefendDisplayText="Hurt Defenders Heal Up"
    HealDefendDescText="Stock defenders never go looking for health, so they'll guard a post on 11 health. With this, a defender under 45 health and shield together, with no enemy seen for 3 seconds, goes for nearby health and shield pickups first, then back to its post. Not while its own flag's been taken: getting it back comes first."
    bIonPainterSky=True
    IonPainterDisplayText="Bots Only Paint Under Open Sky"
    IonPainterDescText="The Ion Cannon can only hit spots with open sky above them, but stock bots pull out the Ion Painter whenever they see an enemy level with or below them, indoors too, and paint marks that never fire. With this, they only use it on targets the cannon can reach."
    bPushableBots=True
    PushDisplayText="Players Push Teammate Bots Aside"
    PushDescText="In team games, walking into a teammate bot shoves it aside, out of your way, instead of it blocking you like a wall. Stock bots only make way for other bots."
    bShortRangeAR=True
    ShortARDisplayText="Bots Skip The AR At Range"
    ShortARDescText="Stock bots rate the Assault Rifle the same at any range, and above the Flak Cannon and Bio Rifle at a distance, so they plink at you with it and only switch to Flak once you close in. With this, past 1000 units they'd rather use Flak or Bio (Bio only reaches 1500); the AR still beats the Shield Gun."
    bFlakShellBand=True
    FlakShellDisplayText="Bots Lob Flak Shells At Range"
    FlakShellDescText="Bots mix in Flak shells, about two shots in three, at enemies 750 to 1600 units away who aren't above them, as players lob them at range. Stock bots spray chunks from 750 out unless you're well below them."
    bFlakVolleyDodge=True
    FlakVolleyDisplayText="Bots Fear Flak Volleys"
    FlakVolleyDescText="Bots judge each Flak chunk on its own 13 damage, and stock only dodges something that weak when it's headed straight at them, so they shrug off chunks that would clip them. With this, the chunk a bot is watching counts as the whole 9-chunk volley, so near misses get dodged, as rockets' do. Chunks fired from close up are still too fast to react to."
    bAimReaction=True
    AimReactionDisplayText="Bots Aim With Reaction Time"
    AimReactionDescText="Stock bots aim every shot at exactly where you are, so up close they track every strafe and dodge perfectly. With this, they aim at where they saw you a reaction time ago (0.3 seconds at Novice down to 0.125 at Godlike), carried on in the direction you were moving. They keep up with steady movement but are fooled by quick changes of direction, as people are."
    bSpotReaction=True
    SpotReactionDisplayText="Bots Notice With Reaction Time"
    SpotReactionDescText="Stock bots react to you the moment they first see you: picking you as their target, turning and firing. With this, they react only after seeing you for a reaction time (the same as for aiming), so a quick peek goes unnoticed and a bot surprised round a corner hesitates. Fights already under way carry on as usual."
    bWarnReaction=True
    WarnReactionDisplayText="Bots Dodge Hitscan With Reaction Time"
    WarnReactionDescText="Hitscan shots (beams, the Lightning Gun) sometimes warn their target, and stock bots at Adept and up dodge the instant they're warned, so under a fast-firing beam they hop about nonstop. With this, they dodge only after a reaction time (the same as for aiming), and ignore further warnings meanwhile."
    bHearReaction=True
    HearReactionDisplayText="Bots Hear With Reaction Time"
    HearReactionDescText="Every shot makes a noise, and a stock bot that hears one while it has no target reacts that same instant: it picks you as its target, often sidesteps at random, and can then dodge the shot, so shots from behind seem to be dodged the moment they're fired. With this, a bot reacts to hearing you only after a reaction time (the same as for aiming), so a shot at an unaware bot gets no dodge. Fights already under way carry on as usual."
    ReactionPct=100
    ReactionPctDisplayText="Bot Reaction Time (%)"
    ReactionPctDescText="Bots' aim reaction time as a % of the built-in, 0-300. Covers aiming, noticing and hearing you, and dodging hitscan. Higher makes them easier to juke, slower to spot or hear you and slower to dodge; 0 turns all four off."
    HitscanDesirePct=125
    HitscanDesireDisplayText="Bots' Hitscan Pickup Worth (%)"
    HitscanDesireDescText="How much bots want Shock Rifle and Lightning Gun pickups, as a % of stock, 0-300. At 125 both edge past the Rocket Launcher, the most wanted of the rest. Matters when bots pick a pickup to go for, not on detours from team objectives. 100 is stock."
    SkillMessage="Bot skill:"
    SkillNames(0)="Novice"
    SkillNames(1)="Average"
    SkillNames(2)="Experienced"
    SkillNames(3)="Skilled"
    SkillNames(4)="Adept"
    SkillNames(5)="Masterful"
    SkillNames(6)="Inhuman"
    SkillNames(7)="Godlike"
    IdleBotsOnText="Idle bots: on. They can't move or fire."
    IdleBotsOffText="Idle bots: off."
    GroupName="UT2026Bots"
    FriendlyName="UT2026 Bots"
    Description="Bot behaviour tweaks: bots dodge at a human pace, respect UDamage, crouch only when they must and use the Minigun smarter, and they recover from broken jumps and midair snags. Also a console command to change bot skill mid-match. Each can be turned off in the settings. Details: https://github.com/chairmanbrando/UT2004/blob/main/UT2026Bots/README.md"
}
