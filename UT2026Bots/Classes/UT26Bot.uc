//==============================================================================
//  UT2026 Bots' bot (UT2026BotsMutator makes it the stock character's
//  controller class): stock, but for what UT2026BotsMutator switches on.
//  - bQuietTeamHits: no "I'm on your team!" at teammates who hit it when
//    friendly fire is off. TeamGame.ReduceDamage has bots yell at any
//    teammate's hit (YellAt), harmless or not.
//  - bHumanDodgeTiming: no dodging until DodgeCooldown after landing from a
//    dodge, as for players (PlayerInput holds their next one for 0.35s). Bots
//    dodge through their pawn directly, so they could dodge again the moment
//    they landed. Covers dodging shots (TryToDuck) and toward where they're
//    going (MayDodgeToMoveTarget); wall dodges, mid-air, start the wait too.
//    Landing from a dodge slows them as it does players, and a strafe jump
//    in that wait keeps that slowed speed, as a player's jump would, instead
//    of leaving at full speed in any direction (TacticalMove.EngageDirection).
//  - bHumanJumps: every strafe jump keeps the bot's speed, as a player's
//    does; see TacticalMove below.
//    Wall dodges (TryWallDodge) follow players' rules too: stock, one dodge
//    per jump, so none after dodging, e.g. into a wall (which TryToDuck
//    plans); with UT2026's multiple wall dodges (bMultiWallDodge),
//    DodgeCooldown after the last dodge.
//  - bRespectUDamage: UDamage counts as doubling its holder's weapon in
//    RelativeStrength, as DamageScaling (a species stat) already does there;
//    stock bots ignore UDamage. Higher strength means a bigger threat when
//    picking an enemy (SquadAI.AssessThreat), less aggression and more
//    retreating (ChooseAttackMode, FightEnemy); a bot's own UDamage the
//    reverse. Squad objectives are settled before any of that, and fights
//    they start pass no strength (FightEnemy(..., 0)).
//  - bDropFailedDodgeUps: a JumpSpot marked bDodgeUp by the mapper promises
//    bots a dodge then double jump up to it (JumpSpot.SuggestMovePreparation
//    launches them) and pathing trusts it untested (SpecialCost, CanMakeJump).
//    Where it can't be made, bots path into it again after every miss. Once
//    bots have missed one DodgeUpMisses times between them without being
//    hurt on the way (a single miss can be a fluke: bumped, a bad angle),
//    its bDodgeUp is cleared for the rest of the match, for every bot:
//    pathing then judges that jump as
//    for any other JumpSpot (double jump, impact jump, translocator, or not
//    at all). Logged, to find the maps that need it.
//  - bMinigunRange: Minigun alt-fire from MinigunAltRange (stock 2000,
//    Minigun.BestMode), and a switch of modes mid-burst when the target
//    crosses it. Stock bots keep whichever mode they started a burst with
//    until they let go. Every shot asks the bot whether to keep firing
//    (WeaponFireAgain), where the mode's corrected; a burst already going
//    switches only MinigunSwitchBand past the line, so a target hovering at
//    it doesn't flip it back and forth. Covers UT2026's Minigun too.
//  - bUnstickHovering: a bot falling but going nowhere (wedged in midair,
//    e.g. after a jump spot goes wrong) waits to land forever: stock bots do
//    nothing else until they land (WaitForLanding). One that's moved less
//    than HoverMoveDist in HoverTime gets a kick, a random push sideways and
//    up as stock's own unstuck jumps (Bot.FindRoamDest), and after
//    MaxHoverKicks kicks without landing, suicides, as stock does when those
//    jumps fail. Real falls always move; standing bots are never falling.
//  - bIgnoreFightAdrenaline: adrenaline pills aren't worth a thing to a bot
//    that's seen its enemy in the last FightTime. Bots size up pickups to
//    fall back to mid-fight (ChooseAttackMode's FindInventoryGoal, with a
//    near-zero bar) or run to when retreating (PickRetreatDestination), and a
//    pill is worth a flat 0.3 there (AdrenalinePickup.BotDesireability, as
//    much as a health vial) whenever the bot isn't at max: with UT2026's 200
//    max and no combos, nearly always. Thrown pills (AdrenalineReward) land
//    right where the fighting is. So for that search, every pill's
//    MaxDesireability, which is all BotDesireability returns, is 0. Running
//    over one still picks it up, and out of fights they count as stock.
//  - bStayInFights: no breaking off a close fight (enemy seen in the last
//    FightTime, within CloseFightDist, and in sight: EnemyVisible, line of
//    sight whichever way the bot faces) for a pickup. That same fallback
//    search turns stock bots around mid-fight for a health pack or ammo,
//    which they then chase with their back to the enemy: a free kill. Out of
//    its sight or farther off, breaking away is safer, so they may. Here the
//    search's pick is turned down unless it's a super item (UDamage, big
//    shields, keg, superweapons: Pickup.IsSuperItem), within NearPickupDist,
//    or on the way to the enemy (nearer than it and within TowardEnemyDot of
//    its direction), so the fight carries on. Not while retreating (already
//    decided on, and a pickup's a better place to run than a random one) or
//    when the bot needs a weapon (NeedWeapon: one worth fighting with, or
//    ammo), as stock.
//  - bFaceEnemyForPickups: a bot that does head off to a pickup mid-fight
//    (state Fallback, Retreating's too, with a pickup its RouteGoal; enemy
//    seen in the last FightTime) keeps facing its enemy and shooting on the
//    way, strafing and backpedalling there. Stock bots pick where to look
//    for each leg of the trip (FaceActor): Godlike ones always face the
//    enemy, the rest often turn to face where they're going, which stops
//    their fire too (FaceMoveTarget, FireWeaponAt: only at what they face).
//    Not with a melee weapon (Shield Gun), as stock.
//  - bUnstickLedges: a bot heading down to a goal below it that stands at
//    the top of a slope too steep to walk (a dodge ramp, a chamfered ledge)
//    can't step onto it, so it scrapes along the edge, sometimes for seconds,
//    until something tips it off. One that's got neither lower nor nearer to
//    its goal in LedgeStuckTime, with nothing in its way and no walkable floor
//    just ahead, gets pushed off toward its goal (WatchLedge). Logged.
//    The other way, a bot walking into a curb a bit taller than it can step
//    up (MaxStepHeight) with its goal beyond can keep walking into it,
//    staring, if its route was judged walkable: hitting a wall on foot only
//    gets a stock reaction for vehicles (Bot.NotifyHitWall), and the walking
//    code just stops it. Taking damage changes its plans, which is why a shot
//    gets it out. One that's got no nearer to its goal in CurbStuckTime,
//    with its collision cylinder blocked ahead but clear when raised within
//    its jump's reach (a double jump if need be), and floor there, jumps up
//    toward its goal (WatchCurb). Logged.
//  - bAimReaction: stock bots aim each shot at where their target is that
//    instant (Bot.AdjustAim), with a random error that's an angle, so up
//    close it hardly misses: they track strafes and reversals perfectly.
//    Here they aim at where they see it: where it was AimDelay ago (0.3s
//    at Novice to 0.125s at Godlike, scaled by ReactionScale), carried on at
//    the velocity it had then for half (Novice) to all (Godlike) of that
//    time. Steady movement is tracked; a change of direction is followed
//    only after the delay. Instant hits and projectiles go through
//    AdjustAim; the Link beam, re-aimed every tick at the target's real
//    position, gets the lag on its side to side (LagBeam), not its up and
//    down.
//  - bSpotReaction: stock bots react to a player the first time a sight
//    check finds them (SeePlayer): enemy picked, plan made, turn and fire.
//    Here only after seeing them for the same reaction time (AimDelay),
//    without losing sight for SightGap: new enemies, switching enemies, and
//    an enemy seen again after losing it (Hunting, StakeOut). Combat states
//    track their current enemy without SeePlayer, so fights carry on as
//    stock. Hearing (HearNoise) and being hit still react at once.
//  - bWarnReaction: instant-hit shots warn their target a fire mode's
//    WarnTargetPct of the time, per shot (Controller.InstantWarnTarget), and
//    stock bots at Adept and up dodge on the spot (Bot.ReceiveWarning): under
//    a fast-firing beam they hop about nonstop. Here a warning is held for
//    the reaction time (AimDelay) and others are dropped meanwhile, then it's
//    handled as stock. Projectile warnings already have their own delay
//    (ReceiveProjectileWarning) and are left alone.
//  - bHearReaction: every shot makes a noise (Instigator.MakeNoise in the
//    fire modes), and a stock bot with no enemy that hears it takes the
//    shooter as its enemy and picks what to do on the spot (Bot.HearNoise),
//    often a random sidestep (FightEnemy's "Try to Duck"): so a shot from
//    behind seems dodged the moment it's fired. Having an enemy also lets the
//    shot's projectile warning, which comes right after, through: stock drops
//    those for a bot with no enemy (Bot.ReceiveProjectileWarning). Here a bot
//    with no enemy holds a heard player for the reaction time (AimDelay),
//    dropping other noises meanwhile, then hears them as stock. A sneak shot's
//    warning finds no enemy and is dropped. Bots with an enemy hear as stock.
//  - bDropDownLifts: a bot at a lift's upper exit, routed down through it
//    (upper exit, LiftCenter, lower exit), waits for the lift to be up there
//    to ride it down (LiftCenter.SuggestMovePreparation, WaitForMover); one
//    that only comes when someone below steps on it keeps it waiting for
//    good. Here, when the lift's floor is below it (more than LedgeDropHeight;
//    a lift at the top is in the way and is ridden as stock), and a fall to
//    its lowest exit is safe, it doesn't wait: it walks on toward the
//    LiftCenter, which moves with the lift, falls into the shaft, and lands
//    on the lift, where stock walks it off to the lower exit once it's in
//    sight (LiftExit.CanBeReachedFromLiftBy). Only when the next stop after
//    the lift is below it, so never on the way up. Logged.
//  - bEarlyDoors: a bot whose route goes through a door (a Door navpoint)
//    that's opening waits for it to finish (Door.SuggestMovePreparation,
//    WaitForMover, then Mover.FinishNotify), however slow it is. Here, while
//    it waits, it goes on as soon as its collision cylinder, standing, fits
//    from where it is to the stop beyond the door, pawns included (WatchDoor).
//    Not for doors that have to be shot open. Logged.
//  - bCarrierAvoidance: a bot carrying a flag (or the bomb) routes around
//    enemies it knows of, where stock takes the cheapest route whoever's on
//    it. It knows an enemy it's seen (its own sight checks, SeePlayer, and
//    CanSee every SightCheckInterval, as some states ignore SeePlayer) or
//    heard (HearNoise), at where it was then, for EnemyMemory seconds, fading.
//    Before each of its route searches (FindBestPathToward) every path node
//    within DangerRadius of one, in sight of it, gets TransientCost, which
//    the search adds once and clears: up to DangerCost, more the nearer and
//    fresher, scaled down to 40% at Novice. Not for routes to a pawn (chasing
//    its enemy) or in vehicles. Mapper-placed return routes (AssaultPaths)
//    are still followed; only the way between them changes.
//  - bHealBeforeDefending: stock defenders never look for health. The defend
//    loop (SquadAI.CheckSquadObjectives) only detours for a weapon or ammo
//    (NeedWeapon) and super pickups, and at its post a bot runs its defense
//    script or camps; health only counts when a bot's searching anyway. Here a
//    defending bot (Squad.IsDefending) below DefendHealHealth, health and
//    shield together, with no enemy seen in DefendHealCalm, first searches
//    for health and shield pickups only (Desireability is 0 for the rest
//    during it, bHealSearch) out to how far HealSearchWeight lets them be
//    worth it, before its squad's orders (AssignSquadResponsibility). Not
//    while carrying a flag, or in CTF while its own flag's away: then
//    chasing it comes first, as stock. A failed search leaves the bot's
//    pickup search for that moment as it was, so stock's still runs.
//  - bIonPainterSky: the Ion Painter is worth nothing to a bot whose target
//    the cannon can't reach. The cannon only fires on a mark with nothing
//    solid between it and the cannon's height straight above
//    (IonCannon.CheckMark), so never indoors. Stock rates it 2.0, above any
//    other weapon, whenever the enemy's in sight and no higher than the bot
//    (Painter.GetAIRating): its check only finds the cannon
//    (Painter.CheckMark), never asks it about the mark. So stock bots pull
//    it out indoors and paint a mark that never takes. Here the cannon's own
//    check (with bFire false: nothing fired) is asked about the mark that
//    rating just picked.
//  - bPushableBots: in team games, a human teammate walking into the bot
//    shoves it aside (WatchPushers). Stock bots only make way for other
//    bots: one bumping a teammate asks that teammate's squad to clear its
//    path (MoveToGoal's CheckPathToGoalAround, SquadAI.ClearPathFor). A
//    player gets nothing of the kind, so a bot standing in a doorway blocks
//    them like a wall.
//  - bShortRangeAR: the Assault Rifle (and subclasses) is rated
//    ARLongRating against an enemy farther than ARLongRange. Stock rates it
//    a flat 0.4 at any range (a second one adds a bonus inside 1500:
//    AssaultRifle.GetAIRating), while the Flak Cannon falls to as little as
//    0.2 past about 1100 and Bio to 0.35 past 1000, so stock bots holding
//    those plink away with the AR at range and switch to Flak as the enemy
//    closes in. Here both win from ARLongRange out (Bio up to its 1500
//    reach); the Shield Gun's 0.1 still loses, so a bot with nothing else
//    keeps shooting. Every other weapon outrates the AR anyway.
//  - bFlakShellBand: Flak shells (alt-fire), FlakShellChance of shots (as
//    stock's own odds for shells up close), at an enemy FlakShellMin to
//    FlakShellMax away, not above the bot (FlakShellAboveZ), as players lob
//    them at range. Stock fires chunks past 750 unless the enemy's well below
//    (FlakCannon.BestMode). Corrected on every shot (WeaponFireAgain), as
//    for the Minigun; outside the band stock's pick stands. Shells top out
//    around 1900 on flat ground at 45 degrees; bots aim them on an arc
//    (AdjustToss).
//  - bFlakVolleyDodge: a Flak chunk being watched counts as the whole volley,
//    FlakVolley times its damage, when deciding whether to dodge it. Every
//    projectile warns its target as it spawns, and the bot watches the one
//    due soonest (Bot.ReceiveProjectileWarning); when it's due, stock dodges
//    anything doing 40 damage or less only if it's headed dead on, within 1.2
//    times the bot's collision height (Bot.DelayedWarning). A chunk does 13,
//    so near misses are ignored, where a rocket (90) is dodged from up to
//    about 230 away. The damage is raised only for that check, then put back.
//    Stock's too-fast cutoff (ReceiveProjectileWarning) is left alone.
//==============================================================================

