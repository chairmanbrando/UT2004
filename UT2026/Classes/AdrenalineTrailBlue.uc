//==============================================================================
//  AdrenalineTrail in blue, shown by AdrenalineSpeed on players moving faster
//  than its BlueTrailSpeed. The texture is the stock yellow SpeedTrailTex with
//  its colour channels rearranged; tinting the yellow one would only give a
//  dim blue.
//==============================================================================

class AdrenalineTrailBlue extends AdrenalineTrail;

#exec TEXTURE IMPORT NAME=SpeedTrailBlue FILE=Textures\SpeedTrailBlue.tga GROUP=Effects

defaultproperties
{
    Skins(0)=Texture'UT2026.Effects.SpeedTrailBlue'
}
