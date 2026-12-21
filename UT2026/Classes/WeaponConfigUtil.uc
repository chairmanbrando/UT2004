//==============================================================================
//  Weapon config (priority, crosshair, fire mode swap, old mesh) is saved per
//  class, so a subclass would read its own empty User.ini section and lose the
//  player's settings. UT2026 weapons copy them from the stock class instead.
//  Called before Weapon.PostBeginPlay, which reads bUseOldWeaponMesh.
//==============================================================================

class WeaponConfigUtil extends Object;

static function CopyConfig(Weapon W, class<Weapon> From)
{
    W.bUseOldWeaponMesh = From.default.bUseOldWeaponMesh;
    W.ExchangeFireModes = From.default.ExchangeFireModes;
    W.Priority = From.default.Priority;
    W.CustomCrosshair = From.default.CustomCrosshair;
    W.CustomCrossHairColor = From.default.CustomCrossHairColor;
    W.CustomCrossHairScale = From.default.CustomCrossHairScale;
    W.CustomCrossHairTextureName = From.default.CustomCrossHairTextureName;
}
