//==============================================================================
//  The deathmatch scoreboard with KDR and damage columns: kills per death, and
//  damage dealt (both from UT26KillsInfo). UpdateScoreBoard is
//  ScoreBoardDeathMatch's, with those columns and the score and deaths columns
//  moved left for them, all four centered on their headers. UT2026Mutator uses it in place of the stock DM scoreboard.
//  Below the players, the whole match's kills and damage (UT26MatchTotals,
//  DrawMatchTotals), leavers' included.
//==============================================================================

class UT26ScoreBoard extends ScoreBoardDeathMatch;

var localized string KDRText, DamageText;
var localized string MatchTotalsText;   // %k kills, %d damage
var UT26MatchTotals MatchTotals;

// Kills per death ("1.50": floats become strings with two decimals); with no
// deaths, the kills. Without the kill count (not replicated yet), the score.
function string KDRString(PlayerReplicationInfo PRI)
{
    local UT26KillsInfo K;
    local float Kills;

    K = class'UT26KillsInfo'.static.Find(PRI);
    if ( K != None )
        Kills = K.Kills;
    else
        Kills = FMax(0, PRI.Score);
    return string(Kills / FMax(1, PRI.Deaths));
}

// damage dealt (UT26KillsInfo); blank until it's replicated
function string DamageString(PlayerReplicationInfo PRI)
{
    local UT26KillsInfo K;

    K = class'UT26KillsInfo'.static.Find(PRI);
    if ( K == None )
        return "";
    return string(K.Damage);
}

// N with commas between each three digits: 12,345
function string Grouped(int N)
{
    local string S, Out;

    // Abs is float-only: string() of it would add ".00"
    if ( N < 0 )
        S = string(-N);
    else
        S = string(N);
    while ( Len(S) > 3 )
    {
        Out = "," $ Right(S, 3) $ Out;
        S = Left(S, Len(S) - 3);
    }
    Out = S $ Out;
    if ( N < 0 )
        Out = "-" $ Out;
    return Out;
}

// the match's totals, centered just below the players' boxes (whose bottom
// is Y), if they fit above the bottom lines (DrawTitle: the score info at
// 1.5 lines up, the restart line at 2.5)
function DrawMatchTotals(Canvas Canvas, float Y)
{
    local float XL, YL;

    if ( MatchTotals == None )
        foreach DynamicActors(class'UT26MatchTotals', MatchTotals)
            break;
    if ( MatchTotals == None )
        return;
    Canvas.StrLen("Test", XL, YL);
    Y += 0.5 * YL;
    if ( Y > Canvas.ClipY - 3.5 * YL )
        return;
    Canvas.DrawColor = HUDClass.default.WhiteColor;
    DrawCentered(Canvas, Repl(Repl(MatchTotalsText, "%k", Grouped(MatchTotals.Kills)), "%d", Grouped(MatchTotals.Damage)), 0.5 * Canvas.ClipX, Y);
}

// S centered on X
function DrawCentered(Canvas Canvas, coerce string S, float X, float Y)
{
    local float XL, YL;

    Canvas.StrLen(S, XL, YL);
    Canvas.SetPos(X - 0.5 * XL, Y);
    Canvas.DrawText(S, true);
}

// a player's score, deaths, KDR and damage columns
function DrawStats(Canvas Canvas, PlayerReplicationInfo PRI, float Y, float ScoreX, float DeathsX, float KDRX, float DamageX)
{
    if ( PRI.bOutOfLives )
        DrawCentered(Canvas, OutText, ScoreX, Y);
    else
        DrawCentered(Canvas, int(PRI.Score), ScoreX, Y);
    DrawCentered(Canvas, int(PRI.Deaths), DeathsX, Y);
    DrawCentered(Canvas, KDRString(PRI), KDRX, Y);
    DrawCentered(Canvas, DamageString(PRI), DamageX, Y);
}

