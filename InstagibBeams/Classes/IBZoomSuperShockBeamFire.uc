//==============================================================================
//  Zoom instagib rifle fire through IBUtil.FireBeam: piercing players (with
//  bPierce, whatever the stock bAllowMultiHit says), drawn as one beam in the
//  team's or the set colour. Stock pierces too, but spawns a beam per victim.
//  Its damage types mark its kills for the shock overlay in that colour
//  (IBShockHit).
//==============================================================================

class IBZoomSuperShockBeamFire extends ZoomSuperShockBeamFire;

// players one shot can pierce, a safety cap
var int MaxPierces;

// DamageType's, from a blue player's beam (IBUtil.BeamSlot)
var class<DamageType> BlueDamageType;

function DoTrace(vector Start, rotator Dir)
{
    class'IBUtil'.static.FireBeam(self, Start, Dir, MaxPierces, BlueDamageType);
}

defaultproperties
{
    MaxPierces=16
    DamageType=Class'InstagibBeams.IBZoomBeamDamage'
    BlueDamageType=Class'InstagibBeams.IBZoomBeamDamageBlue'
}
