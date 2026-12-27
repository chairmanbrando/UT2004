//==============================================================================
//  Measures each kill, killer's pawn to victim's, as the victim dies
//  (ScoreKill comes before the victim's controller lets go of its pawn), and
//  sends the "You killed" line with it to the killer, and the "You were
//  killed by" line (KillDistanceVictimMessage) to the victim: switch 1 + whole
//  meters. Spectators viewing either get theirs.
//  A killer who has died since firing (their rocket landed after they died)
//  has no pawn to measure from: dying unpossesses it, though the kill is still
//  theirs through the projectile's InstigatorController. So every death's
//  spot is noted here (Deaths), and such a kill is measured from where the
//  killer died, which is close to where they fired from.
//  Meters are UnitsPerMeter units: a player's collision is 88 tall, 1.68m,
//  and running speed (440) is 8.4 m/s. Without bDistance, kills are still
//  measured (for Smooch), but the lines aren't sent.
//
//  Rocketman (bRocketman): an enemy killed by a rocket while in the air, with
//  their middle more than the rocket's DamageRadius above the floor, gets the
//  killer RocketmanMessage, as a sniper headshot gets SpecialKillMessage. That
//  high, a floor shot below them couldn't have reached them (HurtRadius only
//  hurts what's centred within DamageRadius of the blast), so the rocket hit
//  them directly or something beside them, which both count.
//  NetDamage runs within the victim's TakeDamage, before its knockback (their
//  Physics is still their own) and before they die; it finds the exploding
//  rocket (bHurtEntry, set only within Projectile.HurtRadius) for its
//  DamageRadius, and traces down from the victim that far. A qualifying hit is
//  noted (RocketmanPawn, RocketmanTime), and ScoreKill, run within the same
//  TakeDamage if it killed, checks it.
//  Air Bud (bAirBud): the same for a flak shell (AirBudMessage). Its blast
//  reaches FlakShellRadius, which FlakShell.Explode passes HurtRadius rather
//  than its DamageRadius (IsAboveShellReach; AirBudPawn, AirBudTime).
//  Rocketboy (bRocketboy): an enemy killed by a rocket (the killing hit's
//  damage type, as noted by NetDamage) from RocketboyMeters or farther, as
//  measured for the message, gets the killer RocketboyMessage.
//  Help bro (bHelpBro): one Lightning Gun shot (IsLightningType) that kills
//  two or more enemies, by its beam, its branches or both, gets the killer
//  HelpBroMessage. A shot is traced all at once, so its kills come in one
//  tick: they're counted (ZapKills, ZapNoteTime) and sent the tick after.
//
//  Smooch (bSmooch): an enemy killed from SmoochMeters or closer (as measured
//  for the message, so rounded), by anything, gets both SmoochMessage. With a
//  Lightning Gun or Sniper Rifle (IsSniperType), the killer's says something else.
//
//  Overkill (bOverkill): an enemy killed by a hit that took them OverkillAmount
//  or more below zero health gets the killer OverkillMessage. Pawn.Died keeps
//  negative health, so it's still there in ScoreKill.
//  Gibbed (bGibbed): an enemy whose killing hit blew them apart (WasGibbed)
//  gets the killer GibbedMessage. Not for players killed in vehicles.
//
//  Headshot count (bHeadshotCount): a headshot kill (the damage type noted by NetDamage, as for
//  Rocketman) gets the killer HeadshotCountMessage with their headshot total,
//  which stock counts (headcount: the headshot damage type's ScoreKill, run
//  before this one), from the second on.
//
//  Bombs (bBombs): a spree's every 5 kills past Wicked Sick (30) get everyone
//  SpreeBombMessage, as stock's spree messages (CheckBomb).
//
//  Humiliation (bHumiliation): an enemy killed with the Shield Gun (the
//  killing hit's damage type, as noted by NetDamage) gets the killer
//  HumiliationMessage.
//
//  Awards (bAwards): stock's Flak Monkey, Combo Whore, Head Hunter and Road
//  Rampage, which it only announces, get the killer AwardMessage when their
//  count reaches the award's (CheckAwards), once a match (AwardsShown). So do
//  AwardKills enemy kills by each of AwardTypes, counted here (IsAwardType).
//
//  Nice combo (bNiceCombo): an enemy killed by a shock combo (noted by
//  NetDamage, as for Rocketman) while the killer was falling (jumping, dodging
//  or launched) at NiceComboSpeed or more, in any direction, gets the killer
//  NiceComboMessage. The combo is instant, so ScoreKill sees the killer as
//  they were when they fired.
//  Worth it (bWorthIt): if the combo killed its maker too, and they were
//  going fast enough for a nice combo (NiceComboSpeed, in the air), they get
//  "Worth it!" (NiceComboMessage switch 1) instead.
//  Oops (bOops): any other blast (a rocket's, a flak shell's, a grenade's...)
//  that killed an enemy and its maker too gets them OopsMessage, and so does
//  a combo that did, made too slowly for "Worth it!".
//  The maker's speed is taken at both notes, as either can come first: the
//  enemy's death (their pawn's gone if they died first) and their own
//  (dying adds no knockback, so it's still their speed when they fired).
//  A blast is the actor whose HurtRadius is running (bHurtEntry), which it is
//  through every TakeDamage, so ScoreKill can find it (FindBlast). It reaches
//  the killer before or after their victims, in no set order, so blast kills
//  and suicides are noted (BlastKills, BlastSuicides) and matched as each
//  comes, while the blast is still there to compare, then sent the tick after.
//
//  Revenge (bRevenge): killing the enemy who last killed you, within
//  RevengeSeconds of that death, gets the killer RevengeMessage. Each enemy
//  kill notes the victim's killer and when (Killers); a revenge uses the note
//  up, so the same death can't be avenged twice. A kill under
//  RevengeMinSeconds after that death is a trade (a projectile still in the
//  air, both firing at once), not a revenge: it uses the note up too.
//==============================================================================