class UT26Bot extends xBot;

var bool bQuietTeamHits;
var bool bHumanDodgeTiming;
var bool bHumanJumps;
var bool bMultiWallDodge;
var bool bRespectUDamage;
var float DodgeCooldown;
var vector DodgeLandingSpeed;   // velocity scale on landing from a dodge
var bool bDodgeAirborne;    // in the air from a dodge, landing not seen yet
var float DodgeLandTime, LastDodgeTime;
var bool bDropFailedDodgeUps;
var JumpSpot DodgeUpSpot;   // bDodgeUp JumpSpot being jumped for, landing not seen yet
var Pawn DodgeUpPawn;
var int DodgeUpHealth;
var int DodgeUpMisses;              // misses, by any bots, before a dodge-up spot is dropped
var array<JumpSpot> MissedSpots;    // dodge-up spots this bot has missed, and how often
var array<int> MissCounts;
var bool bMinigunRange;
var float MinigunAltRange;
var float MinigunSwitchBand;
var bool bUnstickHovering;
var float HoverTime, HoverMoveDist;
var int MaxHoverKicks;
var vector HoverLoc;        // where the current hover check started, and when
var float HoverStartTime;
var int HoverKicks;         // kicks since last on the ground
var bool bIgnoreFightAdrenaline;
var float FightTime;        // seconds since last seeing its enemy that count as fighting
var bool bStayInFights;
var float CloseFightDist;   // enemy nearer than this: a close fight
var bool bFaceEnemyForPickups;
var float NearPickupDist;   // pickups this near are still fair game
var float TowardEnemyDot;   // cosine of how far off the enemy's direction a pickup on the way can be
var bool bRetreatSearch;    // in PickRetreatDestination
var bool bUnstickLedges;
var float LedgeDropHeight;  // goal at least this far below counts as a drop
var float LedgeStuckTime;   // this long without getting lower or nearer is stuck
var float LedgeProgress;    // nearer by this much counts as getting somewhere
var float LedgePushZ;       // upward speed of the push off, to clear the lip
var float LedgeCheckTime, LedgeCheckDist, LedgeCheckZ;
var Actor LedgeGoal;
var float CurbStuckTime;    // this long without getting nearer, against a curb, is stuck
var float CurbProgress;     // nearer by this much counts as getting somewhere
var float CurbCheckTime, CurbCheckDist;
var float CurbProbe;        // how far ahead the cylinder's checked for a curb, and clear of it
var float CurbRiseStep;     // the raises tried to clear one go up in these
var Actor CurbGoal;
var bool bAimReaction;
var float ReactionScale;        // the mutator's reaction time %, as a multiplier
var float BaseReaction, ReactionPerSkill, MinReaction;  // seconds: base - per skill, at least min
var float BasePredict, PredictPerSkill;                 // how much of the seen velocity is carried forward
struct AimSample
{
    var float Time;
    var vector Loc, Vel;
};
var array<AimSample> AimHistory;    // the enemy's recent positions, oldest first
var Pawn AimHistoryPawn;
var int BeamLag;            // yaw added to the Link beam's aim error last tick (LagBeam)
var bool bSpotReaction;
struct Sighting
{
    var Pawn P;
    var float First, Last;  // when this stretch of seeing it began, and the latest sight
};
var array<Sighting> Sightings;
var float SightGap;     // unseen this long and a sighting starts over
var bool bWarnReaction;
var Pawn WarnShooter;   // instant-hit warning being held, its shot's direction, and when it's due
var vector WarnDir;
var float WarnDue;
var bool bWarnRelease;  // passing a held warning on (ReleaseWarning)
var bool bHearReaction;
var Pawn HeardPawn;     // heard player being held, how loud, and when it's due
var float HeardLoudness;
var float HeardDue;
var bool bHearRelease;  // passing a held noise on (ReleaseNoise)
var bool bDropDownLifts;
var bool bEarlyDoors;
var bool bCarrierAvoidance;
struct KnownEnemy
{
    var Pawn P;
    var vector Loc;     // where it was seen or heard last, and when
    var float Time;
};
var array<KnownEnemy> KnownEnemies;
var float EnemyMemory;          // seconds a sighting is remembered
var float SightCheckInterval;
var float NextSightCheck;
var float DangerRadius;         // path nodes this near a known enemy, in its sight, cost more
var float DangerCost;           // the most added to one node by one enemy, at Godlike
var array<NavigationPoint> DangerNodes;     // nodes given TransientCost, to clear
var bool bHealBeforeDefending;
var int DefendHealHealth;       // health and shield together under this: go heal
var float DefendHealCalm;       // no enemy seen for this long
var float HealSearchWeight;     // the search's bar: higher keeps it closer
var bool bHealSearch;           // in the heal search: only health and shields count
var bool bIonPainterSky;
var bool bPushableBots;
var bool bShortRangeAR;
var float ARLongRange;      // enemy farther than this: the Assault Rifle's rated ARLongRating
var float ARLongRating;     // above the Shield Gun's 0.1 there, below the Flak Cannon's 0.2 floor
var bool bFlakShellBand;
var float FlakShellMin, FlakShellMax;   // enemy distances Flak shells are lobbed at
var float FlakShellAboveZ;  // an enemy higher than this above the bot gets chunks, as stock
var float FlakShellChance;  // share of shots in the band that are shells (stock's own up close: 0.65)
var bool bFlakVolleyDodge;
var float FlakVolley;       // chunks a watched one counts as when deciding to dodge it (Flak primary fires 9)
var float PushSpeed;        // how fast a teammate walking into the bot shoves it aside
var float PushTouchSlack;   // a gap this small between the two still counts as touching
var float PushFacingDot;    // the player's input within this cosine of the bot is walking into it
var float PushAheadScale;   // how much of the shove is along the player's way, against sideways's 1

