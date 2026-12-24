//==============================================================================
//  Auto Demo: records a server-side demo of every match, as the ?DemoRec= URL
//  option does (GameInfo.InitGame / PostBeginPlay), but from the mutator list,
//  so it works for Instant Action too. Under one name (DemoName), each match
//  records over the last, so Demos\<DemoName>.demo is always the latest (or
//  the one in progress), like a replay buffer: copy it out to keep it.
//  Started on the first tick, once everything's set up (GameInfo's own waits
//  for its PostBeginPlay for the same reason). A ?DemoRec= option already
//  recording wins: this leaves it be.
//  Before recording, it raises the demo driver's tick rate and bandwidth
//  (DemoTickRate, DemoRate; ini-only settings) from stock's 30 and 25000.
//  An offline (standalone) game's demo has only what the map holds: none of
//  the players, their fire or pickups spawned, which go unreplicated there.
//  It needs a listen server, which a mutator can't switch to, so it's logged.
//==============================================================================

class MutAutoDemo extends Mutator;

var config string DemoName;     // the demo's file name, without .demo
var config int DemoTickRate;    // frames recorded a second (stock demo driver: 30)
var config int DemoRate;        // bytes a second it may record (stock: 25000)

var bool bListenPause;          // on a listen server, anyone can pause, as offline

var localized string DemoNameText, DemoNameDesc;
var bool bStarted;

// a listen server pauses only for an admin, with bAdminCanPause, as
// DeathMatch's games have bPauseable off; the one hosting just to record
// (Tools\play-game.ps1 hosts for this) can pause as in an offline game
function PostBeginPlay()
{
    Super.PostBeginPlay();
    if ( bListenPause && Level.NetMode == NM_ListenServer )
        Level.Game.bPauseable = true;
}

function Tick(float DeltaTime)
{
    local string Name;

    if ( bStarted )
        return;
    bStarted = true;
    Disable('Tick');

    if ( Level.Game.DemoCommand != "" )
        return;
    if ( Level.NetMode == NM_Standalone )
        Log("AutoDemo: this is an offline game, whose demos leave out the players, their fire and everything else spawned in it. Host it as a listen server (?Listen) for a full one.");
    Name = CleanName(DemoName);
    if ( Name == "" )
        Name = CleanName(default.DemoName);
    // the demo driver's own settings, before it's made: stock's (UT2004.ini,
    // [Engine.DemoRecDriver]) record 30 times a second at 25000 bytes a second,
    // too little for a full match, so actors starve (unseen players and fire,
    // empty weapon bases)
    ConsoleCommand("set Engine.DemoRecDriver NetServerMaxTickRate" @ DemoTickRate, true);
    ConsoleCommand("set Engine.DemoRecDriver LanServerMaxTickRate" @ DemoTickRate, true);
    ConsoleCommand("set Engine.DemoRecDriver MaxClientRate" @ DemoRate, true);
    ConsoleCommand("demorec" @ Name, true);
}

// demorec takes one word, and a file name can't have some characters
static function string CleanName(string S)
{
    local string Bad, Out, C;
    local int i;

    Bad = " \\/:*?<>|" $ Chr(34);
    for ( i = 0; i < Len(S); i++ )
    {
        C = Mid(S, i, 1);
        if ( InStr(Bad, C) >= 0 )
            Out = Out $ "_";
        else
            Out = Out $ C;
    }
    return Out;
}

static function FillPlayInfo(PlayInfo PlayInfo)
{
    Super.FillPlayInfo(PlayInfo);
    PlayInfo.AddSetting(default.RulesGroup, "DemoName", default.DemoNameText, 0, 1, "Text", "32");
}

static event string GetDescriptionText(string PropName)
{
    switch ( PropName )
    {
        case "DemoName": return default.DemoNameDesc;
    }
    return Super.GetDescriptionText(PropName);
}

defaultproperties
{
    DemoName="Replay"
    DemoTickRate=90
    DemoRate=1000000
    bListenPause=True
    DemoNameText="Demo Name"
    DemoNameDesc="The demo's file name, in the Demos folder. Every match records over it, so rename or copy it to keep one."
    FriendlyName="Auto Demo"
    Description="Records a demo of every match under one name, each match over the last, like a replay buffer. Details: https://github.com/chairmanbrando/UT2004/blob/main/AutoDemo/README.md"
    GroupName="AutoDemo"
}
