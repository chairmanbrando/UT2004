//==============================================================================
//  Minigun alt-fire whose bullets pass through shock balls (HitscanUtil).
//==============================================================================

class MinigunAltFirePass extends MinigunAltFire;

function DoTrace(vector Start, rotator Dir)
{
    class'HitscanUtil'.static.InstantDoTrace(self, Start, Dir);
}

defaultproperties
{
    DamageMin=16
    DamageMax=16
}