class KillCelebrationsRules extends GameRules;

struct Death
{
    var Controller C;
    var vector Spot;
};

var array<Death> Deaths;
var float UnitsPerMeter;

var bool bDistance;
var bool bHeadshotCount;
var bool bAwards;

struct Awarded
{
    var PlayerReplicationInfo PRI;
    var int Bits;               // 1 << AwardMessage switch, for each shown
    var int Kills[7];           // enemy kills by each of AwardTypes
};

var array<Awarded> AwardsShown;
var class<DamageType> AwardTypes[7];    // AwardMessage switch 4 on, as counted here
var int AwardKills;                     // how many of one for its award
var Pawn LastHitPawn;                   // the last hit, its damage type, and when
var class<DamageType> LastHitType;
var float LastHitTime;
var bool bHumiliation;
var bool bBombs;
var bool bRocketman;
var bool bSmooch;
var int SmoochMeters;
var Pawn RocketmanPawn;         // the last qualifying rocket hit, and when
var float RocketmanTime;
var bool bAirBud;
var float FlakShellRadius;
var Pawn AirBudPawn;            // the last qualifying flak shell hit, and when
var float AirBudTime;
var bool bOverkill;
var int OverkillAmount;
var bool bGibbed;
var Pawn HeadshotPawn;          // the last headshot hit, and when
var float HeadshotTime;
var bool bNiceCombo;
var int NiceComboSpeed;
var bool bRocketboy;
var int RocketboyMeters;
var bool bWorthIt;
var bool bOops;
var bool bHelpBro;
var Pawn ComboPawn;             // the last shock combo hit, and when
var float ComboTime;

struct BlastKill
{
    var Controller Killer;
    var Actor Blast;
    var bool bCombo;            // a shock combo's
    var bool bFast;             // Killer was at nice combo speed
    var bool bSuicide;          // the blast killed Killer too
};

struct BlastSuicide
{
    var Controller C;
    var Actor Blast;
    var bool bFast;             // C was at nice combo speed
};

var bool bRevenge;
var float RevengeSeconds;
var float RevengeMinSeconds;      // sooner than this after the death is a trade

struct KillerNote
{
    var Controller Victim;
    var Controller Killer;
    var float Time;
};

var array<KillerNote> Killers;            // each player's last enemy killer, and when

var array<BlastKill> BlastKills;        // this tick's blast kills of enemies,
var array<BlastSuicide> BlastSuicides;  // and players killed by their own blast
var float BlastNoteTime;

struct ZapKill
{
    var Controller Killer;
    var int Kills;
};

var array<ZapKill> ZapKills;           // this tick's Lightning Gun kills of enemies
var float ZapNoteTime;

