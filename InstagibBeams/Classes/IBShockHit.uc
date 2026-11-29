//==============================================================================
//  The shock overlay on a player killed by our beams, in the beam's colour:
//  stock's ShockHitShader is purple. One of these per level, on each machine
//  that draws (Get); not on a dedicated server.
//  An overlay only draws over the body's skin as a Shader like stock's, with
//  the effect as Specular, a plain texture through texture modifiers, masked
//  by stock's SpecularityMask. Anything else there misdraws: a FinalBlend
//  replaces the skin, a ColorModifier's tint is ignored, a Combiner draws
//  nothing. So the colour goes in the texture itself: a ScriptedTexture per
//  slot, white lightning (Textures\WhiteShockHit.tga, from
//  MakeTintTextures.ps1) painted onto black in the slot's colour
//  (RenderTexture), then panned and jittered as stock's ripple is.
//  Two slots: 0 for red, no team and the Beam Colour setting, 1 for blue
//  (IBUtil.BeamSlot). A slot's colour is set by each beam that arrives
//  (IBTintedBeam), so a custom colour, only known to the server, reaches
//  clients too; a corpse already showing it takes the new colour.
//  Our damage types (IBBeamDamage and the rest) keep stock's overlay, which
//  xPawn puts on the corpse; each tick a corpse killed by one gets its slot's
//  overlay instead (Tick), for the time stock's had left. Kept to this level's
//  actors, not class defaults, so nothing holds on to the level after it.
//==============================================================================

class IBShockHit extends Info;

#exec TEXTURE IMPORT NAME=WhiteShockHitTex FILE=Textures\WhiteShockHit.tga MIPS=On

var ScriptedTexture Tex[2];
var Shader Shaders[2];
var color Colors[2];
var Material StockOverlay;

// the veins' movement, as stock's ripple: a pan, jittered
var rotator PanDir;
var float PanRate;
var float JitterRate, JitterAmplitude;

// how far a bright colour's lifted toward white (SetColor), 0-1
var float WhiteLift;

// this level's, made on first use; None on a dedicated server
static function IBShockHit Get(Actor A)
{
    local IBShockHit S;

    if ( A == None || A.Level.NetMode == NM_DedicatedServer )
        return None;
    foreach A.DynamicActors(class'IBShockHit', S)
        return S;
    return A.Spawn(class'IBShockHit');
}

function PostBeginPlay()
{
    local color C;

    Super.PostBeginPlay();
    StockOverlay = class'DamTypeSuperShockBeam'.default.DamageOverlayMaterial;
    MakeOverlay(0);
    MakeOverlay(1);
    SetColor(0, class'IBUtil'.default.RedTeamColor);
    SetColor(1, class'IBUtil'.default.BlueTeamColor);
    // offline or hosting, the setting's ours; a client's waits for a beam
    if ( Level.NetMode != NM_Client && class'IBUtil'.static.CustomColor(C) )
        SetColor(0, C);
}

function MakeOverlay(int Slot)
{
    local TexPanner Pan;
    local TexOscillator Jitter;

    Tex[Slot] = ScriptedTexture(Level.ObjectPool.AllocateObject(class'ScriptedTexture'));
    Tex[Slot].SetSize(256, 256);
    Tex[Slot].Client = self;

    Pan = new(None) class'TexPanner';
    Pan.Material = Tex[Slot];
    Pan.PanDirection = PanDir;
    Pan.PanRate = PanRate;

    Jitter = new(None) class'TexOscillator';
    Jitter.Material = Pan;
    Jitter.UOscillationType = OT_Jitter;
    Jitter.VOscillationType = OT_Jitter;
    Jitter.UOscillationRate = JitterRate;
    Jitter.VOscillationRate = JitterRate;
    Jitter.UOscillationAmplitude = JitterAmplitude;
    Jitter.VOscillationAmplitude = JitterAmplitude;
    Jitter.UOscillationPhase = 0.5;
    Jitter.VOscillationPhase = 0.5;

    Shaders[Slot] = new(None) class'Shader';
    Shaders[Slot].Specular = Jitter;
    if ( Shader(StockOverlay) != None )
    {
        Shaders[Slot].Diffuse = Shader(StockOverlay).Diffuse;
        Shaders[Slot].SpecularityMask = Shader(StockOverlay).SpecularityMask;
    }
}

// A colour scaled to full strength, as the scorch mark's is, then lifted
// toward white by WhiteLift: a pure colour lights one channel where stock's
// purple lights two, so would look dimmer. The lightning's added to the skin,
// so a dark colour stays faint; it's left as is.
function SetColor(byte Slot, color C)
{
    local float Scale;

    if ( Slot > 1 || Tex[Slot] == None )
        return;
    Scale = 255.0 / Max(1, Max(C.R, Max(C.G, C.B)));
    if ( Max(C.R, Max(C.G, C.B)) >= class'IBTintedBeam'.default.DarkLimit )
    {
        C.R = Min(255, C.R * Scale * (1 - WhiteLift) + 255 * WhiteLift);
        C.G = Min(255, C.G * Scale * (1 - WhiteLift) + 255 * WhiteLift);
        C.B = Min(255, C.B * Scale * (1 - WhiteLift) + 255 * WhiteLift);
    }
    C.A = 255;
    if ( C == Colors[Slot] )
        return;
    Colors[Slot] = C;
    Tex[Slot].Revision++;
}

// a slot's veins in its colour, on black (added to the skin: nothing)
simulated event RenderTexture(ScriptedTexture T)
{
    local int Slot;
    local color Black;

    if ( T == Tex[1] )
        Slot = 1;
    Black.A = 255;
    T.DrawTile(0, 0, T.USize, T.VSize, 0, 0, 1, 1, Texture'Engine.WhiteTexture', Black);
    T.DrawTile(0, 0, T.USize, T.VSize, 0, 0, 256, 256, Texture'InstagibBeams.WhiteShockHitTex', Colors[Slot]);
}

function Tick(float DeltaTime)
{
    local xPawn P;
    local int Slot;

    if ( StockOverlay == None )
        return;
    foreach DynamicActors(class'xPawn', P)
    {
        if ( P.OverlayMaterial != StockOverlay || P.HitDamageType == None )
            continue;
        if ( ClassIsChildOf(P.HitDamageType, class'IBBeamDamageBlue') || ClassIsChildOf(P.HitDamageType, class'IBZoomBeamDamageBlue') )
            Slot = 1;
        else if ( ClassIsChildOf(P.HitDamageType, class'IBBeamDamage') || ClassIsChildOf(P.HitDamageType, class'IBZoomBeamDamage') )
            Slot = 0;
        else
            continue;
        P.OverlayMaterial = Shaders[Slot];
    }
}

function Destroyed()
{
    local int i;

    for ( i = 0; i < 2; i++ )
        if ( Tex[i] != None )
        {
            Tex[i].Client = None;
            Level.ObjectPool.FreeObject(Tex[i]);
            Tex[i] = None;
        }
    Super.Destroyed();
}

defaultproperties
{
    PanDir=(Yaw=16384)
    PanRate=-0.100000
    JitterRate=10.000000
    JitterAmplitude=1.000000
    WhiteLift=0.250000
    RemoteRole=ROLE_None
}
