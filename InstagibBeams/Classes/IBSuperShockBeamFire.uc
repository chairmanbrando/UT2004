//==============================================================================
//  Instagib rifle fire through IBUtil.FireBeam: piercing players (with
//  bPierce), drawn as one beam in the team's or the set colour. Its damage
//  types mark its kills for the shock overlay in that colour (IBShockHit).
//==============================================================================

class IBSuperShockBeamFire extends SuperShockBeamFire;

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
    DamageType=Class'InstagibBeams.IBBeamDamage'
    BlueDamageType=Class'InstagibBeams.IBBeamDamageBlue'
}
