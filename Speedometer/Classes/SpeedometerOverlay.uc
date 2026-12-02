//==============================================================================
//  HUD readout of the viewed pawn's speed, in Unreal units per second: its
//  horizontal (2D) and full (3D) speed, each with the highest it reached
//  over the last second of real time beside it. Stock run speed is 440.
//  Bottom left, just right of the health box and centred on it, following
//  the HUD scale, in the gap before the weapon bar (on a 4:3 screen at HUD
//  scale 1 there's none, and this overlaps the bar's first slot).
//  Drawn by the HUD with the rest of its overlays, so it hides along with the
//  HUD and the scoreboard, and follows whoever you're spectating. Hidden once
//  the match (or a round) has ended.
//==============================================================================

class SpeedometerOverlay extends HudOverlay;

struct SpeedSample
{
    var float Time;
    var float Speed2D, Speed3D;
};

var array<SpeedSample> Samples;    // this frame's and the last second's, oldest first
var Pawn SampledPawn;
var float MaxWindow;      // seconds of real time the max columns cover
// The health box's size at 640x480 and HUD scale 1 (166x53 texels at
// TextureScale 0.53), and the space left beside it
var float HealthWidth, HealthHeight, Gap;

simulated function Render(Canvas C)
{
    local HUD H;
    local Pawn P;
    local vector Horiz;
    local float XL, YL, X, Y, ValueX, MaxX, Max2D, Max3D;
    local int i;

    H = HUD(Owner);
    if ( H == None || H.PawnOwner == None )
        return;
    // none once the match or round is over (PlayerController's GameEnded and
    // RoundEnded states, which the server puts clients in too)
    if ( H.PlayerOwner != None && (H.PlayerOwner.IsInState('GameEnded') || H.PlayerOwner.IsInState('RoundEnded')) )
        return;
    P = H.PawnOwner;

    Horiz = P.Velocity;
    Horiz.Z = 0;

    // game time runs at TimeDilation, so a real second is that many game seconds
    if ( P != SampledPawn )
    {
        Samples.Length = 0;
        SampledPawn = P;
    }
    i = Samples.Length;
    Samples.Length = i + 1;
    Samples[i].Time = Level.TimeSeconds;
    Samples[i].Speed2D = VSize(Horiz);
    Samples[i].Speed3D = VSize(P.Velocity);
    while ( Samples.Length > 1 && Level.TimeSeconds - Samples[0].Time > MaxWindow * Level.TimeDilation )
        Samples.Remove(0, 1);
    for ( i = 0; i < Samples.Length; i++ )
    {
        Max2D = FMax(Max2D, Samples[i].Speed2D);
        Max3D = FMax(Max3D, Samples[i].Speed3D);
    }

    C.Font = H.GetFontSizeIndex(C, -2);
    C.Style = ERenderStyle.STY_Alpha;

    // just right of the health box (HudCDeathmatch.DrawHudPassA), whose
    // sprites are sized in texels * TextureScale * ResScaleY * HudScale (by
    // the screen's height, both ways, so widescreen doesn't stretch them),
    // and centred on it; at the left edge when it's hidden
    if ( HudCDeathmatch(H) != None && H.bShowPersonalInfo )
        X = (HealthWidth + Gap) * H.ResScaleY * H.HudScale;
    else
        X = Gap * H.ResScaleY;
    C.TextSize("3D  ", XL, YL);
    ValueX = X + XL;
    C.TextSize("00000  ", XL, YL);
    MaxX = ValueX + XL;
    Y = C.ClipY - 0.5 * HealthHeight * H.ResScaleY * H.HudScale - YL;

    // rounded (Round gives a float, so int after): a walk's speed is clamped
    // to 440 in float maths, landing a hair either side of it, which
    // truncating would show as 439 or 440
    C.DrawColor = class'Canvas'.static.MakeColor(255, 255, 255, 220);
    C.SetPos(X, Y);
    C.DrawText("2D");
    C.SetPos(ValueX, Y);
    C.DrawText(int(Round(Samples[Samples.Length - 1].Speed2D)));
    C.SetPos(X, Y + YL);
    C.DrawText("3D");
    C.SetPos(ValueX, Y + YL);
    C.DrawText(int(Round(Samples[Samples.Length - 1].Speed3D)));

    C.DrawColor = class'Canvas'.static.MakeColor(180, 180, 180, 200);
    C.SetPos(MaxX, Y);
    C.DrawText(int(Round(Max2D)));
    C.SetPos(MaxX, Y + YL);
    C.DrawText(int(Round(Max3D)));

    // C.DrawColor = class'Canvas'.static.MakeColor(180, 180, 180, 200);
    // C.SetPos(X, Y + 2 * YL);
    // C.DrawText("Vertical "$int(P.Velocity.Z));
}

defaultproperties
{
    MaxWindow=1.000000
    HealthWidth=88.000000
    HealthHeight=28.000000
    Gap=6.000000
}
