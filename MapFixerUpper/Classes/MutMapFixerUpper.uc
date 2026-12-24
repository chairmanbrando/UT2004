//==============================================================================
//  Map Fixer-Upper: small fixes for things in stock and older maps that look
//  wrong, each its own setting. The fixes are done wherever the map is drawn:
//  the server unless it's dedicated, and every client (MapFixerUpperInfo,
//  which carries the settings), so the package is sent to clients
//  (bAddToServerPackages).
//  - Weapon bases (bWeaponBases): maps carried over from UT2003 whose weapon
//    bases were switched to UT2004's mesh (NewWeaponBase, or the editor's
//    NewPickupBases) but kept the old base's texture (xWeaponBase's Skins,
//    which NewWeaponBase inherits) show the new mesh in the old texture.
//    Emptying Skins lets the mesh use its own.
//  - Calm water (bCalmWater): fluid surfaces (FluidSurfaceInfo) no longer
//    ripple when shot or moved through, which on many maps throws the whole
//    surface into spikes. Their own gentle motion and effects are kept.
//  - Water splashes (bWaterSplashes): shock beams and lightning bolts splash
//    where they cross water, as minigun and assault rifle bullets already do,
//    and projectiles splash entering water surfaces, as they do water volumes.
//==============================================================================

class MutMapFixerUpper extends Mutator;

var config bool bWeaponBases;
var config bool bCalmWater;
var config bool bWaterSplashes;
var localized string BasesText, BasesDesc, WaterText, WaterDesc, SplashText, SplashDesc;

event PostBeginPlay()
{
    local MapFixerUpperInfo I;

    Super.PostBeginPlay();
    if ( bDeleteMe )
        return;
    I = Spawn(class'MapFixerUpperInfo');
    I.bWeaponBases = bWeaponBases;
    I.bCalmWater = bCalmWater;
    I.bWaterSplashes = bWaterSplashes;
    if ( Level.NetMode != NM_DedicatedServer )
        I.FixMap();
}

static function FillPlayInfo(PlayInfo PlayInfo)
{
    Super.FillPlayInfo(PlayInfo);
    PlayInfo.AddSetting(default.RulesGroup, "bWeaponBases", default.BasesText, 0, 1, "Check");
    PlayInfo.AddSetting(default.RulesGroup, "bCalmWater", default.WaterText, 0, 1, "Check");
    PlayInfo.AddSetting(default.RulesGroup, "bWaterSplashes", default.SplashText, 0, 1, "Check");
}

static event string GetDescriptionText(string PropName)
{
    switch ( PropName )
    {
        case "bWeaponBases":    return default.BasesDesc;
        case "bCalmWater":      return default.WaterDesc;
        case "bWaterSplashes":   return default.SplashDesc;
    }
    return Super.GetDescriptionText(PropName);
}

defaultproperties
{
    bWeaponBases=True
    bCalmWater=True
    bWaterSplashes=True
    BasesText="Fix Weapon Base Textures"
    BasesDesc="Weapon bases that got the UT2004 model but kept the old texture get the model's own."
    WaterText="Calm Water Surfaces"
    WaterDesc="Water surfaces don't ripple when shot or moved through. Their own gentle motion is kept."
    SplashText="Water Splashes"
    SplashDesc="Shock beams, lightning bolts and projectiles splash where they hit water, as minigun and assault rifle bullets do."
    bAddToServerPackages=True
    FriendlyName="Map Fixer-Upper"
    Description="Fixes small things in maps that look wrong: weapon base textures, overreacting water, shots that don't splash. Details: https://github.com/chairmanbrando/UT2004/blob/main/MapFixerUpper/README.md"
    GroupName="MapFixerUpper"
}