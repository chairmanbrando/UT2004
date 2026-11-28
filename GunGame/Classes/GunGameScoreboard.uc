//==============================================================================
//  The deathmatch scoreboard with Gun Game's columns: tier (number and
//  weapon, from the PRI's Score and GunGameGRI), kills (GunGamePRI), deaths
//  and KDR. UpdateScoreBoard is ScoreBoardDeathMatch's, with those columns.
//==============================================================================

class GunGameScoreboard extends ScoreBoardDeathMatch;

var localized string TierText, KillsText, KDRText, WinnerText;

// "3. Flak Cannon"
function string TierString(PlayerReplicationInfo PRI)
{
    local GunGameGRI G;
    local int Tier;

    if ( PRI.bOutOfLives )
        return OutText;
    G = GunGameGRI(GRI);
    if ( G == None )
        return string(int(PRI.Score));
    Tier = int(PRI.Score);
    if ( Tier >= G.NumTiers )
        return WinnerText;
    return (Tier + 1) $ "." @ G.TierName(Tier);
}

function int KillsOf(PlayerReplicationInfo PRI)
{
    local GunGamePRI I;

    I = class'GunGamePRI'.static.Find(PRI);
    if ( I == None )
        return 0;
    return I.Kills;
}

// Kills per death ("1.50": floats become strings with two decimals); with no
// deaths, the kills
function string KDRString(PlayerReplicationInfo PRI)
{
    return string(float(KillsOf(PRI)) / Max(1, int(PRI.Deaths)));
}

// S centered on X
function DrawCentered(Canvas Canvas, coerce string S, float X, float Y)
{
    local float XL, YL;

    Canvas.StrLen(S, XL, YL);
    Canvas.SetPos(X - 0.5 * XL, Y);
    Canvas.DrawText(S, true);
}

// a player's kills, deaths and KDR columns
function DrawStats(Canvas Canvas, PlayerReplicationInfo PRI, float Y, float KillsX, float DeathsX, float KDRX)
{
    DrawCentered(Canvas, KillsOf(PRI), KillsX, Y);
    DrawCentered(Canvas, int(PRI.Deaths), DeathsX, Y);
    DrawCentered(Canvas, KDRString(PRI), KDRX, Y);
}