// Weapon ratings, for picking what to hold (Weapon.RateSelf): the Ion
// Painter's only when its cannon can hit the mark it would paint
// (bIonPainterSky); the Assault Rifle's low at range (bShortRangeAR)
simulated function float RateWeapon(Weapon W)
{
    local float Rating;

    // stock's own "no" is 0, plus Bot.RateWeapon's up to 0.05 of randomness
    Rating = Super.RateWeapon(W);
    if ( bIonPainterSky && Rating > 0.05 && Painter(W) != None && !IonCannonCanReach(Painter(W)) )
        return 0;
    if ( bShortRangeAR && AssaultRifle(W) != None && Enemy != None && Pawn != None
        && VSize(Enemy.Location - Pawn.Location) > ARLongRange )
        return FMin(Rating, ARLongRating + FRand() * 0.05);
    return Rating;
}

// Painter.GetAIRating, just called, left the mark it would paint in MarkLocation
function bool IonCannonCanReach(Painter P)
{
    local IonCannon Cannon;

    if ( Pawn == None )
        return false;
    Cannon = P.CheckMark(P.MarkLocation, false);
    return ( Cannon != None && Cannon.CheckMark(Pawn, P.MarkLocation, false) );
}

function bool InFight()
{
    return ( Enemy != None && Pawn != None && Level.TimeSeconds - LastSeenTime < FightTime );
}

// a hurt defender heals up before its squad's orders (bHealBeforeDefending)
function bool AssignSquadResponsibility()
{
    if ( LastAttractCheck != Level.TimeSeconds && ShouldHealFirst() && FindHealGoal() )
    {
        LastAttractCheck = Level.TimeSeconds;
        GoalString = "Heal up before defending";
        SetAttractionState();
        return true;
    }
    return Super.AssignSquadResponsibility();
}

function bool ShouldHealFirst()
{
    local CTFSquadAI CTFSquad;

    if ( !bHealBeforeDefending || Pawn == None || Vehicle(Pawn) != None || !Pawn.bCanPickupInventory
        || Squad == None || !Squad.IsDefending(self) )
        return false;
    if ( Pawn.Health + Pawn.ShieldStrength >= DefendHealHealth )
        return false;
    if ( Enemy != None && Level.TimeSeconds - LastSeenTime < DefendHealCalm )
        return false;
    if ( PlayerReplicationInfo == None || PlayerReplicationInfo.HasFlag != None )
        return false;
    CTFSquad = CTFSquadAI(Squad);
    if ( CTFSquad != None && CTFSquad.FriendlyFlag != None && !CTFSquad.FriendlyFlag.bHome )
        return false;
    return true;
}

// the pickup search, for health and shields only; a miss puts the search's
// bookkeeping back so the squad's own search can still run this moment
function bool FindHealGoal()
{
    local float OldTime, OldWeight;
    local bool bFound;

    OldTime = LastSearchTime;
    OldWeight = LastSearchWeight;
    bHealSearch = true;
    bFound = FindInventoryGoal(HealSearchWeight);
    bHealSearch = false;
    if ( !bFound )
    {
        LastSearchTime = OldTime;
        LastSearchWeight = OldWeight;
    }
    return bFound;
}

event float Desireability(Pickup P)
{
    if ( bHealSearch && TournamentHealth(P) == None && ShieldPickup(P) == None )
        return 0;
    return Super.Desireability(P);
}

// The pickup search: without adrenaline pills while fighting, and turned down
// in a close fight unless it's worth it (PickupWorthBreakingOff)
function bool FindInventoryGoal(float BestWeight)
{
    local AdrenalinePickup A;
    local array<AdrenalinePickup> Pills;
    local array<float> Desire;
    local Actor OldMoveTarget, OldRouteGoal;
    local bool bFound;
    local int i;

    if ( bIgnoreFightAdrenaline && InFight() )
    {
        foreach DynamicActors(class'AdrenalinePickup', A)
        {
            if ( A.MaxDesireability > 0 )
            {
                i = Pills.Length;
                Pills[i] = A;
                Desire[i] = A.MaxDesireability;
                A.MaxDesireability = 0;
            }
        }
    }
    OldMoveTarget = MoveTarget;
    OldRouteGoal = RouteGoal;
    bFound = Super.FindInventoryGoal(BestWeight);
    for ( i = 0; i < Pills.Length; i++ )
        if ( Pills[i] != None )
            Pills[i].MaxDesireability = Desire[i];

    if ( bFound && bStayInFights && !bRetreatSearch && InFight()
        && VSize(Enemy.Location - Pawn.Location) < CloseFightDist && EnemyVisible()
        && !NeedWeapon() && !PickupWorthBreakingOff() )
    {
        MoveTarget = OldMoveTarget;
        RouteGoal = OldRouteGoal;
        return false;
    }
    return bFound;
}

// Whether the pickup search's pick (RouteGoal) is worth leaving a fight for
function bool PickupWorthBreakingOff()
{
    local Actor Goal;
    local vector ToGoal, ToEnemy;

    Goal = RouteGoal;
    if ( InventorySpot(Goal) != None && InventorySpot(Goal).markedItem != None )
        Goal = InventorySpot(Goal).markedItem;
    if ( Goal == None )
        return true;
    if ( Pickup(Goal) != None && Pickup(Goal).IsSuperItem() )
        return true;
    ToGoal = Goal.Location - Pawn.Location;
    if ( VSize(ToGoal) <= NearPickupDist )
        return true;
    ToEnemy = Enemy.Location - Pawn.Location;
    return ( VSize(ToGoal) < VSize(ToEnemy) && (Normal(ToGoal) dot Normal(ToEnemy)) >= TowardEnemyDot );
}

