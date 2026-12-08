//==============================================================================
//  "35-Bomb!": every 5 kills in a spree past Wicked Sick (30), where stock's
//  spree messages stop (KillCelebrationsRules). Shown where and like
//  KillingSpreeMessage: big for the player on the spree (and anyone viewing
//  them), "Gorge dropped a 35-Bomb!" for everyone else. Switch is the spree's
//  kills; RelatedPRI_1 is the player on it. No announcer line.
//==============================================================================

class SpreeBombMessage extends CriticalEventPlus;

var localized string SelfBombString, BombString;    // %n kills, %p player
var localized string NiceString;                    // after the 69 one

static function string Nice(int Switch)
{
    if ( Switch == 69 )
        return default.NiceString;
    return "";
}

static function bool IsSpreer(PlayerController P, PlayerReplicationInfo PRI)
{
    return ( PRI == P.PlayerReplicationInfo
        || (P.PlayerReplicationInfo != None && P.PlayerReplicationInfo.bOnlySpectator
            && Pawn(P.ViewTarget) != None && Pawn(P.ViewTarget).PlayerReplicationInfo == PRI) );
}

static function string GetString(
    optional int Switch,
    optional PlayerReplicationInfo RelatedPRI_1,
    optional PlayerReplicationInfo RelatedPRI_2,
    optional Object OptionalObject
    )
{
    if ( RelatedPRI_1 == None )
        return "";
    return Repl(Repl(default.BombString, "%n", Switch), "%p", RelatedPRI_1.PlayerName) $ Nice(Switch);
}

// as KillingSpreeMessage's
static function int GetFontSize( int Switch, PlayerReplicationInfo RelatedPRI1, PlayerReplicationInfo RelatedPRI2, PlayerReplicationInfo LocalPlayer )
{
    local Pawn ViewPawn;

    if ( LocalPlayer == RelatedPRI1 )
        return 2;
    if ( LocalPlayer != None && LocalPlayer.bOnlySpectator )
    {
        ViewPawn = Pawn(LocalPlayer.Level.GetLocalPlayerController().ViewTarget);
        if ( ViewPawn != None && ViewPawn.PlayerReplicationInfo == RelatedPRI1 )
            return 2;
    }
    return default.FontSize;
}

// the spreer's own line, or everyone else's with a beep, as stock's sprees
static simulated function ClientReceive(
    PlayerController P,
    optional int Switch,
    optional PlayerReplicationInfo RelatedPRI_1,
    optional PlayerReplicationInfo RelatedPRI_2,
    optional Object OptionalObject
    )
{
    if ( RelatedPRI_1 == None || P.myHUD == None )
        return;
    if ( IsSpreer(P, RelatedPRI_1) )
        P.myHUD.LocalizedMessage(default.Class, Switch, RelatedPRI_1,,, Repl(default.SelfBombString, "%n", Switch) $ Nice(Switch));
    else
    {
        P.myHUD.LocalizedMessage(default.Class, Switch, RelatedPRI_1,,, static.GetString(Switch, RelatedPRI_1));
        P.PlayBeepSound();
    }
}

defaultproperties
{
    SelfBombString="%n-Bomb!"
    BombString="%p dropped a %n-Bomb!"
    NiceString=" Nice!"
    FontSize=0
}