simulated event UpdateScoreBoard(Canvas Canvas)
{
    local PlayerReplicationInfo PRI, OwnerPRI;
    local int i, FontReduction, OwnerPos, NetXPos, PlayerCount,HeaderOffsetY,HeadFoot, MessageFoot, PlayerBoxSizeY, BoxSpaceY, NameXPos, BoxTextOffsetY, OwnerOffset, ScoreXPos, KillsXPos, DeathsXPos, KDRXPos, BoxXPos, TitleYPos, BoxWidth;
    local float XL,YL, MaxScaling;
    local float netXL, MaxNamePos, LongestNameLength;
    local string playername[MAXPLAYERS], LongestName;
    local bool bNameFontReduction;
    local font ReducedFont;

    OwnerPRI = PlayerController(Owner).PlayerReplicationInfo;
    for (i=0; i<GRI.PRIArray.Length; i++)
    {
        PRI = GRI.PRIArray[i];
        if ( !PRI.bOnlySpectator && (!PRI.bIsSpectator || PRI.bWaitingPlayer) )
        {
            if ( PRI == OwnerPRI )
                OwnerOffset = i;
            PlayerCount++;
        }
    }
    PlayerCount = Min(PlayerCount,MAXPLAYERS);

    // Select best font size and box size to fit as many players as possible on screen
    Canvas.Font = HUDClass.static.GetMediumFontFor(Canvas);
    Canvas.StrLen("Test", XL, YL);
    BoxSpaceY = 0.25 * YL;
    PlayerBoxSizeY = 1.5 * YL;
    HeadFoot = 5*YL;
    MessageFoot = 1.5 * HeadFoot;
    if ( PlayerCount > (Canvas.ClipY - 1.5 * HeadFoot)/(PlayerBoxSizeY + BoxSpaceY) )
    {
        BoxSpaceY = 0.125 * YL;
        PlayerBoxSizeY = 1.25 * YL;
        if ( PlayerCount > (Canvas.ClipY - 1.5 * HeadFoot)/(PlayerBoxSizeY + BoxSpaceY) )
        {
            if ( PlayerCount > (Canvas.ClipY - 1.5 * HeadFoot)/(PlayerBoxSizeY + BoxSpaceY) )
                PlayerBoxSizeY = 1.125 * YL;
            if ( PlayerCount > (Canvas.ClipY - 1.5 * HeadFoot)/(PlayerBoxSizeY + BoxSpaceY) )
            {
                FontReduction++;
                Canvas.Font = GetSmallerFontFor(Canvas,FontReduction);
                Canvas.StrLen("Test", XL, YL);
                BoxSpaceY = 0.125 * YL;
                PlayerBoxSizeY = 1.125 * YL;
                HeadFoot = 5*YL;
                if ( PlayerCount > (Canvas.ClipY - HeadFoot)/(PlayerBoxSizeY + BoxSpaceY) )
                {
                    FontReduction++;
                    Canvas.Font = GetSmallerFontFor(Canvas,FontReduction);
                    Canvas.StrLen("Test", XL, YL);
                    BoxSpaceY = 0.125 * YL;
                    PlayerBoxSizeY = 1.125 * YL;
                    HeadFoot = 5*YL;
                    if ( (Canvas.ClipY >= 768) && (PlayerCount > (Canvas.ClipY - HeadFoot)/(PlayerBoxSizeY + BoxSpaceY)) )
                    {
                        FontReduction++;
                        Canvas.Font = GetSmallerFontFor(Canvas,FontReduction);
                        Canvas.StrLen("Test", XL, YL);
                        BoxSpaceY = 0.125 * YL;
                        PlayerBoxSizeY = 1.125 * YL;
                        HeadFoot = 5*YL;
                    }
                }
            }
        }
    }
    if ( Canvas.ClipX < 512 )
        PlayerCount = Min(PlayerCount, 1+(Canvas.ClipY - HeadFoot)/(PlayerBoxSizeY + BoxSpaceY) );
    else
        PlayerCount = Min(PlayerCount, (Canvas.ClipY - HeadFoot)/(PlayerBoxSizeY + BoxSpaceY) );
    if ( OwnerOffset >= PlayerCount )
        PlayerCount -= 1;

    if ( FontReduction > 2 )
        MaxScaling = 3;
    else
        MaxScaling = 2.125;
    PlayerBoxSizeY = FClamp((1+(Canvas.ClipY - 0.67 * MessageFoot))/PlayerCount - BoxSpaceY, PlayerBoxSizeY, MaxScaling * YL);

    bDisplayMessages = (PlayerCount <= (Canvas.ClipY - MessageFoot)/(PlayerBoxSizeY + BoxSpaceY));
    HeaderOffsetY = 3 * YL;
    BoxWidth = 0.9375 * Canvas.ClipX;
    BoxXPos = 0.5 * (Canvas.ClipX - BoxWidth);
    BoxWidth = Canvas.ClipX - 2*BoxXPos;
    NameXPos = BoxXPos + 0.0625 * BoxWidth;
    ScoreXPos = BoxXPos + 0.34 * BoxWidth;      // tier: left-aligned, wide for weapon names
    KillsXPos = BoxXPos + 0.625 * BoxWidth;
    DeathsXPos = BoxXPos + 0.6825 * BoxWidth;
    KDRXPos = BoxXPos + 0.7475 * BoxWidth;
    NetXPos = BoxXPos + 0.8125 * BoxWidth;

    // draw background boxes
    Canvas.Style = ERenderStyle.STY_Alpha;
    Canvas.DrawColor = HUDClass.default.WhiteColor * 0.5;
    for ( i=0; i<PlayerCount; i++ )
    {
        Canvas.SetPos(BoxXPos, HeaderOffsetY + (PlayerBoxSizeY + BoxSpaceY)*i);
        Canvas.DrawTileStretched( BoxMaterial, BoxWidth, PlayerBoxSizeY);
    }
    Canvas.Style = ERenderStyle.STY_Translucent;

    // draw title
    Canvas.Style = ERenderStyle.STY_Normal;
    DrawTitle(Canvas, HeaderOffsetY, (PlayerCount+1)*(PlayerBoxSizeY + BoxSpaceY), PlayerBoxSizeY);

    // Draw headers
    TitleYPos = HeaderOffsetY - 1.25*YL;

    Canvas.DrawColor = HUDClass.default.WhiteColor;
    Canvas.SetPos(NameXPos, TitleYPos);
    Canvas.DrawText(PlayerText,true);
    Canvas.SetPos(ScoreXPos, TitleYPos);
    Canvas.DrawText(TierText,true);
    DrawCentered(Canvas, KillsText, KillsXPos, TitleYPos);
    DrawCentered(Canvas, DeathsText, DeathsXPos, TitleYPos);
    DrawCentered(Canvas, KDRText, KDRXPos, TitleYPos);

    if ( PlayerCount <= 0 )
        return;

    // draw player names
    MaxNamePos = 0.9 * (ScoreXPos - NameXPos);
    for ( i=0; i<PlayerCount; i++ )
    {
        playername[i] = GRI.PRIArray[i].PlayerName;
        Canvas.StrLen(playername[i], XL, YL);
        if ( XL > FMax(LongestNameLength,MaxNamePos) )
        {
            LongestName = PlayerName[i];
            LongestNameLength = XL;
        }
    }
    if ( OwnerOffset >= PlayerCount )
    {
        playername[OwnerOffset] = GRI.PRIArray[OwnerOffset].PlayerName;
        Canvas.StrLen(playername[OwnerOffset], XL, YL);
        if ( XL > FMax(LongestNameLength,MaxNamePos) )
        {
            LongestName = PlayerName[i];
            LongestNameLength = XL;
        }
    }

    if ( LongestNameLength > 0 )
    {
        bNameFontReduction = true;
        Canvas.Font = GetSmallerFontFor(Canvas,FontReduction+1);
        Canvas.StrLen(LongestName, XL, YL);
        if ( XL > MaxNamePos )
        {
            Canvas.Font = GetSmallerFontFor(Canvas,FontReduction+2);
            Canvas.StrLen(LongestName, XL, YL);
            if ( XL > MaxNamePos )
                Canvas.Font = GetSmallerFontFor(Canvas,FontReduction+3);
        }
        ReducedFont = Canvas.Font;
    }

    for ( i=0; i<PlayerCount; i++ )
    {
        playername[i] = GRI.PRIArray[i].PlayerName;
        Canvas.StrLen(playername[i], XL, YL);
        if ( XL > MaxNamePos )
            playername[i] = left(playername[i], MaxNamePos/XL * len(PlayerName[i]));
    }
    if ( OwnerOffset >= PlayerCount )
    {
        playername[OwnerOffset] = GRI.PRIArray[OwnerOffset].PlayerName;
        Canvas.StrLen(playername[OwnerOffset], XL, YL);
        if ( XL > MaxNamePos )
            playername[OwnerOffset] = left(playername[OwnerOffset], MaxNamePos/XL * len(PlayerName[OwnerOffset]));
    }

    Canvas.Style = ERenderStyle.STY_Normal;
    Canvas.DrawColor = HUDClass.default.WhiteColor;
    Canvas.SetPos(0.5 * Canvas.ClipX, HeaderOffsetY + 4);
    BoxTextOffsetY = HeaderOffsetY + 0.5 * (PlayerBoxSizeY - YL);

    Canvas.DrawColor = HUDClass.default.WhiteColor;
    for ( i=0; i<PlayerCount; i++ )
        if ( i != OwnerOffset )
        {
            Canvas.SetPos(NameXPos, (PlayerBoxSizeY + BoxSpaceY)*i + BoxTextOffsetY);
            Canvas.DrawText(playername[i],true);
        }
    if ( bNameFontReduction )
        Canvas.Font = GetSmallerFontFor(Canvas,FontReduction);

    // draw tiers, kills, deaths and KDRs
    Canvas.DrawColor = HUDClass.default.WhiteColor;
    for ( i=0; i<PlayerCount; i++ )
        if ( i != OwnerOffset )
        {
            Canvas.SetPos(ScoreXPos, (PlayerBoxSizeY + BoxSpaceY)*i + BoxTextOffsetY);
            Canvas.DrawText(TierString(GRI.PRIArray[i]),true);
            DrawStats(Canvas, GRI.PRIArray[i], (PlayerBoxSizeY + BoxSpaceY)*i + BoxTextOffsetY, KillsXPos, DeathsXPos, KDRXPos);
        }

    // draw owner line
    if ( OwnerOffset >= PlayerCount )
    {
        OwnerPos = (PlayerBoxSizeY + BoxSpaceY)*PlayerCount + BoxTextOffsetY;
        // draw extra box
        Canvas.Style = ERenderStyle.STY_Alpha;
        Canvas.DrawColor = HUDClass.default.TurqColor * 0.5;
        Canvas.SetPos(BoxXPos, HeaderOffsetY + (PlayerBoxSizeY + BoxSpaceY)*PlayerCount);
        Canvas.DrawTileStretched( BoxMaterial, BoxWidth, PlayerBoxSizeY);
        Canvas.Style = ERenderStyle.STY_Normal;
    }
    else
        OwnerPos = (PlayerBoxSizeY + BoxSpaceY)*OwnerOffset + BoxTextOffsetY;

    Canvas.DrawColor = HUDClass.default.GoldColor;
    Canvas.SetPos(NameXPos, OwnerPos);
    if ( bNameFontReduction )
        Canvas.Font = ReducedFont;
    Canvas.DrawText(playername[OwnerOffset],true);
    if ( bNameFontReduction )
        Canvas.Font = GetSmallerFontFor(Canvas,FontReduction);
    Canvas.SetPos(ScoreXPos, OwnerPos);
    Canvas.DrawText(TierString(GRI.PRIArray[OwnerOffset]),true);
    DrawStats(Canvas, GRI.PRIArray[OwnerOffset], OwnerPos, KillsXPos, DeathsXPos, KDRXPos);

    ExtraMarking(Canvas, PlayerCount, OwnerOffset, NameXPos, PlayerBoxSizeY + BoxSpaceY, BoxTextOffsetY);

    if ( Level.NetMode == NM_Standalone )
        return;

    Canvas.StrLen(NetText, NetXL, YL);
    Canvas.DrawColor = HUDClass.default.WhiteColor;
    Canvas.SetPos(NetXPos + 0.5*NetXL, TitleYPos);
    Canvas.DrawText(NetText,true);

    for ( i=0; i<GRI.PRIArray.Length; i++ )
        PRIArray[i] = GRI.PRIArray[i];
    DrawNetInfo(Canvas,FontReduction,HeaderOffsetY,PlayerBoxSizeY,BoxSpaceY,BoxTextOffsetY,OwnerOffset,PlayerCount,NetXPos);
    DrawMatchID(Canvas,FontReduction);
}

defaultproperties
{
    TierText="TIER"
    KillsText="K"
    DeathsText="D"
    KDRText="KDR"
    WinnerText="WINNER"
    FragLimit="TIERS:"
}