// Which way to look on this leg of a move: the enemy, on the way to a pickup
// mid-fight (bFaceEnemyForPickups); otherwise as stock. Checked before stock,
// whose turning away to face the way it's going (FaceMoveTarget) also stops
// the bot firing.
function Actor FaceActor(float StrafingModifier)
{
    if ( FaceEnemyForPickup() )
    {
        bTranslocatorHop = false;
        bRecommendFastMove = false;
        return Enemy;
    }
    return Super.FaceActor(StrafingModifier);
}

function bool FaceEnemyForPickup()
{
    if ( !bFaceEnemyForPickups || !InFight() || Vehicle(Pawn) != None || !Pawn.bCanStrafe
        || Pawn.Weapon == None || Pawn.Weapon.bMeleeWeapon || !IsInState('Fallback') )
        return false;
    return ( InventorySpot(RouteGoal) != None || Pickup(RouteGoal) != None );
}

function bool PickRetreatDestination()
{
    local bool bResult;

    bRetreatSearch = true;
    bResult = Super.PickRetreatDestination();
    bRetreatSearch = false;
    return bResult;
}

function YellAt(Pawn Moron)
{
    if ( bQuietTeamHits && TeamGame(Level.Game) != None && TeamGame(Level.Game).FriendlyFireScale <= 0 )
        return;
    Super.YellAt(Moron);
}

// Landing from a dodge, watched for here: NotifyLanded has its own versions
// in some states. Landing on the floor cuts sideways speed to 10%, as for
// players (UnrealPlayer.PlayerWalking.NotifyLanded).
function Tick(float DeltaTime)
{
    Super.Tick(DeltaTime);
    CheckDodgeLanding();
    if ( bDropFailedDodgeUps )
        WatchDodgeUp();
    if ( bUnstickHovering )
        WatchHover();
    if ( bUnstickLedges )
    {
        WatchLedge();
        WatchCurb();
    }
    if ( bAimReaction )
    {
        RecordAim();
        LagBeam();
    }
    if ( WarnShooter != None && Level.TimeSeconds >= WarnDue )
        ReleaseWarning();
    if ( HeardPawn != None && Level.TimeSeconds >= HeardDue )
        ReleaseNoise();
    if ( bEarlyDoors && PendingMover != None && bPreparingMove )
        WatchDoor();
    if ( bCarrierAvoidance )
        WatchEnemies();
    if ( bPushableBots )
        WatchPushers();
}

// A human teammate walking into the bot shoves it aside (bPushableBots): up to
// PushSpeed, sideways off the player's way to whichever side the bot's already
// on, and a little ahead of them so the player doesn't catch it straight away.
// Every tick they're in contact, so walking into the bot keeps it moving and
// stopping lets it go. Its own movement carries on, steering back afterwards.
function WatchPushers()
{
    local Controller C;
    local Pawn P;
    local vector ToBot, PushDir, Side;
    local float Along;

    if ( Pawn == None || Pawn.Physics != PHYS_Walking || Vehicle(Pawn) != None || !Level.Game.bTeamGame )
        return;

    for ( C = Level.ControllerList; C != None; C = C.NextController )
    {
        P = C.Pawn;
        if ( PlayerController(C) == None || P == None || Vehicle(P) != None || !SameTeamAs(C) )
            continue;

        // touching: side by side, and their collision cylinders' heights overlap
        ToBot = Pawn.Location - P.Location;
        if ( Abs(ToBot.Z) > Pawn.CollisionHeight + P.CollisionHeight )
            continue;
        ToBot.Z = 0;
        if ( VSize(ToBot) > Pawn.CollisionRadius + P.CollisionRadius + PushTouchSlack )
            continue;

        // walking into it: the player's input (Acceleration) points at the bot
        PushDir = P.Acceleration;
        PushDir.Z = 0;
        if ( PushDir == vect(0,0,0) )
            continue;
        PushDir = Normal(PushDir);
        ToBot = Normal(ToBot);
        if ( (PushDir Dot ToBot) < PushFacingDot )
            continue;

        Side.X = -PushDir.Y;
        Side.Y = PushDir.X;
        if ( (Side Dot ToBot) < 0 )
            Side *= -1;
        PushDir = Normal(Side + PushAheadScale * PushDir);

        Along = Pawn.Velocity Dot PushDir;
        if ( Along < PushSpeed )
            Pawn.Velocity += (PushSpeed - Along) * PushDir;
        return;
    }
}

// Seconds behind the enemy's real position that the bot sees it: shorter
// with skill and the character's own ReactionTime, scaled by the setting
function float AimDelay()
{
    return FMax(MinReaction, BaseReaction - ReactionPerSkill * (Skill + ReactionTime)) * ReactionScale;
}

// the enemy's position and velocity each tick, for as long back as AimDelay
// (and one sample past it), started over when the enemy changes
function RecordAim()
{
    local int i;
    local float Keep;

    if ( Pawn == None || Enemy == None )
    {
        AimHistory.Length = 0;
        AimHistoryPawn = None;
        return;
    }
    if ( Enemy != AimHistoryPawn )
    {
        AimHistory.Length = 0;
        AimHistoryPawn = Enemy;
    }
    i = AimHistory.Length;
    AimHistory.Length = i + 1;
    AimHistory[i].Time = Level.TimeSeconds;
    AimHistory[i].Loc = Enemy.Location;
    AimHistory[i].Vel = Enemy.Velocity;

    Keep = AimDelay();
    while ( AimHistory.Length > 2 && Level.TimeSeconds - AimHistory[1].Time >= Keep )
        AimHistory.Remove(0, 1);
}

// Where the bot thinks the enemy is: where it was AimDelay ago, carried on
// at the velocity it had then for part of that time (all of it at Godlike).
// A target moving steadily is tracked; one that changes direction is
// followed only after the delay, overshooting meanwhile.
function vector PerceivedLocation()
{
    local int i;
    local float Seen;

    Seen = Level.TimeSeconds - AimDelay();
    i = AimHistory.Length - 1;
    while ( i > 0 && AimHistory[i].Time > Seen )
        i--;
    return AimHistory[i].Loc + FClamp(BasePredict + PredictPerSkill * Skill, 0, 1)
        * (Level.TimeSeconds - AimHistory[i].Time) * AimHistory[i].Vel;
}

// Whether the bot has seen P for a reaction time (AimDelay) without losing
// sight of it for SightGap: only then does it react. Sight checks
// (SeePlayer) come every few tenths of a second while it's in view. The
// current enemy, seen within SightGap, needs no new reaction.
function bool Noticed(Pawn P)
{
    local int i;
    local float Now;

    Now = Level.TimeSeconds;
    if ( P == Enemy && Now - LastSeenTime < SightGap )
        return true;

    for ( i = Sightings.Length - 1; i >= 0; i-- )
        if ( Sightings[i].P == None || Now - Sightings[i].Last > SightGap )
            Sightings.Remove(i, 1);
    for ( i = 0; i < Sightings.Length; i++ )
        if ( Sightings[i].P == P )
            break;
    if ( i == Sightings.Length )
    {
        Sightings.Length = i + 1;
        Sightings[i].P = P;
        Sightings[i].First = Now;
    }
    Sightings[i].Last = Now;
    return ( Now - Sightings[i].First >= AimDelay() );
}

// Stock takes a seen player as its enemy, decides what to do about them, and
// turns and fires, on the first sight check that finds them (Bot.SeePlayer).
// Here a sighting counts only once it's lasted a reaction time, so a quick
// peek goes unnoticed and a bot surprised round a corner hesitates. Hunting
// and StakeOut, which handle sighting their own enemy again, likewise.
event SeePlayer(Pawn SeenPlayer)
{
    if ( bCarrierAvoidance )
        NoteEnemy(SeenPlayer);
    if ( !bSpotReaction || Noticed(SeenPlayer) )
        Super.SeePlayer(SeenPlayer);
}

state Hunting
{
    function SeePlayer(Pawn SeenPlayer)
    {
        if ( bCarrierAvoidance )
            NoteEnemy(SeenPlayer);
        if ( !bSpotReaction || Noticed(SeenPlayer) )
            Super.SeePlayer(SeenPlayer);
    }
}

state StakeOut
{
    event SeePlayer(Pawn SeenPlayer)
    {
        if ( bCarrierAvoidance )
            NoteEnemy(SeenPlayer);
        if ( !bSpotReaction || Noticed(SeenPlayer) )
            Super.SeePlayer(SeenPlayer);
    }
}

