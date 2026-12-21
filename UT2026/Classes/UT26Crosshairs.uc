//==============================================================================
//  Extra crosshairs for the settings list: the stock dot and Cross (1) with a
//  black outline, for contrast. The HUD tints crosshairs with the crosshair color, so the
//  white core takes that color while the black ring stays black. Textures are
//  64x64 (the HUD draws crosshairs from a fixed 64x64 region).
//
//  The crosshair list is sorted by name, and per-weapon crosshair choices are
//  saved as positions in it, so these are named to sort after every stock one
//  ("Triad (3)") and leave existing choices pointing at the same crosshairs.
//==============================================================================

class UT26Crosshairs extends CrosshairPack;

#exec TEXTURE IMPORT NAME=DotOutline1 FILE=Textures\DotOutline1.tga GROUP=Crosshairs MIPS=OFF ALPHA=1 LODSET=5
#exec TEXTURE IMPORT NAME=DotOutline2 FILE=Textures\DotOutline2.tga GROUP=Crosshairs MIPS=OFF ALPHA=1 LODSET=5
#exec TEXTURE IMPORT NAME=CrossOutline1 FILE=Textures\CrossOutline1.tga GROUP=Crosshairs MIPS=OFF ALPHA=1 LODSET=5
#exec TEXTURE IMPORT NAME=CrossOutline2 FILE=Textures\CrossOutline2.tga GROUP=Crosshairs MIPS=OFF ALPHA=1 LODSET=5

defaultproperties
{
    Crosshair(0)=(FriendlyName="UT2026 Dot Outline (1)",CrosshairTexture=Texture'UT2026.Crosshairs.DotOutline1')
    Crosshair(1)=(FriendlyName="UT2026 Dot Outline (2)",CrosshairTexture=Texture'UT2026.Crosshairs.DotOutline2')
    Crosshair(2)=(FriendlyName="UT2026 Outlined Cross (1)",CrosshairTexture=Texture'UT2026.Crosshairs.CrossOutline1')
    Crosshair(3)=(FriendlyName="UT2026 Outlined Cross (2)",CrosshairTexture=Texture'UT2026.Crosshairs.CrossOutline2')
}