function int NetDamage(int OriginalDamage, int Damage, Pawn Injured, Pawn InstigatedBy, vector HitLocation, out vector Momentum, class<DamageType> DamageType)
{
    LastHitPawn = Injured;
    LastHitType = DamageType;
    LastHitTime = Level.TimeSeconds;
    // headshot damage types sever the head (the Lightning Gun's, the Sniper Rifle's)
    if ( Injured != None && DamageType != None && DamageType.default.bSpecial && DamageType.default.bAlwaysSevers )
    {
        HeadshotPawn = Injured;
        HeadshotTime = Level.TimeSeconds;
    }
    if ( (bNiceCombo || bWorthIt) && Injured != None && ClassIsChildOf(DamageType, class'DamTypeShockCombo') )
    {
        ComboPawn = Injured;
        ComboTime = Level.TimeSeconds;
    }
    if ( bRocketman && Injured != None && Vehicle(Injured) == None && Injured.Physics == PHYS_Falling
        && ClassIsChildOf(DamageType, class'DamTypeRocket') && IsAboveBlastReach(Injured) )
    {
        RocketmanPawn = Injured;
        RocketmanTime = Level.TimeSeconds;
    }
    if ( bAirBud && Injured != None && Vehicle(Injured) == None && Injured.Physics == PHYS_Falling
        && ClassIsChildOf(DamageType, class'DamTypeFlakShell') && IsAboveShellReach(Injured) )
    {
        AirBudPawn = Injured;
        AirBudTime = Level.TimeSeconds;
    }
    return Super.NetDamage(OriginalDamage, Damage, Injured, InstigatedBy, HitLocation, Momentum, DamageType);
}

// P's middle is more than the exploding rocket's DamageRadius above the floor;
// false if no exploding rocket is found
function bool IsAboveBlastReach(Pawn P)
{
    local RocketProj R;
    local vector HitLocation, HitNormal;

    foreach DynamicActors(class'RocketProj', R)
        if ( R.bHurtEntry )
            return ( Trace(HitLocation, HitNormal, P.Location - vect(0,0,1) * R.DamageRadius, P.Location, false) == None );
    return false;
}

// as IsAboveBlastReach, for an exploding flak shell, whose blast reaches
// FlakShellRadius (FlakShell.Explode's, not its DamageRadius)
function bool IsAboveShellReach(Pawn P)
{
    local FlakShell S;
    local vector HitLocation, HitNormal;

    foreach DynamicActors(class'FlakShell', S)
        if ( S.bHurtEntry )
            return ( Trace(HitLocation, HitNormal, P.Location - vect(0,0,1) * FlakShellRadius, P.Location, false) == None );
    return false;
}

// P's killing hit blew them apart: severed at the spine, which
// xPawn.ProcessHitFX turns into a full gib, or a damage type that always gibs.
// xPawn.PlayHit records the hit (DoDamageFX), gib roll included, before the
// pawn dies, but a full gib can add a severed thigh or two after it, so every
// entry is checked: only a killing hit severs anything, so a severed spine in
// any of them is this death's.
function bool WasGibbed(xPawn P)
{
    local int i;

    i = (P.HitFxTicker + ArrayCount(P.HitFx) - 1) % ArrayCount(P.HitFx);
    if ( P.HitFx[i].damtype != None && P.HitFx[i].damtype.default.bAlwaysGibs )
        return true;
    for ( i = 0; i < ArrayCount(P.HitFx); i++ )
        if ( P.HitFx[i].bSever && (P.HitFx[i].Bone == 'spine' || P.HitFx[i].Bone == 'None') )
            return true;
    return false;
}

// Killed died of the qualifying rocket hit just noted, from an enemy
function bool IsRocketman(Controller Killer, Controller Killed)
{
    return ( bRocketman && RocketmanPawn != None && RocketmanPawn == Killed.Pawn && RocketmanTime == Level.TimeSeconds
        && IsEnemyKill(Killer, Killed) );
}

// Killed died of the qualifying flak shell hit just noted, from an enemy
function bool IsAirBud(Controller Killer, Controller Killed)
{
    return ( bAirBud && AirBudPawn != None && AirBudPawn == Killed.Pawn && AirBudTime == Level.TimeSeconds
        && IsEnemyKill(Killer, Killed) );
}

// Killed died of the shock combo hit just noted
function bool IsComboDeath(Controller Killed)
{
    return ( ComboPawn != None && ComboPawn == Killed.Pawn && ComboTime == Level.TimeSeconds );
}

// Killer is in the air and moving fast, in any direction (with or without
// bNiceCombo: "Worth it!" needs it too)
function bool IsNiceComboSpeed(Controller Killer)
{
    return ( Killer != None && xPawn(Killer.Pawn) != None && Killer.Pawn.Physics == PHYS_Falling
        && VSize(Killer.Pawn.Velocity) >= NiceComboSpeed );
}