// Stock takes whoever made a heard noise as its enemy and decides what to do
// about them on the spot (Bot.HearNoise). Here a bot with no enemy holds the
// noise's maker for a reaction time, one at a time, then hears them as stock
// (ReleaseNoise); noises meanwhile are dropped. Teammates' noises, which stock
// ignores, go straight through so they can't hold up an enemy's.
function HearNoise(float Loudness, Actor NoiseMaker)
{
    local Pawn Maker;

    if ( NoiseMaker != None )
    {
        Maker = Pawn(NoiseMaker);
        if ( Maker == None )
            Maker = NoiseMaker.Instigator;
    }
    if ( bCarrierAvoidance && Maker != None && !bHearRelease )
        NoteEnemy(Maker);
    if ( !bHearReaction || bHearRelease || Enemy != None || Maker == None || (Maker.Controller != None && SameTeamAs(Maker.Controller)) )
    {
        Super.HearNoise(Loudness, NoiseMaker);
        return;
    }
    if ( HeardPawn != None )
        return;
    HeardPawn = Maker;
    HeardLoudness = Loudness;
    HeardDue = Level.TimeSeconds + AimDelay();
}

// a held noise's reaction time is up: heard as stock (the pawn's its own
// Instigator, which Bot.HearNoise takes the enemy from), if its maker's still
// alive. States that ignore noises drop it here too.
function ReleaseNoise()
{
    local Pawn Maker;

    Maker = HeardPawn;
    HeardPawn = None;
    if ( Pawn == None || Maker.bDeleteMe || Maker.Health <= 0 )
        return;
    bHearRelease = true;
    HearNoise(HeardLoudness, Maker);
    bHearRelease = false;
}

// An enemy seen or heard: where it is now, remembered for EnemyMemory
function NoteEnemy(Pawn P)
{
    local int i;

    if ( P == None || P.Health <= 0 || P == Pawn || P.Controller == None || SameTeamAs(P.Controller) )
        return;
    for ( i = 0; i < KnownEnemies.Length; i++ )
        if ( KnownEnemies[i].P == P )
            break;
    if ( i == KnownEnemies.Length )
    {
        KnownEnemies.Length = i + 1;
        KnownEnemies[i].P = P;
    }
    KnownEnemies[i].Loc = P.Location;
    KnownEnemies[i].Time = Level.TimeSeconds;
}

// Every SightCheckInterval, enemies in its view (CanSee: sight radius,
// peripheral vision, a clear line), as combat states ignore SeePlayer; and
// forgetting the dead and the long unseen. Team games only.
function WatchEnemies()
{
    local Controller C;
    local int i;

    if ( Level.TimeSeconds < NextSightCheck || Pawn == None || !Level.Game.bTeamGame )
        return;
    NextSightCheck = Level.TimeSeconds + SightCheckInterval;

    for ( i = KnownEnemies.Length - 1; i >= 0; i-- )
        if ( KnownEnemies[i].P == None || KnownEnemies[i].P.Health <= 0
            || Level.TimeSeconds - KnownEnemies[i].Time > EnemyMemory )
            KnownEnemies.Remove(i, 1);

    for ( C = Level.ControllerList; C != None; C = C.NextController )
        if ( C != self && C.Pawn != None && C.Pawn.Health > 0 && !SameTeamAs(C) && CanSee(C.Pawn) )
            NoteEnemy(C.Pawn);
}

// A carrier's route searches go around the enemies it knows of (AddDangerCosts)
function bool FindBestPathToward(Actor A, bool bCheckedReach, bool bAllowDetour)
{
    local bool bResult;

    if ( !bCarrierAvoidance || Pawn == None || Vehicle(Pawn) != None || Pawn(A) != None
        || PlayerReplicationInfo == None || PlayerReplicationInfo.HasFlag == None )
        return Super.FindBestPathToward(A, bCheckedReach, bAllowDetour);

    AddDangerCosts();
    bResult = Super.FindBestPathToward(A, bCheckedReach, bAllowDetour);
    ClearDangerCosts();
    return bResult;
}

// TransientCost on path nodes within DangerRadius of a known enemy's last
// position, and in sight of it: more the nearer (half at the edge) and the
// fresher, and the higher the bot's skill
function AddDangerCosts()
{
    local NavigationPoint N;
    local float Scale, Cost, Dist, Fresh;
    local int i;

    DangerNodes.Length = 0;
    for ( i = KnownEnemies.Length - 1; i >= 0; i-- )
        if ( KnownEnemies[i].P == None || KnownEnemies[i].P.Health <= 0
            || Level.TimeSeconds - KnownEnemies[i].Time > EnemyMemory )
            KnownEnemies.Remove(i, 1);
    if ( KnownEnemies.Length == 0 )
        return;

    Scale = DangerCost * FClamp(0.4 + 0.6 * Skill / 7.0, 0.4, 1.0);
    for ( N = Level.NavigationPointList; N != None; N = N.NextNavigationPoint )
    {
        Cost = 0;
        for ( i = 0; i < KnownEnemies.Length; i++ )
        {
            Dist = VSize(N.Location - KnownEnemies[i].Loc);
            if ( Dist >= DangerRadius || !FastTrace(N.Location, KnownEnemies[i].Loc) )
                continue;
            Fresh = 1 - (Level.TimeSeconds - KnownEnemies[i].Time) / EnemyMemory;
            Cost += Scale * Fresh * (1 - 0.5 * Dist / DangerRadius);
        }
        if ( Cost >= 1 )
        {
            N.TransientCost += int(Cost);
            DangerNodes[DangerNodes.Length] = N;
        }
    }
}

// The search clears what it used, but none runs when the goal's in reach:
// cleared here either way, so the next search (anyone's) doesn't pick it up
function ClearDangerCosts()
{
    local int i;

    for ( i = 0; i < DangerNodes.Length; i++ )
        if ( DangerNodes[i] != None )
            DangerNodes[i].TransientCost = 0;
    DangerNodes.Length = 0;
}

// Instant-hit warnings (projSpeed -1) held for a reaction time, one at a time;
// the ones that come in meanwhile are dropped. Vehicles' run-over warnings
// (projSpeed above 0) go through at once, as do held ones being passed on.
// States that ignore warnings drop them as they come in and as they're passed on.
function ReceiveWarning(Pawn shooter, float projSpeed, vector FireDir)
{
    if ( !bWarnReaction || bWarnRelease || projSpeed > 0 )
    {
        Super.ReceiveWarning(shooter, projSpeed, FireDir);
        return;
    }
    if ( WarnShooter != None || shooter == None )
        return;
    WarnShooter = shooter;
    WarnDir = FireDir;
    WarnDue = Level.TimeSeconds + AimDelay();
}

// a held warning's reaction time is up: handled as stock, if the shooter's
// still alive to be dodged
function ReleaseWarning()
{
    local Pawn Shooter;

    Shooter = WarnShooter;
    WarnShooter = None;
    if ( Pawn == None || Shooter.bDeleteMe || Shooter.Health <= 0 )
        return;
    bWarnRelease = true;
    ReceiveWarning(Shooter, -1, WarnDir);
    bWarnRelease = false;
}

// Stock aims at the target's position this instant (Bot.AdjustAim), so up
// close its random error barely matters. This turns its aim by the angle
// between that position and the perceived one, keeping stock's error, leads,
// and head or feet picks on top.
function rotator AdjustAim(FireProperties FiredAmmunition, vector projStart, int aimerror)
{
    local rotator Aim, Lag;

    Aim = Super.AdjustAim(FiredAmmunition, projStart, aimerror);
    if ( !bAimReaction || Pawn == None || Target == None || Target != AimHistoryPawn || AimHistory.Length == 0
        || FiringBeam() != None )   // the beam's lag is LagBeam's
        return Aim;

    Lag = Normalize(rotator(PerceivedLocation() - projStart) - rotator(Target.Location - projStart));
    Lag.Roll = 0;
    return Aim + Lag;
}

// the Link beam this bot is firing, if any
function LinkFire FiringBeam()
{
    local LinkFire F;

    if ( Pawn == None || Pawn.Weapon == None )
        return None;
    F = LinkFire(Pawn.Weapon.GetFireMode(1));
    if ( F != None && F.bIsFiring )
        return F;
    return None;
}

// A bot's Link beam is re-aimed every tick (LinkFire.ModeTick), not through a
// shot's AdjustAim: its pitch at the target's real position, and its yaw at
// the bot's facing, which turns toward the target's real position, plus a
// wandering error (CurrentAimError, kept within 2048 of the facing) that
// heads for AdjustAim picks. So the reaction lag goes onto that error here:
// the yaw between the perceived and real positions, last tick's taken back
// off first, kept within the error's bounds. The picks themselves get none
// (AdjustAim), or it'd count twice. Pitch is left stock.
function LagBeam()
{
    local LinkFire F;
    local vector Start;
    local int Wander, Lag;

    F = FiringBeam();
    if ( F == None || F.bInitAimError )     // not firing, or not yet aimed: no error to shift
    {
        BeamLag = 0;
        return;
    }
    if ( F.LockedPawn != None )             // linked to a teammate: aimed at them, error untouched
        return;

    Wander = Clamp(((F.CurrentAimError.Yaw - BeamLag + 32768) & 65535) - 32768, -2048, 2048);
    Lag = 0;
    if ( Target != None && Target == AimHistoryPawn && AimHistory.Length > 0 )
    {
        Start = Pawn.Location + Pawn.EyePosition();
        Lag = Normalize(rotator(PerceivedLocation() - Start) - rotator(Target.Location - Start)).Yaw;
        Lag = Clamp(Lag, -2048 - Wander, 2048 - Wander);
    }
    F.CurrentAimError.Yaw = Wander + Lag;
    BeamLag = Lag;
}

