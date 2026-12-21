//==============================================================================
//  Minigun primary whose bullets pass through shock balls (HitscanUtil).
//==============================================================================

class MinigunFirePass extends MinigunFire;

function DoTrace(vector Start, rotator Dir)
{
    class'HitscanUtil'.static.InstantDoTrace(self, Start, Dir);
}

defaultproperties
{
    DamageMin=8
    DamageMax=8
}