// the actor whose HurtRadius is hurting someone now (bHurtEntry is set only
// while it runs), or None. Projectiles' blasts and others' (a vehicle's
// wreck, the Redeemer's) alike.
function Actor FindBlast()
{
    local Actor A;

    foreach DynamicActors(class'Actor', A)
        if ( A.bHurtEntry )
            return A;
    return None;
}

// one blast hurts everyone in range in no set order, so whether the killer
// died of it too is matched as each is noted, and sent a tick later
function NoteBlastKill(Controller Killer, Actor Blast, bool bCombo, bool bFast)
{
    local int i, j;

    i = BlastKills.Length;
    BlastKills.Length = i + 1;
    BlastKills[i].Killer = Killer;
    BlastKills[i].Blast = Blast;
    BlastKills[i].bCombo = bCombo;
    BlastKills[i].bFast = bFast;
    for ( j = 0; j < BlastSuicides.Length; j++ )
        if ( BlastSuicides[j].C == Killer && BlastSuicides[j].Blast == Blast )
        {
            BlastKills[i].bSuicide = true;
            BlastKills[i].bFast = BlastKills[i].bFast || BlastSuicides[j].bFast;
        }
    BlastNoteTime = Level.TimeSeconds;
}

function NoteBlastSuicide(Controller C, Actor Blast, bool bFast)
{
    local int i;

    i = BlastSuicides.Length;
    BlastSuicides.Length = i + 1;
    BlastSuicides[i].C = C;
    BlastSuicides[i].Blast = Blast;
    BlastSuicides[i].bFast = bFast;
    for ( i = 0; i < BlastKills.Length; i++ )
        if ( BlastKills[i].Killer == C && BlastKills[i].Blast == Blast )
        {
            BlastKills[i].bSuicide = true;
            BlastKills[i].bFast = BlastKills[i].bFast || bFast;
        }
    BlastNoteTime = Level.TimeSeconds;
}

// one of this tick's Lightning Gun kills of an enemy, by Killer
function NoteZapKill(Controller Killer)
{
    local int i;

    for ( i = 0; i < ZapKills.Length; i++ )
        if ( ZapKills[i].Killer == Killer )
            break;
    if ( i == ZapKills.Length )
    {
        ZapKills.Length = i + 1;
        ZapKills[i].Killer = Killer;
    }
    ZapKills[i].Kills++;
    ZapNoteTime = Level.TimeSeconds;
}

// last tick's Lightning Gun shots that killed two or more enemies
function SendZapKills()
{
    local int i;
    local Controller C;
    local PlayerController PC;

    for ( i = 0; i < ZapKills.Length; i++ )
    {
        if ( ZapKills[i].Killer == None || ZapKills[i].Kills < 2 )
            continue;
        for ( C = Level.ControllerList; C != None; C = C.NextController )
        {
            PC = PlayerController(C);
            if ( PC != None && (PC == ZapKills[i].Killer || IsWatching(PC, ZapKills[i].Killer)) )
                PC.ReceiveLocalizedMessage(class'HelpBroMessage', ZapKills[i].Kills, ZapKills[i].Killer.PlayerReplicationInfo);
        }
    }
    ZapKills.Length = 0;
}

function Tick(float DeltaTime)
{
    local int i;
    local Controller C;
    local PlayerController PC;
    local class<LocalMessage> MsgClass;
    local int MsgSwitch;

    if ( ZapKills.Length > 0 && ZapNoteTime != Level.TimeSeconds )
        SendZapKills();
    if ( BlastNoteTime == Level.TimeSeconds || (BlastKills.Length == 0 && BlastSuicides.Length == 0) )
        return;
    for ( i = 0; i < BlastKills.Length; i++ )
    {
        if ( BlastKills[i].Killer == None )
            continue;
        MsgClass = class'NiceComboMessage';
        if ( BlastKills[i].bSuicide && BlastKills[i].bCombo && BlastKills[i].bFast && bWorthIt )
            MsgSwitch = 1;
        else if ( BlastKills[i].bSuicide && bOops )
        {
            MsgClass = class'OopsMessage';
            MsgSwitch = 0;
        }
        else if ( !BlastKills[i].bSuicide && BlastKills[i].bCombo && BlastKills[i].bFast && bNiceCombo )
            MsgSwitch = 0;
        else
            continue;
        for ( C = Level.ControllerList; C != None; C = C.NextController )
        {
            PC = PlayerController(C);
            if ( PC != None && (PC == BlastKills[i].Killer || IsWatching(PC, BlastKills[i].Killer)) )
                PC.ReceiveLocalizedMessage(MsgClass, MsgSwitch, BlastKills[i].Killer.PlayerReplicationInfo);
        }
    }
    BlastKills.Length = 0;
    BlastSuicides.Length = 0;
}