// A bot walking toward a goal well below it that, for LedgeStuckTime, gets
// neither lower nor nearer to it, with a drop ahead (PushOffLedge), is pushed
// off. Not when it's holding itself back from ledges (bCanJump off, or
// bAvoidLedges: resting, strafing, some MayFalls) or standing still.
function WatchLedge()
{
    local vector ToGoal;
    local float Dist;

    if ( Pawn == None || Vehicle(Pawn) != None || Pawn.Physics != PHYS_Walking
        || !Pawn.bCanJump || Pawn.bAvoidLedges || Pawn.Acceleration == vect(0,0,0) )
    {
        LedgeCheckTime = 0;
        return;
    }
    if ( MoveTarget != None )
        ToGoal = MoveTarget.Location - Pawn.Location;
    else
        ToGoal = Destination - Pawn.Location;
    if ( -ToGoal.Z < LedgeDropHeight )
    {
        LedgeCheckTime = 0;
        return;
    }
    ToGoal.Z = 0;
    Dist = VSize(ToGoal);

    // a fresh check, or getting somewhere: start the clock again
    if ( LedgeCheckTime == 0 || LedgeCheckDist - Dist >= LedgeProgress
        || LedgeCheckZ - Pawn.Location.Z >= LedgeProgress )
    {
        LedgeCheckTime = Level.TimeSeconds;
        LedgeCheckDist = Dist;
        LedgeCheckZ = Pawn.Location.Z;
        LedgeGoal = MoveTarget;
        return;
    }
    // a new goal: measure nearness from here, but keep the clock
    if ( MoveTarget != LedgeGoal )
    {
        LedgeGoal = MoveTarget;
        LedgeCheckDist = Dist;
    }
    if ( Level.TimeSeconds - LedgeCheckTime < LedgeStuckTime )
        return;

    PushOffLedge(Normal(ToGoal));
    LedgeCheckTime = 0;
}

// Off the edge toward Dir, if it's a drop: nothing in the way above step
// height, and no walkable floor just past the bot's edge (none within a step
// down, or only a slope too steep to walk). A walking pawn at the top of such
// a slope (dodge ramps, chamfered ledges) can't step onto it, so it scrapes
// along the edge instead (Pawn.physWalking).
function PushOffLedge(vector Dir)
{
    local vector Start, End, HitLocation, HitNormal;
    local Actor HitActor;
    local float Bottom;

    Bottom = Pawn.Location.Z - Pawn.CollisionHeight;
    Start = Pawn.Location;
    Start.Z = Bottom + Pawn.MaxStepHeight + 8;
    End = Start + (Pawn.CollisionRadius + 32) * Dir;
    if ( !FastTrace(End, Start) )
        return;

    Start = Pawn.Location + (Pawn.CollisionRadius + 16) * Dir;
    End = Start;
    End.Z = Bottom - Pawn.MaxStepHeight - 8;
    HitActor = Trace(HitLocation, HitNormal, End, Start, false);
    if ( HitActor != None && HitNormal.Z >= 0.7 )
        return;

    log("UT2026Bots:"@GetHumanReadableName()@"stuck at a ledge at"@Pawn.Location$", pushed off");
    Pawn.Velocity = Pawn.GroundSpeed * Dir;
    Pawn.Velocity.Z = LedgePushZ;
    Pawn.SetPhysics(PHYS_Falling);
}

// A bot walking (or meaning to: MoveToward running) toward a goal that, for
// CurbStuckTime, gets no nearer to it, with a curb ahead it can jump up
// (JumpCurb), jumps it. As WatchLedge, not when it's holding back from
// ledges, and not when it's already at its goal.
function WatchCurb()
{
    local vector ToGoal;
    local float Dist;

    if ( Pawn == None || Vehicle(Pawn) != None || Pawn.Physics != PHYS_Walking
        || !Pawn.bCanJump || Pawn.bAvoidLedges
        || (Pawn.Acceleration == vect(0,0,0) && !InLatentExecution(LATENT_MOVETOWARD)) )
    {
        CurbCheckTime = 0;
        return;
    }
    if ( MoveTarget != None )
        ToGoal = MoveTarget.Location - Pawn.Location;
    else
        ToGoal = Destination - Pawn.Location;
    ToGoal.Z = 0;
    Dist = VSize(ToGoal);
    if ( Dist <= Pawn.CollisionRadius )
    {
        CurbCheckTime = 0;
        return;
    }

    // a fresh check, a new goal, or getting somewhere: start the clock again
    if ( CurbCheckTime == 0 || MoveTarget != CurbGoal || CurbCheckDist - Dist >= CurbProgress )
    {
        CurbCheckTime = Level.TimeSeconds;
        CurbCheckDist = Dist;
        CurbGoal = MoveTarget;
        return;
    }
    if ( Level.TimeSeconds - CurbCheckTime < CurbStuckTime )
        return;

    JumpCurb(ToGoal / Dist);
    CurbCheckTime = 0;
}

// Up the curb toward Dir, if there's one it can make. Traced with its own
// collision cylinder, as the walking code moves it, so a lip, a bevel or an
// edge at an angle that a thin line would miss still counts: the cylinder
// can't move ahead, but raised by some height within its best jump's (a double
// jump's, if it has one), with room overhead, it can, and there's walkable
// floor below it there that isn't a drop. A double jump only when one won't do.
function JumpCurb(vector Dir)
{
    local vector Extent, Up, Ahead, Floor, HitLocation, HitNormal;
    local Actor HitActor;
    local float Gravity, Reach, MaxReach, Rise;
    local bool bDouble;

    Extent.X = Pawn.CollisionRadius;
    Extent.Y = Pawn.CollisionRadius;
    Extent.Z = Pawn.CollisionHeight;

    // something in its way
    if ( Trace(HitLocation, HitNormal, Pawn.Location + CurbProbe * Dir, Pawn.Location, false, Extent) == None )
        return;

    // how high its jumps get it: up at JumpZ, the double jump's second push
    // (xPawn.DoDoubleJump) at JumpZ + MultiJumpBoost from the first's apex
    Gravity = FMax(1, -Pawn.PhysicsVolume.Gravity.Z);
    Reach = Square(Pawn.JumpZ) / (2 * Gravity);
    MaxReach = Reach;
    if ( Pawn.bCanDoubleJump && xPawn(Pawn) != None )
        MaxReach += Square(Pawn.JumpZ + xPawn(Pawn).MultiJumpBoost) / (2 * Gravity);

    // the lowest raise, in CurbRiseStep steps, that clears it
    for ( Rise = CurbRiseStep; Rise <= MaxReach; Rise += CurbRiseStep )
    {
        Up = Pawn.Location + Rise * vect(0,0,1);
        if ( Trace(HitLocation, HitNormal, Up, Pawn.Location, false, Extent) != None )
            return;
        Ahead = Up + CurbProbe * Dir;
        if ( Trace(HitLocation, HitNormal, Ahead, Up, false, Extent) == None )
            break;
    }
    if ( Rise > MaxReach )
        return;

    // walkable floor under it there, no lower than a step down from where it is
    Floor = Ahead - (Rise + Pawn.MaxStepHeight + 8) * vect(0,0,1);
    HitActor = Trace(HitLocation, HitNormal, Floor, Ahead, false, Extent);
    if ( HitActor == None || HitNormal.Z < 0.7 )
        return;
    // a little to spare
    Rise += 8;
    bDouble = ( Rise > Reach );
    log("UT2026Bots:"@GetHumanReadableName()@"stuck at a curb at"@Pawn.Location$", jumped"$Eval(bDouble, " (double)", ""));
    Pawn.Velocity = Pawn.GroundSpeed * Dir;
    if ( !Pawn.DoJump(false) )
        return;
    if ( bDouble )
    {
        bNotifyApex = true;
        bPendingDoubleJump = true;
    }
}
function WatchHover()
{
    local vector Kick;

    if ( Pawn == None || Vehicle(Pawn) != None || Pawn.Physics != PHYS_Falling )
    {
        HoverStartTime = 0;
        HoverKicks = 0;
        return;
    }

    // a fresh check: just left the ground, or moved enough since the last one
    if ( HoverStartTime == 0 || VSize(Pawn.Location - HoverLoc) > HoverMoveDist )
    {
        HoverLoc = Pawn.Location;
        HoverStartTime = Level.TimeSeconds;
        return;
    }
    if ( Level.TimeSeconds - HoverStartTime < HoverTime )
        return;

    if ( ++HoverKicks > MaxHoverKicks )
    {
        log("UT2026Bots:"@GetHumanReadableName()@"stuck in midair at"@Pawn.Location$", suicided");
        Pawn.Health = 0;
        Pawn.Died(self, class'Suicided', Pawn.Location);
        return;
    }

    Kick = VRand();
    Kick.Z = 0;
    Kick = 0.5 * Pawn.GroundSpeed * Normal(Kick);
    Kick.Z = 0.5 * Pawn.JumpZ;
    Pawn.Velocity = Kick;
    HoverLoc = Pawn.Location;
    HoverStartTime = Level.TimeSeconds;
}

