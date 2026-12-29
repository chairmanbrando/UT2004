//==============================================================================
//  Fixes the "hold" scoreboard key (the controls menu's hold option binds it
//  to ScoreToggle, "ShowScores | OnRelease ShowScores"): stock just flips the
//  scoreboard on press and again on release, so if the game sets it in
//  between (dying shows it after a few seconds, respawning hides it), the
//  release flips it the wrong way and it stays inverted until pressed again.
//  Here a key bound that way (IsHoldScores) is taken over: held, the
//  scoreboard shows; released, it's what the game last wanted (GameWants: as
//  it was on the press, or as the game set it while held, noticed in Tick).
//  The key's press and release go no further, so the flips don't run.
//  Added by ScoreKeyInfo; removed on level change. Keeps no Actor references.
//==============================================================================

class ScoreKeyInteraction extends Interaction;

var bool bHeld;         // the scoreboard key is down
var byte HeldKey;
var bool bGameWants;    // what the scoreboard was, or was set to, apart from the key

// a binding that flips the scoreboard on both press and release
function bool IsHoldScores(string Bind)
{
    Bind = Caps(Bind);
    return ( InStr(Bind, "SCORETOGGLE") >= 0 || InStr(Bind, "ONRELEASE SHOWSCORES") >= 0 );
}

function bool KeyEvent(out EInputKey Key, out EInputAction Action, float Delta)
{
    local PlayerController PC;
    local string KeyName;

    if ( ViewportOwner == None )
        return false;
    PC = ViewportOwner.Actor;
    if ( PC == None || PC.myHUD == None )
        return false;

    if ( Action == IST_Press && !bHeld )
    {
        KeyName = PC.ConsoleCommand("KEYNAME" @ int(Key));
        if ( KeyName == "" || !IsHoldScores(PC.ConsoleCommand("KEYBINDING" @ KeyName)) )
            return false;
        bHeld = true;
        HeldKey = Key;
        bGameWants = PC.myHUD.bShowScoreBoard;
        PC.myHUD.bShowScoreBoard = true;
        return true;
    }
    if ( Action == IST_Release && bHeld && Key == HeldKey )
    {
        bHeld = false;
        if ( !PC.myHUD.bShowScoreBoard )
            bGameWants = false;
        PC.myHUD.bShowScoreBoard = bGameWants;
        return true;
    }
    return false;
}

// held: the game hiding the scoreboard (a respawn) is noted, and it's shown again
function Tick(float DeltaTime)
{
    local PlayerController PC;

    if ( !bHeld || ViewportOwner == None )
        return;
    PC = ViewportOwner.Actor;
    if ( PC == None || PC.myHUD == None )
        return;
    if ( !PC.myHUD.bShowScoreBoard )
    {
        bGameWants = false;
        PC.myHUD.bShowScoreBoard = true;
    }
}

event NotifyLevelChange()
{
    bHeld = false;
    Master.RemoveInteraction(self);
}

defaultproperties
{
    bActive=True
    bRequiresTick=True
}