function bool IsEnemyKill(Controller Killer, Controller Killed)
{
    return ( Killed.PlayerReplicationInfo.Team == None || Killed.PlayerReplicationInfo.Team != Killer.PlayerReplicationInfo.Team );
}
// Killed last killed Killer, within RevengeSeconds but not before
// RevengeMinSeconds; uses that note up either way
function bool IsRevenge(Controller Killer, Controller Killed)
{
    local int i;
    local float Since;

    for ( i = 0; i < Killers.Length; i++ )
        if ( Killers[i].Victim == Killer )
        {
            Since = Level.TimeSeconds - Killers[i].Time;
            if ( Killers[i].Killer != Killed || Since > RevengeSeconds )
                return false;
            Killers.Remove(i, 1);
            return ( Since >= RevengeMinSeconds );
        }
    return false;
}

function NoteKiller(Controller Victim, Controller Killer)
{
    local int i;

    for ( i = Killers.Length - 1; i >= 0; i-- )
        if ( Killers[i].Victim == None || Killers[i].Killer == None )
            Killers.Remove(i, 1);
    for ( i = 0; i < Killers.Length; i++ )
        if ( Killers[i].Victim == Victim )
            break;
    if ( i == Killers.Length )
    {
        Killers.Length = i + 1;
        Killers[i].Victim = Victim;
    }
    Killers[i].Killer = Killer;
    Killers[i].Time = Level.TimeSeconds;
}

// where C last died; false if never
function bool FindDeath(Controller C, out vector Spot)
{
    local int i;

    for ( i = 0; i < Deaths.Length; i++ )
        if ( Deaths[i].C == C )
        {
            Spot = Deaths[i].Spot;
            return true;
        }
    return false;
}

function NoteDeath(Controller C, vector Spot)
{
    local int i;

    for ( i = Deaths.Length - 1; i >= 0; i-- )
        if ( Deaths[i].C == None )
            Deaths.Remove(i, 1);
    for ( i = 0; i < Deaths.Length; i++ )
        if ( Deaths[i].C == C )
            break;
    if ( i == Deaths.Length )
    {
        Deaths.Length = i + 1;
        Deaths[i].C = C;
    }
    Deaths[i].Spot = Spot;
}

// this kill brought a spree message, in the awards' place: Killed's spree
// ended (DeathMatch.EndSpree, to everyone; the dead pawn keeps its count), or
// Killer's own, stock's (5 to 30) or a bomb: every 5th kill of a spree, which
// this enemy kill counted
function bool SpreeAnnounced(Controller Killer, Controller Killed)
{
    local int Spree;

    if ( Killed != None && Killed.Pawn != None && Killed.Pawn.GetSpree() > 4 )
        return true;
    if ( Killer.Pawn == None )
        return false;
    Spree = Killer.Pawn.GetSpree();
    if ( Spree > 30 )
        return ( bBombs && IsBomb(Spree) );
    return ( Spree >= 5 && Spree % 5 == 0 );
}

// a spree past 30 that gets a bomb: every 5th kill, but 69 instead of 70
function bool IsBomb(int Spree)
{
    if ( Spree == 69 )
        return true;
    return ( Spree % 5 == 0 && Spree != 70 );
}

// every 5 kills in a spree past Wicked Sick (30), where stock's stop: stock
// counts it (DeathMatch.Killed, Pawn.IncrementSpree) before this
function CheckBomb(Controller Killer)
{
    local int Spree;
    local Controller C;

    Spree = Killer.Pawn.GetSpree();
    if ( Spree <= 30 || !IsBomb(Spree) )
        return;
    for ( C = Level.ControllerList; C != None; C = C.NextController )
        if ( PlayerController(C) != None )
            PlayerController(C).ReceiveLocalizedMessage(class'SpreeBombMessage', Spree, Killer.PlayerReplicationInfo);
}