// A dodge-up launch leaves the bot falling, below the spot, still headed for
// it; landing below it again, unhurt and in the same body, is a miss.
function WatchDodgeUp()
{
    local JumpSpot J;
    local int Misses;

    if ( DodgeUpSpot == None )
    {
        J = JumpSpot(MoveTarget);
        if ( J != None && J.bDodgeUp && Pawn != None && Pawn.Physics == PHYS_Falling
            && Pawn.Location.Z < J.Location.Z - Pawn.CollisionHeight )
        {
            DodgeUpSpot = J;
            DodgeUpPawn = Pawn;
            DodgeUpHealth = Pawn.Health;
        }
        return;
    }

    if ( Pawn != None && Pawn == DodgeUpPawn && Pawn.Physics == PHYS_Falling )
        return;

    J = DodgeUpSpot;
    DodgeUpSpot = None;
    if ( Pawn == None || Pawn != DodgeUpPawn || Pawn.Health < DodgeUpHealth || !J.bDodgeUp
        || Pawn.Location.Z >= J.Location.Z - Pawn.CollisionHeight )
        return;

    Misses = NoteDodgeUpMiss(J);
    if ( Misses < DodgeUpMisses )
    {
        log("UT2026Bots:"@GetHumanReadableName()@"missed dodge-up JumpSpot"@J.Name@"("$Misses@"of"@DodgeUpMisses$")");
        return;
    }
    J.bDodgeUp = false;
    log("UT2026Bots:"@GetHumanReadableName()@"missed dodge-up JumpSpot"@J.Name@"("$Misses@"of"@DodgeUpMisses$"), no longer treated as one this match");
}

// Counts this bot's miss at J and returns every bot's misses there so far:
// each keeps its own count, as bots stay for the match while their pawns don't
function int NoteDodgeUpMiss(JumpSpot J)
{
    local Controller C;
    local UT26Bot B;
    local int i, Total;

    for ( i = 0; i < MissedSpots.Length; i++ )
        if ( MissedSpots[i] == J )
            break;
    if ( i == MissedSpots.Length )
    {
        MissedSpots[i] = J;
        MissCounts[i] = 0;
    }
    MissCounts[i]++;

    for ( C = Level.ControllerList; C != None; C = C.NextController )
    {
        B = UT26Bot(C);
        if ( B == None )
            continue;
        for ( i = 0; i < B.MissedSpots.Length; i++ )
            if ( B.MissedSpots[i] == J )
                Total += B.MissCounts[i];
    }
    return Total;
}

function CheckDodgeLanding()
{
    if ( bDodgeAirborne && (Pawn == None || Pawn.Physics != PHYS_Falling) )
    {
        bDodgeAirborne = false;
        DodgeLandTime = Level.TimeSeconds;
        if ( Pawn != None && Pawn.Physics == PHYS_Walking )
            Pawn.Velocity *= DodgeLandingSpeed;
    }
}

// on the floor within DodgeCooldown of landing from a dodge
function bool InDodgeLanding()
{
    return bHumanDodgeTiming && !bDodgeAirborne && DodgeLandTime > 0
        && Level.TimeSeconds - DodgeLandTime < DodgeCooldown;
}

// TacticalMove's strafe jump (EngageDirection) sets the bot's velocity
// outright: full ground speed toward wherever it's strafing, with no
// acceleration, so a bot running one way can jump off the other, a dodge in
// all but name. A player's jump keeps the speed they have, and air control
// (0.35 of ground acceleration) can only bend it. With bHumanJumps, the jump
// keeps the bot's own speed, always; with just bHumanDodgeTiming, only within
// DodgeCooldown of landing from a dodge (which cut it to 10%), so it can't
// stand in for a second dodge. Jumps along paths (SetFall, JumpSpots, impact
// jumps) are left alone: they need the speed to make the jump. The stock
// mid-air "weave" in TacticalMove.NotifyTakeHit never fires (the hit has
// already knocked the bot into the air when it checks it was on the floor).
state TacticalMove
{
    function bool EngageDirection(vector StrafeDir, bool bForced)
    {
        local vector OldVel;
        local bool bWasFalling, bEngaged;

        if ( Pawn == None )
            return Super.EngageDirection(StrafeDir, bForced);
        CheckDodgeLanding();    // may land this frame before Tick sees it
        OldVel = Pawn.Velocity;
        bWasFalling = ( Pawn.Physics == PHYS_Falling );
        bEngaged = Super.EngageDirection(StrafeDir, bForced);
        if ( bEngaged && !bWasFalling && Pawn.Physics == PHYS_Falling
            && (bHumanJumps || InDodgeLanding()) )
        {
            Pawn.Velocity.X = OldVel.X;
            Pawn.Velocity.Y = OldVel.Y;
        }
        return bEngaged;
    }
}

function bool DodgeReady()
{
    return !bHumanDodgeTiming || (!bDodgeAirborne && Level.TimeSeconds - DodgeLandTime >= DodgeCooldown);
}

// a dodge just started, if the pawn's now in the air
function NoteDodge()
{
    if ( bHumanDodgeTiming && Pawn != None && Pawn.Physics == PHYS_Falling )
    {
        bDodgeAirborne = true;
        LastDodgeTime = Level.TimeSeconds;
    }
}

// mid-air, after a dodge: never stock, or DodgeCooldown after it with UT2026's
// multiple wall dodges
function bool WallDodgeReady()
{
    if ( !bHumanDodgeTiming || !bDodgeAirborne )
        return true;
    return bMultiWallDodge && Level.TimeSeconds - LastDodgeTime >= DodgeCooldown;
}

// Bot.RelativeStrength weighs each side's weapon at 0.5 * DamageScaling *
// rating; this adds that again for a side with UDamage
function float RelativeStrength(Pawn Other)
{
    local float Strength;

    Strength = Super.RelativeStrength(Other);
    if ( !bRespectUDamage || Pawn == None || Other == None )
        return Strength;
    if ( Other.HasUDamage() && Other.Weapon != None )
        Strength += 0.5 * Other.DamageScaling * Other.Weapon.AIRating;
    if ( Pawn.HasUDamage() && Pawn.Weapon != None )
        Strength -= 0.5 * Pawn.DamageScaling * Pawn.Weapon.CurrentRating;
    return Strength;
}

function bool WeaponFireAgain(float RefireRate, bool bFinishedFire)
{
    local bool bWasFiring, bFiring;

    bWasFiring = ( Pawn != None && Pawn.IsFiring() );
    bFiring = Super.WeaponFireAgain(RefireRate, bFinishedFire);
    if ( bMinigunRange && bFiring )
        SetMinigunMode(bWasFiring);
    if ( bFlakShellBand && bFiring )
        SetFlakMode();
    return bFiring;
}

// Lob shells (Flak alt-fire), FlakShellChance of shots, at an enemy
// FlakShellMin to FlakShellMax away and not above the bot (bFlakShellBand).
// Stock fires chunks past 750 unless the enemy's well below
// (FlakCannon.BestMode); elsewhere, and on the other shots, its pick stands.
function SetFlakMode()
{
    local FlakCannon W;
    local vector ToEnemy;
    local float Dist;

    if ( Pawn == None || Enemy == None || Target != Enemy || (bFire == 0 && bAltFire == 0) )
        return;
    W = FlakCannon(Pawn.Weapon);
    if ( W == None )
        return;

    ToEnemy = Enemy.Location - Pawn.Location;
    Dist = VSize(ToEnemy);
    if ( Dist >= FlakShellMin && Dist <= FlakShellMax && ToEnemy.Z <= FlakShellAboveZ
        && FRand() < FlakShellChance )
        SwitchBotMode(W, 1);
}

// Fire mode Want instead of the weapon's own pick, as Weapon.BotFire does when
// its BestMode changes: stop the old mode, start the new one
function SwitchBotMode(Weapon W, int Want)
{
    local int Cur;

    bFire = byte(Want == 0);
    bAltFire = byte(Want == 1);
    Cur = W.BotMode;
    if ( Want == Cur )
        return;
    if ( W.GetFireMode(Cur) != None && W.GetFireMode(Cur).bIsFiring )
        W.StopFire(Cur);
    if ( W.ReadyToFire(Want) && W.ClientState == WS_ReadyToFire )
    {
        W.BotMode = Want;
        W.StartFire(Want);
    }
}

