//==============================================================================
//  Spawned by UT2026Mutator in Double Domination; replicated to every client,
//  where it fixes the point icons' colours for anyone not on a team.
//
//  The stock dom HUDs (HudCDoubleDomination, HudBDoubleDomination) sort each
//  point into "held by friendly" or "held by enemy", then tint it from the
//  viewer's team colour set. With no team, red counts as friendly, but the
//  colours come from blue's set (spectators get the blue HUD), so a red point
//  shows blue and a blue one red. This tints those two states red and blue
//  outright while you have no team, and hides the "enemy holds it" pulse,
//  which would land on every blue point. On a team the stock tints come back.
//==============================================================================

class DomHudFix extends ReplicationInfo;

simulated function Tick(float DeltaTime)
{
    local PlayerController PC;
    local HudCDoubleDomination HC;
    local HudBDoubleDomination HB;
    local bool bNoTeam;
    local Color Red, Blue;
    local int i;

    if ( Level.NetMode == NM_DedicatedServer )
    {
        Disable('Tick');
        return;
    }

    PC = Level.GetLocalPlayerController();
    if ( PC == None || PC.myHUD == None )
        return;
    bNoTeam = PC.PlayerReplicationInfo == None || PC.PlayerReplicationInfo.Team == None;

    HC = HudCDoubleDomination(PC.myHUD);
    if ( HC != None )
    {
        for ( i = 0; i < 2; i++ )
        {
            HC.Points[i].Widgets[1].Tints[0] = class'HudCDoubleDomination'.default.Points[i].Widgets[1].Tints[0];
            HC.Points[i].Widgets[1].Tints[1] = class'HudCDoubleDomination'.default.Points[i].Widgets[1].Tints[1];
            HC.Points[i].Widgets[2].Tints[0] = class'HudCDoubleDomination'.default.Points[i].Widgets[2].Tints[0];
            HC.Points[i].Widgets[2].Tints[1] = class'HudCDoubleDomination'.default.Points[i].Widgets[2].Tints[1];
            HC.FlagHeldWidgets[i].Tints[0] = class'HudCDoubleDomination'.default.FlagHeldWidgets[i].Tints[0];
            HC.FlagHeldWidgets[i].Tints[1] = class'HudCDoubleDomination'.default.FlagHeldWidgets[i].Tints[1];
            if ( bNoTeam )
            {
                // the friendly state's red-team tint is red, its blue-team tint blue
                Red = HC.Points[i].Widgets[1].Tints[0];
                Blue = HC.Points[i].Widgets[1].Tints[1];
                HC.Points[i].Widgets[1].Tints[1] = Red;
                HC.Points[i].Widgets[2].Tints[0] = Blue;
                HC.Points[i].Widgets[2].Tints[1] = Blue;
                HC.FlagHeldWidgets[i].Tints[0].A = 0;
                HC.FlagHeldWidgets[i].Tints[1].A = 0;
            }
        }
        return;
    }

    HB = HudBDoubleDomination(PC.myHUD);
    if ( HB != None )
    {
        for ( i = 0; i < 2; i++ )
        {
            HB.Points[i].Widgets[1].Tints[0] = class'HudBDoubleDomination'.default.Points[i].Widgets[1].Tints[0];
            HB.Points[i].Widgets[1].Tints[1] = class'HudBDoubleDomination'.default.Points[i].Widgets[1].Tints[1];
            HB.Points[i].Widgets[2].Tints[0] = class'HudBDoubleDomination'.default.Points[i].Widgets[2].Tints[0];
            HB.Points[i].Widgets[2].Tints[1] = class'HudBDoubleDomination'.default.Points[i].Widgets[2].Tints[1];
            if ( bNoTeam )
            {
                Red = HB.Points[i].Widgets[1].Tints[0];
                Blue = HB.Points[i].Widgets[1].Tints[1];
                HB.Points[i].Widgets[1].Tints[1] = Red;
                HB.Points[i].Widgets[2].Tints[0] = Blue;
                HB.Points[i].Widgets[2].Tints[1] = Blue;
            }
        }
    }
}
