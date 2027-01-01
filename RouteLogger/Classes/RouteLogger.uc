//==============================================================================
//  RouteLogger: a mapping aid for checking which routes bots take. Place one
//  across a route, name the spot with its Tag, and every pawn walking into it
//  is logged (System\UT2004.log), with what a bot was heading for: its route's
//  goal (RouteGoal) and its next stop (MoveTarget). bShowOnScreen announces
//  visits in the chat area too. Fires once per entry, not while standing in it;
//  the same pawn again within RevisitTime is ignored, as stepping up at the
//  edge can touch it twice in a row. Lines also give the logger's own name
//  (RouteLogger0, ...), so overlapping or unnamed ones can be told apart.
//  Its own package, so it needs no mutator, and UnrealEd can load it without
//  the bot mutator's. A map saved with one in it needs this package to load,
//  so remove them before releasing a map; as a reminder, the match start is
//  announced with how many the map has.
//  A Trigger for its collision and editor icon; none of its own behaviour
//  (events, messages) is kept.
//==============================================================================

class RouteLogger extends Trigger
    placeable;

var() bool bShowOnScreen;   // also announce each visit in the chat area
var() float RevisitTime;    // the same pawn again within this many seconds isn't logged

var Pawn LastPawn;          // last pawn logged, and when
var float LastTime;

function PostBeginPlay()
{
    Super.PostBeginPlay();
    SetTimer(1.0, true);    // waits for the match to begin; see Timer
}

// Replaces Trigger's (its repeat triggering isn't used). Once the match has
// begun, the first RouteLogger found announces how many there are; the rest
// stay quiet, so the reminder comes once.
function Timer()
{
    local RouteLogger R;
    local int Count;
    local bool bFirst;

    if ( Level.Game == None || Level.Game.GameReplicationInfo == None
        || !Level.Game.GameReplicationInfo.bMatchHasBegun )
        return;
    SetTimer(0.0, false);

    foreach DynamicActors(class'RouteLogger', R)
    {
        if ( Count == 0 )
            bFirst = (R == self);
        Count++;
    }
    if ( !bFirst )
        return;

    log("RouteLogger: this map has" @ Count @ "RouteLogger(s) - remove before release");
    Level.Game.Broadcast(self, "This map has" @ Count @ "RouteLogger(s) - remove before release!");
}

function Touch(Actor Other)
{
    local Pawn P;
    local Bot B;
    local string Who, Line;

    P = Pawn(Other);
    if ( P == None || P.Controller == None )
        return;
    if ( P == LastPawn && Level.TimeSeconds - LastTime < RevisitTime )
        return;
    LastPawn = P;
    LastTime = Level.TimeSeconds;

    if ( P.PlayerReplicationInfo != None )
        Who = P.PlayerReplicationInfo.PlayerName;
    else
        Who = string(P.Name);

    Line = "RouteLogger" @ Tag @ "(" $ Name $ "):" @ Who;
    B = Bot(P.Controller);
    if ( B != None )
    {
        Line = Line @ "(bot)";
        if ( B.RouteGoal != None )
            Line = Line @ "heading for" @ B.RouteGoal.Name;
        if ( B.MoveTarget != None )
            Line = Line @ "via" @ B.MoveTarget.Name;
    }
    log(Line @ "at" @ Level.TimeSeconds);

    if ( bShowOnScreen )
        Level.Game.Broadcast(self, "[" $ Tag $ "]" @ Who);
}

defaultproperties
{
    bShowOnScreen=True
    RevisitTime=1.000000
    CollisionRadius=42.000000
    CollisionHeight=42.000000
}
