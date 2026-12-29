//==============================================================================
//  A soft, permanent glow on every living player model, in the colour of its
//  skin (red or blue team skin, as stock records it in xPawn.TeamSkin, so
//  DMTeamSkinInfo's outside team games too; white without one), to make
//  players easier to see
//  without bright skins. It's the UDamage glow (same swirl, same panning) at
//  60% of its brightness in team games, 30% outside them: overlays are drawn
//  additively and can't be tinted at runtime, so the colour and strength are
//  baked into the textures (Textures\MakeTeamGlow.ps1 makes them).
//  (An overlay Shader with OutputBlending OB_Modulate, to tint without
//  brightening, draws the whole model see-through instead.)
//  As UDamage Reward v2's UDamageGlowInteraction does: just before each frame
//  is drawn, each pawn gets the glow as its OverlayMaterial, and right after
//  it's put back. Nothing the server sends is changed (a material made in
//  code would replicate as None).
//  A pawn already showing an overlay (a hit flash, spawn protection, UDamage
//  Reward v2's UDamage glow), or whose weapon shows one (stock UDamage), keeps
//  that instead, as do invisible, dead and de-res'ing ones.
//  Added by TeamGlowInfo, which keeps bEnabled in step with the server's
//  setting; removed on level change.
//==============================================================================

class TeamGlowInteraction extends Interaction;

#exec TEXTURE IMPORT NAME=TeamGlowRed FILE=Textures\TeamGlowRed.tga MIPS=On
#exec TEXTURE IMPORT NAME=TeamGlowBlue FILE=Textures\TeamGlowBlue.tga MIPS=On
#exec TEXTURE IMPORT NAME=TeamGlowWhite FILE=Textures\TeamGlowWhite.tga MIPS=On

struct SwapRecord
{
    var Actor A;
    var Material Old;	// put back if A still shows Shown
    var Material Shown;
    var float OldCounter;
};

var Material RedGlow, BlueGlow, WhiteGlow;
var array<SwapRecord> Swapped;
var bool bEnabled;      // off: no glow drawn ("mutate glow")

function Init()
{
    RedGlow = MakeGlow(Texture'TeamGlowRed');
    BlueGlow = MakeGlow(Texture'TeamGlowBlue');
    WhiteGlow = MakeGlow(Texture'TeamGlowWhite');
}

// The stock UDamage glow (XGameShaders.PlayerShaders.WeaponUDamageShader) with
// Tex in place of its texture. Every stock overlay is a Shader with only a
// panning plain texture as Specular, masked by its SpecularityMask; anything
// else misdraws (see UDamage Reward v2's DefensiveUDamageMaterials).
function Material MakeGlow(Texture Tex)
{
    local Shader Stock, S;
    local TexPanner StockPanner, Panner;

    Stock = Shader(DynamicLoadObject("XGameShaders.PlayerShaders.WeaponUDamageShader", class'Shader', true));
    if ( Stock == None )
        return None;
    StockPanner = TexPanner(Stock.Specular);

    Panner = new class'TexPanner';
    Panner.Material = Tex;
    if ( StockPanner != None )
    {
        Panner.PanDirection = StockPanner.PanDirection;
        Panner.PanRate = StockPanner.PanRate;
    }

    S = new class'Shader';
    S.Specular = Panner;
    S.SpecularityMask = Stock.SpecularityMask;
    return S;
}

function Swap(Actor A, Material Shown)
{
    local int i;

    i = Swapped.Length;
    Swapped.Length = i + 1;
    Swapped[i].A = A;
    Swapped[i].Old = A.OverlayMaterial;
    Swapped[i].Shown = Shown;
    Swapped[i].OldCounter = A.ClientOverlayCounter;
    A.OverlayMaterial = Shown;
    // in case drawing an overlay needs time left on it
    A.ClientOverlayCounter = FMax(A.ClientOverlayCounter, 1.0);
}

// P's glow, or None to leave it be
function Material GlowFor(xPawn P)
{
    local int i;

    if ( P.bTearOff || P.bDeleteMe || P.bDeRes || P.bInvis || P.bHidden
        || P.OverlayMaterial != None || P.PlayerReplicationInfo == None )
        return None;
    // stock UDamage marks the holder's weapon models
    for ( i = 0; i < P.Attached.Length; i++ )
        if ( WeaponAttachment(P.Attached[i]) != None && P.Attached[i].OverlayMaterial != None )
            return None;

    // the skin's colour, as set (SpeciesType.SetTeamSkin records it; 255 for
    // no team skin)
    if ( P.TeamSkin == 0 )
        return RedGlow;
    if ( P.TeamSkin == 1 )
        return BlueGlow;
    return WhiteGlow;
}

function PreRender(Canvas Canvas)
{
    local PlayerController PC;
    local xPawn P;
    local Material Glow;

    Swapped.Length = 0;
    if ( !bEnabled || ViewportOwner == None )
        return;
    PC = ViewportOwner.Actor;
    if ( PC == None )
        return;

    foreach PC.DynamicActors(class'xPawn', P)
    {
        Glow = GlowFor(P);
        if ( Glow != None )
            Swap(P, Glow);
    }
}

function PostRender(Canvas Canvas)
{
    local int i;

    for ( i = Swapped.Length - 1; i >= 0; i-- )
        if ( Swapped[i].A != None && Swapped[i].A.OverlayMaterial == Swapped[i].Shown )
        {
            Swapped[i].A.OverlayMaterial = Swapped[i].Old;
            Swapped[i].A.ClientOverlayCounter = Swapped[i].OldCounter;
        }
    Swapped.Length = 0;
}

event NotifyLevelChange()
{
    Swapped.Length = 0;
    Master.RemoveInteraction(self);
}

defaultproperties
{
    bVisible=True
    bEnabled=True
}