simulated event UpdateScoreBoard(Canvas Canvas)
{
    local PlayerReplicationInfo PRI, OwnerPRI;
    local int i, FontReduction, OwnerPos, NetXPos, PlayerCount, HeaderOffsetY, HeadFoot, MessageFoot, PlayerBoxSizeY, BoxSpaceY, NameXPos, BoxTextOffsetY, OwnerOffset, ScoreXPos, DeathsXPos, KDRXPos, DamageXPos, BoxXPos, TitleYPos, BoxWidth;
    local float XL, YL, MaxScaling;
    local float NetXL, MaxNamePos, LongestNameLength;
    local string PlayerName[MAXPLAYERS], LongestName;
    local bool bNameFontReduction;
    local font ReducedFont;

    OwnerPRI = PlayerController(Owner).PlayerReplicationInfo;
    for ( i = 0; i < GRI.PRIArray.Length; i++ )
    {
        PRI = GRI.PRIArray[i];
        if ( !PRI.bOnlySpectator && (!PRI.bIsSpectator || PRI.bWaitingPlayer) )
        {
            if ( PRI == OwnerPRI )
                OwnerOffset = i;
            PlayerCount++;
        }
    }
    PlayerCount = Min(PlayerCount, MAXPLAYERS);

    // Select best font size and box size to fit as many players as possible on screen
    Canvas.Font = HUDClass.static.GetMediumFontFor(Canvas);
    Canvas.StrLen("Test", XL, YL);
    BoxSpaceY = 0.25 * YL;
    PlayerBoxSizeY = 1.5 * YL;
    HeadFoot = 5 * YL;
    MessageFoot = 1.5 * HeadFoot;
    if ( PlayerCount > (Canvas.ClipY - 1.5 * HeadFoot) / (PlayerBoxSizeY + BoxSpaceY) )
    {
        BoxSpaceY = 0.125 * YL;
        PlayerBoxSizeY = 1.25 * YL;
        if ( PlayerCount > (Canvas.ClipY - 1.5 * HeadFoot) / (PlayerBoxSizeY + BoxSpaceY) )
        {
            if ( PlayerCount > (Canvas.ClipY - 1.5 * HeadFoot) / (PlayerBoxSizeY + BoxSpaceY) )
                PlayerBoxSizeY = 1.125 * YL;
            if ( PlayerCount > (Canvas.ClipY - 1.5 * HeadFoot) / (PlayerBoxSizeY + BoxSpaceY) )
            {
                FontReduction++;
                Canvas.Font = GetSmallerFontFor(Canvas, FontReduction);
                Canvas.StrLen("Test", XL, YL);
                BoxSpaceY = 0.125 * YL;
                PlayerBoxSizeY = 1.125 * YL;
                HeadFoot = 5 * YL;
                if ( PlayerCount > (Canvas.ClipY - HeadFoot) / (PlayerBoxSizeY + BoxSpaceY) )
                {
                    FontReduction++;
                    Canvas.Font = GetSmallerFontFor(Canvas, FontReduction);
                    Canvas.StrLen("Test", XL, YL);
                    BoxSpaceY = 0.125 * YL;
                    PlayerBoxSizeY = 1.125 * YL;
                    HeadFoot = 5 * YL;
                    if ( (Canvas.ClipY >= 768) && (PlayerCount > (Canvas.ClipY - HeadFoot) / (PlayerBoxSizeY + BoxSpaceY)) )
                    {
                        FontReduction++;
                        Canvas.Font = GetSmallerFontFor(Canvas, FontReduction);
                        Canvas.StrLen("Test", XL, YL);
                        BoxSpaceY = 0.125 * YL;
                        PlayerBoxSizeY = 1.125 * YL;
                        HeadFoot = 5 * YL;
                    }
                }
            }
        }
    }
    if ( Canvas.ClipX < 512 )
        PlayerCount = Min(PlayerCount, 1 + (Canvas.ClipY - HeadFoot) / (PlayerBoxSizeY + BoxSpaceY));
    else
        PlayerCount = Min(PlayerCount, (Canvas.ClipY - HeadFoot) / (PlayerBoxSizeY + BoxSpaceY));
    if ( OwnerOffset >= PlayerCount )
        PlayerCount -= 1;

    if ( FontReduction > 2 )
        MaxScaling = 3;
    else
        MaxScaling = 2.125;
    // stretched to fill the screen, as stock, but only down to 4 lines from the
    // bottom, so the match totals (DrawMatchTotals) fit under them; the owner's
    // extra row, if they're below the shown players, counts too
    if ( OwnerOffset >= PlayerCount )
        PlayerBoxSizeY = FClamp((Canvas.ClipY - 7 * YL) / (PlayerCount + 1) - BoxSpaceY, PlayerBoxSizeY, MaxScaling * YL);
    else
        PlayerBoxSizeY = FClamp((Canvas.ClipY - 7 * YL) / PlayerCount - BoxSpaceY, PlayerBoxSizeY, MaxScaling * YL);

    bDisplayMessages = (PlayerCount <= (Canvas.ClipY - MessageFoot) / (PlayerBoxSizeY + BoxSpaceY));
    HeaderOffsetY = 3 * YL;
    BoxWidth = 0.9375 * Canvas.ClipX;
    BoxXPos = 0.5 * (Canvas.ClipX - BoxWidth);
    BoxWidth = Canvas.ClipX - 2 * BoxXPos;
    NameXPos = BoxXPos + 0.0625 * BoxWidth;
    ScoreXPos = BoxXPos + 0.44 * BoxWidth;
    DeathsXPos = BoxXPos + 0.53 * BoxWidth;
    KDRXPos = BoxXPos + 0.62 * BoxWidth;
    DamageXPos = BoxXPos + 0.72 * BoxWidth;
    NetXPos = BoxXPos + 0.8125 * BoxWidth;

    // draw background boxes
    Canvas.Style = ERenderStyle.STY_Alpha;
    Canvas.DrawColor = HUDClass.default.WhiteColor * 0.5;
    for ( i = 0; i < PlayerCount; i++ )
    {
        Canvas.SetPos(BoxXPos, HeaderOffsetY + (PlayerBoxSizeY + BoxSpaceY) * i);
        Canvas.DrawTileStretched(BoxMaterial, BoxWidth, PlayerBoxSizeY);
    }

    // draw title
    Canvas.Style = ERenderStyle.STY_Normal;
    DrawTitle(Canvas, HeaderOffsetY, (PlayerCount + 1) * (PlayerBoxSizeY + BoxSpaceY), PlayerBoxSizeY);

    // Draw headers
    TitleYPos = HeaderOffsetY - 1.25 * YL;
    Canvas.DrawColor = HUDClass.default.WhiteColor;
    Canvas.SetPos(NameXPos, TitleYPos);
    Canvas.DrawText(PlayerText, true);
    DrawCentered(Canvas, PointsText, ScoreXPos, TitleYPos);
    DrawCentered(Canvas, DeathsText, DeathsXPos, TitleYPos);
    DrawCentered(Canvas, KDRText, KDRXPos, TitleYPos);
    DrawCentered(Canvas, DamageText, DamageXPos, TitleYPos);

    if ( PlayerCount <= 0 )
        return;

    // draw player names
    MaxNamePos = 0.9 * (ScoreXPos - NameXPos);
    for ( i = 0; i < PlayerCount; i++ )
    {
        PlayerName[i] = GRI.PRIArray[i].PlayerName;
        Canvas.StrLen(PlayerName[i], XL, YL);
        if ( XL > FMax(LongestNameLength, MaxNamePos) )
        {
            LongestName = PlayerName[i];
            LongestNameLength = XL;
        }
    }
    if ( OwnerOffset >= PlayerCount )
    {
        PlayerName[OwnerOffset] = GRI.PRIArray[OwnerOffset].PlayerName;
        Canvas.StrLen(PlayerName[OwnerOffset], XL, YL);
        if ( XL > FMax(LongestNameLength, MaxNamePos) )
        {
            LongestName = PlayerName[i];
            LongestNameLength = XL;
        }
    }

    if ( LongestNameLength > 0 )
    {
        bNameFontReduction = true;
        Canvas.Font = GetSmallerFontFor(Canvas, FontReduction + 1);
        Canvas.StrLen(LongestName, XL, YL);
        if ( XL > MaxNamePos )
        {
            Canvas.Font = GetSmallerFontFor(Canvas, FontReduction + 2);
            Canvas.StrLen(LongestName, XL, YL);
            if ( XL > MaxNamePos )
                Canvas.Font = GetSmallerFontFor(Canvas, FontReduction + 3);
        }
        ReducedFont = Canvas.Font;
    }

    for ( i = 0; i < PlayerCount; i++ )
    {
        PlayerName[i] = GRI.PRIArray[i].PlayerName;
        Canvas.StrLen(PlayerName[i], XL, YL);
        if ( XL > MaxNamePos )
            PlayerName[i] = Left(PlayerName[i], MaxNamePos / XL * Len(PlayerName[i]));
    }
    if ( OwnerOffset >= PlayerCount )
    {
        PlayerName[OwnerOffset] = GRI.PRIArray[OwnerOffset].PlayerName;
        Canvas.StrLen(PlayerName[OwnerOffset], XL, YL);
        if ( XL > MaxNamePos )
            PlayerName[OwnerOffset] = Left(PlayerName[OwnerOffset], MaxNamePos / XL * Len(PlayerName[OwnerOffset]));
    }

    Canvas.Style = ERenderStyle.STY_Normal;
    BoxTextOffsetY = HeaderOffsetY + 0.5 * (PlayerBoxSizeY - YL);

    Canvas.DrawColor = HUDClass.default.WhiteColor;
    for ( i = 0; i < PlayerCount; i++ )
        if ( i != OwnerOffset )
        {
            Canvas.SetPos(NameXPos, (PlayerBoxSizeY + BoxSpaceY) * i + BoxTextOffsetY);
            Canvas.DrawText(PlayerName[i], true);
        }
    if ( bNameFontReduction )
        Canvas.Font = GetSmallerFontFor(Canvas, FontReduction);

    // draw scores, deaths and KDRs
    Canvas.DrawColor = HUDClass.default.WhiteColor;
    for ( i = 0; i < PlayerCount; i++ )
        if ( i != OwnerOffset )
            DrawStats(Canvas, GRI.PRIArray[i], (PlayerBoxSizeY + BoxSpaceY) * i + BoxTextOffsetY, ScoreXPos, DeathsXPos, KDRXPos, DamageXPos);

    // draw owner line
    if ( OwnerOffset >= PlayerCount )
    {
        OwnerPos = (PlayerBoxSizeY + BoxSpaceY) * PlayerCount + BoxTextOffsetY;
        // draw extra box
        Canvas.Style = ERenderStyle.STY_Alpha;
        Canvas.DrawColor = HUDClass.default.TurqColor * 0.5;
        Canvas.SetPos(BoxXPos, HeaderOffsetY + (PlayerBoxSizeY + BoxSpaceY) * PlayerCount);
        Canvas.DrawTileStretched(BoxMaterial, BoxWidth, PlayerBoxSizeY);
        Canvas.Style = ERenderStyle.STY_Normal;
    }
    else
        OwnerPos = (PlayerBoxSizeY + BoxSpaceY) * OwnerOffset + BoxTextOffsetY;

    Canvas.DrawColor = HUDClass.default.GoldColor;
    Canvas.SetPos(NameXPos, OwnerPos);
    if ( bNameFontReduction )
        Canvas.Font = ReducedFont;
    Canvas.DrawText(PlayerName[OwnerOffset], true);
    if ( bNameFontReduction )
        Canvas.Font = GetSmallerFontFor(Canvas, FontReduction);
    DrawStats(Canvas, GRI.PRIArray[OwnerOffset], OwnerPos, ScoreXPos, DeathsXPos, KDRXPos, DamageXPos);

    ExtraMarking(Canvas, PlayerCount, OwnerOffset, NameXPos, PlayerBoxSizeY + BoxSpaceY, BoxTextOffsetY);

    if ( OwnerOffset >= PlayerCount )
        DrawMatchTotals(Canvas, HeaderOffsetY + (PlayerBoxSizeY + BoxSpaceY) * (PlayerCount + 1));
    else
        DrawMatchTotals(Canvas, HeaderOffsetY + (PlayerBoxSizeY + BoxSpaceY) * PlayerCount);

    if ( Level.NetMode == NM_Standalone )
        return;

    Canvas.StrLen(NetText, NetXL, YL);
    Canvas.DrawColor = HUDClass.default.WhiteColor;
    Canvas.SetPos(NetXPos + 0.5 * NetXL, TitleYPos);
    Canvas.DrawText(NetText, true);

    for ( i = 0; i < GRI.PRIArray.Length; i++ )
        PRIArray[i] = GRI.PRIArray[i];
    DrawNetInfo(Canvas, FontReduction, HeaderOffsetY, PlayerBoxSizeY, BoxSpaceY, BoxTextOffsetY, OwnerOffset, PlayerCount, NetXPos);
    DrawMatchID(Canvas, FontReduction);
}

defaultproperties
{
    KDRText="KDR"
    DamageText="DMG"
    MatchTotalsText="Match Totals: %k Kills / %d Damage"
}