// shows Killer any award their counts have just reached. Stock's four it
// counts itself, in the damage type's ScoreKill, before this one; the rest
// (AwardTypes) are counted here, by the killing hit's damage type as noted
// by NetDamage. The instagib beam is a shock beam but isn't counted as one.
function CheckAwards(Controller Killer, Controller Killed)
{
    local TeamPlayerReplicationInfo TPRI;
    local int i, j;

    i = FindAwarded(Killer.PlayerReplicationInfo);
    if ( Killed != None && Killed.Pawn != None && LastHitPawn == Killed.Pawn && LastHitTime == Level.TimeSeconds
        && LastHitType != None && IsEnemyKill(Killer, Killed) && !ClassIsChildOf(LastHitType, class'DamTypeSuperShockBeam') )
        for ( j = 0; j < ArrayCount(AwardTypes); j++ )
            if ( IsAwardType(LastHitType, j) )
            {
                AwardsShown[i].Kills[j]++;
                if ( AwardsShown[i].Kills[j] >= AwardKills )
                    ShowAward(Killer, Killed, i, 4 + j);
            }

    TPRI = TeamPlayerReplicationInfo(Killer.PlayerReplicationInfo);
    if ( TPRI == None )
        return;
    if ( TPRI.flakcount >= 15 )
        ShowAward(Killer, Killed, i, 0);
    if ( TPRI.combocount >= 15 )
        ShowAward(Killer, Killed, i, 1);
    if ( TPRI.headcount >= 15 )
        ShowAward(Killer, Killed, i, 2);
    if ( TPRI.ranovercount >= 10 )
        ShowAward(Killer, Killed, i, 3);
}

// A Lightning Gun or Sniper Rifle shot, headshots included: by the weapon its
// damage type names, or for the classic Sniper Rifle (UTClassic, not depended
// on here) by its damage types' names
function bool IsSniperType(class<DamageType> Type)
{
    local class<WeaponDamageType> WType;

    if ( Type == None )
        return false;
    if ( ClassIsChildOf(Type, class'DamTypeSniperShot') || ClassIsChildOf(Type, class'DamTypeSniperHeadShot')
        || Type.Name == 'DamTypeClassicSniper' || Type.Name == 'DamTypeClassicHeadshot' )
        return true;
    WType = class<WeaponDamageType>(Type);
    return ( WType != None && ClassIsChildOf(WType.default.WeaponClass, class'SniperRifle') );
}

// a Lightning Gun shot, headshots included: IsSniperType without the classic
// Sniper Rifle, which hits only one
function bool IsLightningType(class<DamageType> Type)
{
    return ( IsSniperType(Type) && Type.Name != 'DamTypeClassicSniper' && Type.Name != 'DamTypeClassicHeadshot' );
}

// Type counts for AwardTypes[j]. Some go by the weapon too (its damage type's
// WeaponClass), so a mod's own damage type for it still counts:
//  - the assault rifle's bullets take any of its non-grenade damage types, so a
//    primary fire turned into something else counts;
//  - the lightning gun's shot takes all of its damage types, headshots included.
function bool IsAwardType(class<DamageType> Type, int j)
{
    local class<WeaponDamageType> WType;
    local class<Weapon> WClass;

    if ( ClassIsChildOf(Type, AwardTypes[j]) )
        return true;
    WType = class<WeaponDamageType>(Type);
    if ( WType == None || WType.default.WeaponClass == None )
        return false;
    WClass = WType.default.WeaponClass;
    if ( AwardTypes[j] == class'DamTypeAssaultBullet' )
        return ( ClassIsChildOf(WClass, class'AssaultRifle') && !ClassIsChildOf(Type, class'DamTypeAssaultGrenade') );
    if ( AwardTypes[j] == class'DamTypeSniperShot' )
        return ClassIsChildOf(WClass, class'SniperRifle');
    return false;
}

// PRI's entry in AwardsShown, added if new
function int FindAwarded(PlayerReplicationInfo PRI)
{
    local int i;

    for ( i = AwardsShown.Length - 1; i >= 0; i-- )
        if ( AwardsShown[i].PRI == None )
            AwardsShown.Remove(i, 1);
    for ( i = 0; i < AwardsShown.Length; i++ )
        if ( AwardsShown[i].PRI == PRI )
            return i;
    AwardsShown.Length = i + 1;
    AwardsShown[i].PRI = PRI;
    return i;
}

// once per player per match; i is Killer's AwardsShown entry
function ShowAward(Controller Killer, Controller Killed, int i, int Award)
{
    local Controller C;
    local PlayerController PC;
    local int MsgSwitch;

    if ( (AwardsShown[i].Bits & (1 << Award)) != 0 )
        return;
    AwardsShown[i].Bits = AwardsShown[i].Bits | (1 << Award);
    MsgSwitch = Award;
    if ( SpreeAnnounced(Killer, Killed) )
        MsgSwitch += class'AwardMessage'.default.BelowSpree;

    for ( C = Level.ControllerList; C != None; C = C.NextController )
    {
        PC = PlayerController(C);
        if ( PC != None && (PC == Killer || IsWatching(PC, Killer)) )
            PC.ReceiveLocalizedMessage(class'AwardMessage', MsgSwitch, Killer.PlayerReplicationInfo);
    }
}