// Fire the Minigun mode for the target's range: primary inside
// MinigunAltRange, alt-fire past it
function SetMinigunMode(bool bWasFiring)
{
    local Minigun W;
    local Actor T;
    local float Dist;
    local int Cur, Want;

    if ( Pawn == None )
        return;
    W = Minigun(Pawn.Weapon);
    T = Target;
    if ( T == None )
        T = Enemy;
    if ( W == None || T == None || (bFire == 0 && bAltFire == 0) )
        return;

    Cur = W.BotMode;
    Dist = VSize(T.Location - Pawn.Location);
    if ( !bWasFiring )
        Want = int(Dist >= MinigunAltRange);
    else if ( Cur == 1 )
        Want = int(Dist >= MinigunAltRange - MinigunSwitchBand);
    else
        Want = int(Dist >= MinigunAltRange + MinigunSwitchBand);
    if ( Want != Cur )
        SwitchBotMode(W, Want);
}

// A watched Flak chunk counts as the whole volley when deciding to dodge it
// (bFlakVolleyDodge): stock only dodges 40 damage or less when it's headed
// dead on, and a chunk does 13. Raised for stock's check only, then put back.
event DelayedWarning()
{
    local Projectile P;
    local float OldDamage;

    P = WarningProjectile;
    if ( !bFlakVolleyDodge || FlakChunk(P) == None )
    {
        Super.DelayedWarning();
        return;
    }
    OldDamage = P.Damage;
    P.Damage = OldDamage * FlakVolley;
    Super.DelayedWarning();
    if ( P != None )
        P.Damage = OldDamage;
}

function bool TryToDuck(vector DuckDir, bool bReversed)
{
    local bool bDodged;

    if ( Vehicle(Pawn) == None && !DodgeReady() )
        return false;
    bDodged = Super.TryToDuck(DuckDir, bReversed);
    if ( bDodged && Vehicle(Pawn) == None )
        NoteDodge();
    return bDodged;
}

event MayDodgeToMoveTarget()
{
    if ( !DodgeReady() )
        return;
    Super.MayDodgeToMoveTarget();
    NoteDodge();
}

// Waiting for a lift (LiftCenter, LiftExit, doors and bump movers all ask):
// not when it can drop down into the lift's shaft instead (CanDropIntoLift)
function WaitForMover(Mover M)
{
    if ( bDropDownLifts && CanDropIntoLift(M) )
    {
        log("UT2026Bots:"@GetHumanReadableName()@"dropping into lift"@M@"at"@Pawn.Location);
        return;
    }
    Super.WaitForMover(M);
}

// Waiting on an opening door (bEarlyDoors): on as soon as its collision
// cylinder, standing, fits through to the stop beyond the door. Traced from
// half a step up, as walking steps over the rest; anything in the way, the
// floor or a pawn included, keeps it waiting as stock.
function WatchDoor()
{
    local Door D;
    local Actor Beyond;
    local vector Extent, Lift, End, HitLoc, HitNorm;
    local int i;

    if ( Pawn == None || Vehicle(Pawn) != None || Pawn.Physics != PHYS_Walking )
        return;
    D = Door(PendingMover.MyMarker);
    if ( D == None || PendingMover.bDamageTriggered || !(PendingMover.bOpening || PendingMover.bDelaying) )
        return;

    // the stop after the door: what it's heading for, or past the door node
    Beyond = MoveTarget;
    if ( Beyond == D )
    {
        Beyond = None;
        for ( i = 0; i < ArrayCount(RouteCache) - 1; i++ )
            if ( RouteCache[i] == D )
            {
                Beyond = RouteCache[i + 1];
                break;
            }
    }
    if ( Beyond == None )
        return;

    Lift.Z = Pawn.MaxStepHeight * 0.5;
    Extent.X = Pawn.CollisionRadius;
    Extent.Y = Pawn.CollisionRadius;
    Extent.Z = Pawn.CollisionHeight - Lift.Z;
    End = Beyond.Location;
    if ( Abs(End.Z - Pawn.Location.Z) < Pawn.MaxStepHeight )
        End.Z = Pawn.Location.Z;
    if ( Pawn.Trace(HitLoc, HitNorm, End + Lift, Pawn.Location + Lift, true, Extent) != None )
        return;

    log("UT2026Bots:"@GetHumanReadableName()@"through opening door"@PendingMover@"at"@Pawn.Location);
    PendingMover = None;
    bPreparingMove = false;
}

// Whether the bot, walking toward lift M's LiftCenter on its way down, can
// fall into its shaft: off the lift and near it, the lift's floor below it,
// a safe fall even if the lift goes down to its lowest exit meanwhile, and the
// next stop after the lift lower than the bot
function bool CanDropIntoLift(Mover M)
{
    local LiftCenter LC;
    local Actor Next;
    local vector Dir;
    local NavigationPoint N;
    local float Bottom, Floor, Gravity;
    local int i;

    LC = LiftCenter(MoveTarget);
    if ( M == None || LC == None || LC.MyLift != M || Pawn == None || Pawn.Physics != PHYS_Walking
        || Pawn.Base == M || Vehicle(Pawn) != None )
        return false;

    // where the bot goes after the lift: lower, or it's not going down
    for ( i = 0; i < ArrayCount(RouteCache) - 1; i++ )
        if ( RouteCache[i] == LC )
        {
            Next = RouteCache[i + 1];
            break;
        }
    if ( Next == None )
        Next = RouteGoal;
    if ( Next == None || Next == LC || Next.Location.Z > Pawn.Location.Z - LedgeDropHeight )
        return false;

    // the LiftCenter, which sits on the lift's floor, where the lift is now
    LC.SetLocation(M.Location + LC.LiftOffset);
    LC.SetBase(M);
    Dir = LC.Location - Pawn.Location;
    Dir.Z = 0;
    if ( VSize(Dir) > LC.MaxDist2D )
        return false;

    Bottom = Pawn.Location.Z - Pawn.CollisionHeight;
    Floor = LC.Location.Z - LC.CollisionHeight;
    if ( Bottom - Floor < LedgeDropHeight )
        return false;

    // lowest the floor gets, if the lift goes down meanwhile: its lowest
    // exit's floor
    for ( N = Level.NavigationPointList; N != None; N = N.NextNavigationPoint )
        if ( LiftExit(N) != None && LiftExit(N).MyLift == M )
            Floor = FMin(Floor, N.Location.Z - N.CollisionHeight);
    Gravity = Abs(Pawn.PhysicsVolume.Gravity.Z);
    return ( Gravity > 0 && Sqrt(2 * Gravity * (Bottom - Floor)) <= Pawn.MaxFallSpeed );
}

function bool TryWallDodge(vector HitNormal, Actor HitActor)
{
    if ( !WallDodgeReady() || !Super.TryWallDodge(HitNormal, HitActor) )
        return false;
    NoteDodge();
    return true;
}

defaultproperties
{
    DodgeCooldown=0.350000
    DodgeLandingSpeed=(X=0.100000,Y=0.100000,Z=1.000000)
    MinigunAltRange=1500.000000
    MinigunSwitchBand=150.000000
    HoverTime=2.000000
    HoverMoveDist=16.000000
    MaxHoverKicks=5
    FightTime=2.000000
    CloseFightDist=2000.000000
    NearPickupDist=400.000000
    TowardEnemyDot=0.700000
    ARLongRange=1000.000000
    ARLongRating=0.150000
    FlakShellMin=750.000000
    FlakShellMax=1600.000000
    FlakShellAboveZ=30.000000
    FlakShellChance=0.650000
    FlakVolley=9.000000
    PushSpeed=350.000000
    PushTouchSlack=4.000000
    PushFacingDot=0.300000
    PushAheadScale=0.500000
    LedgeDropHeight=64.000000
    LedgeStuckTime=0.400000
    LedgeProgress=32.000000
    LedgePushZ=150.000000
    CurbProbe=24.000000
    CurbRiseStep=4.000000
    CurbStuckTime=0.500000
    CurbProgress=16.000000
    ReactionScale=1.000000
    BaseReaction=0.300000
    ReactionPerSkill=0.025000
    MinReaction=0.050000
    BasePredict=0.500000
    PredictPerSkill=0.070000
    SightGap=0.500000
    DodgeUpMisses=3
    EnemyMemory=6.000000
    SightCheckInterval=0.300000
    DangerRadius=1500.000000
    DangerCost=2000.000000
    DefendHealHealth=45
    DefendHealCalm=3.000000
    HealSearchWeight=0.000200
}