// PC is a spectator viewing C's pawn
function bool IsWatching(PlayerController PC, Controller C)
{
    return ( PC.PlayerReplicationInfo != None && PC.PlayerReplicationInfo.bOnlySpectator
        && Pawn(PC.ViewTarget) != None && Pawn(PC.ViewTarget).PlayerReplicationInfo == C.PlayerReplicationInfo );
}

function ScoreKill(Controller Killer, Controller Killed)
{
    local Controller C;
    local PlayerController PC;
    local vector From;
    local bool bMeasured, bRocketKill, bAirBudKill, bSmoochKill, bSniperSmooch, bOverkillKill, bGibbedKill, bHumiliationKill, bRevengeKill;
    local bool bRocketboyKill;
    local bool bCombo;
    local Actor Blast;
    local int Headshots;
    local int Meters;

    if ( Killer != None && Killed != None && Killer != Killed && Killed.Pawn != None
        && Killer.PlayerReplicationInfo != None && Killed.PlayerReplicationInfo != None )
    {
        if ( Killer.Pawn != None )
        {
            From = Killer.Pawn.Location;
            bMeasured = true;
        }
        else
            bMeasured = FindDeath(Killer, From);
        bRocketKill = IsRocketman(Killer, Killed);
        bAirBudKill = IsAirBud(Killer, Killed);
        bHumiliationKill = ( bHumiliation && LastHitPawn == Killed.Pawn && LastHitTime == Level.TimeSeconds
            && ClassIsChildOf(LastHitType, class'DamTypeShieldImpact') && IsEnemyKill(Killer, Killed) );
        if ( IsEnemyKill(Killer, Killed) )
        {
            if ( bHelpBro && LastHitPawn == Killed.Pawn && LastHitTime == Level.TimeSeconds && IsLightningType(LastHitType) )
                NoteZapKill(Killer);
            bCombo = IsComboDeath(Killed);
            if ( (bCombo && (bNiceCombo || bWorthIt)) || bOops )
            {
                Blast = FindBlast();
                if ( Blast != None )
                    NoteBlastKill(Killer, Blast, bCombo, bCombo && IsNiceComboSpeed(Killer));
            }
        }
        if ( IsEnemyKill(Killer, Killed) && xPawn(Killed.Pawn) != None )
        {
            bOverkillKill = ( bOverkill && -Killed.Pawn.Health >= OverkillAmount );
            bGibbedKill = ( bGibbed && WasGibbed(xPawn(Killed.Pawn)) );
        }
        if ( bRevenge && IsEnemyKill(Killer, Killed) )
        {
            bRevengeKill = IsRevenge(Killer, Killed);
            NoteKiller(Killed, Killer);
        }
        if ( bHeadshotCount && HeadshotPawn != None && HeadshotPawn == Killed.Pawn && HeadshotTime == Level.TimeSeconds
            && TeamPlayerReplicationInfo(Killer.PlayerReplicationInfo) != None )
            Headshots = TeamPlayerReplicationInfo(Killer.PlayerReplicationInfo).headcount;
    }
    else if ( Killer != None && Killer == Killed && Killed.Pawn != None && (bWorthIt || bOops) )
    {
        Blast = FindBlast();
        if ( Blast != None )
            NoteBlastSuicide(Killed, Blast, IsComboDeath(Killed) && IsNiceComboSpeed(Killed));
    }
    RocketmanPawn = None;
    AirBudPawn = None;
    HeadshotPawn = None;
    ComboPawn = None;

    if ( bMeasured || bRocketKill || bAirBudKill || bHumiliationKill || bOverkillKill || bGibbedKill || bRevengeKill || Headshots >= 2 )
    {
        if ( bMeasured )
        {
            Meters = Round(VSize(From - Killed.Pawn.Location) / UnitsPerMeter);
            bSmoochKill = ( bSmooch && Meters <= SmoochMeters && IsEnemyKill(Killer, Killed) );
            bSniperSmooch = ( bSmoochKill && LastHitPawn == Killed.Pawn && LastHitTime == Level.TimeSeconds && IsSniperType(LastHitType) );
            bRocketboyKill = ( bRocketboy && Meters >= RocketboyMeters && IsEnemyKill(Killer, Killed) && LastHitPawn == Killed.Pawn
                && LastHitTime == Level.TimeSeconds && ClassIsChildOf(LastHitType, class'DamTypeRocket') );
        }
        for ( C = Level.ControllerList; C != None; C = C.NextController )
        {
            PC = PlayerController(C);
            if ( PC == None )
                continue;
            if ( PC == Killer || IsWatching(PC, Killer) )
            {
                if ( bMeasured && bDistance )
                    PC.ReceiveLocalizedMessage(class'KillDistanceMessage', Meters + 1, Killer.PlayerReplicationInfo, Killed.PlayerReplicationInfo);
                if ( bRocketKill )
                    PC.ReceiveLocalizedMessage(class'RocketmanMessage', 0, Killer.PlayerReplicationInfo);
                if ( bRocketboyKill )
                    PC.ReceiveLocalizedMessage(class'RocketboyMessage', 0, Killer.PlayerReplicationInfo);
                if ( bAirBudKill )
                    PC.ReceiveLocalizedMessage(class'AirBudMessage', 0, Killer.PlayerReplicationInfo);
                if ( bHumiliationKill )
                    PC.ReceiveLocalizedMessage(class'HumiliationMessage', 0, Killer.PlayerReplicationInfo);
                if ( bSniperSmooch )
                    PC.ReceiveLocalizedMessage(class'SmoochMessage', 2, Killer.PlayerReplicationInfo);
                else if ( bSmoochKill )
                    PC.ReceiveLocalizedMessage(class'SmoochMessage', 0, Killer.PlayerReplicationInfo);
                if ( bOverkillKill )
                    PC.ReceiveLocalizedMessage(class'OverkillMessage', -Killed.Pawn.Health, Killer.PlayerReplicationInfo);
                if ( bGibbedKill )
                    PC.ReceiveLocalizedMessage(class'GibbedMessage', 0, Killer.PlayerReplicationInfo);
                if ( bRevengeKill )
                    PC.ReceiveLocalizedMessage(class'RevengeMessage', 0, Killer.PlayerReplicationInfo);
                if ( Headshots >= 2 )
                    PC.ReceiveLocalizedMessage(class'HeadshotCountMessage', Headshots, Killer.PlayerReplicationInfo);
            }
            else if ( bMeasured && (PC == Killed || IsWatching(PC, Killed)) )
            {
                if ( bDistance )
                    PC.ReceiveLocalizedMessage(class'KillDistanceVictimMessage', Meters + 1, Killer.PlayerReplicationInfo);
                if ( bSmoochKill )
                    PC.ReceiveLocalizedMessage(class'SmoochMessage', 1, Killer.PlayerReplicationInfo);
            }
        }
    }

    if ( bAwards && Killer != None && Killer != Killed )
        CheckAwards(Killer, Killed);
    if ( bBombs && Killer != None && Killed != None && Killer != Killed && Killer.Pawn != None
        && Killer.PlayerReplicationInfo != None && Killed.PlayerReplicationInfo != None && IsEnemyKill(Killer, Killed) )
        CheckBomb(Killer);

    if ( Killed != None && Killed.Pawn != None )
        NoteDeath(Killed, Killed.Pawn.Location);

    Super.ScoreKill(Killer, Killed);
}

defaultproperties
{
    UnitsPerMeter=52.500000
    bDistance=True
    bHeadshotCount=True
    bAwards=True
    bHumiliation=True
    bBombs=True
    AwardTypes(0)=Class'XWeapons.DamTypeBioGlob'
    AwardTypes(1)=Class'XWeapons.DamTypeShockBeam'
    AwardTypes(2)=Class'XWeapons.DamTypeMinigunBullet'
    AwardTypes(3)=Class'XWeapons.DamTypeRocket'
    AwardTypes(4)=Class'XWeapons.DamTypeLinkShaft'
    AwardTypes(5)=Class'XWeapons.DamTypeAssaultBullet'
    AwardTypes(6)=Class'XWeapons.DamTypeSniperShot'
    AwardKills=15
    bRocketman=True
    bAirBud=True
    FlakShellRadius=220.000000
    bSmooch=True
    SmoochMeters=1
    bOverkill=True
    OverkillAmount=100
    bGibbed=True
    bNiceCombo=True
    NiceComboSpeed=790
    bRocketboy=True
    RocketboyMeters=50
    bHelpBro=True
    bWorthIt=True
    bOops=True
    bRevenge=True
    RevengeSeconds=15.000000
    RevengeMinSeconds=1.000000
}
