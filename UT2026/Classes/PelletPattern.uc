//==============================================================================
//  The fixed spread pattern shared by the shotgun (AssaultShotgunFire) and the
//  Flak Cannon (FlakFireFast): one at the aim, about a third of the rest in an
//  inner ring at InnerScale of the spread, and the others in an outer ring at
//  the full spread (9: 1 + 3 + 5; 16: 1 + 5 + 10). The outer ring starts
//  straight up, the inner one offset half a step to sit between; the whole
//  pattern then turned by Roll (radians). Each weapon passes its own spread.
//==============================================================================

class PelletPattern extends Object;

// Pellet i of Count around Dir. ConeSpread is the outer ring's radius as the
// tangent of its angle.
static function vector PatternDir(vector Dir, float ConeSpread, float InnerScale, int i, int Count, float Roll)
{
    local vector X, Y, Z;
    local int Inner, Outer;
    local float R, A;

    if ( i == 0 || Count < 2 )
        return Dir;
    Inner = Round((Count - 1) / 3.0);
    Outer = Count - 1 - Inner;
    if ( Outer < 1 )
    {
        Outer = Inner;
        Inner = 0;
    }

    i--;
    if ( i < Inner )
    {
        R = ConeSpread * InnerScale;
        A = Roll + 1.570796 + 3.141593 / Outer + 6.283185 * i / Inner;
    }
    else
    {
        R = ConeSpread;
        A = Roll + 1.570796 + 6.283185 * (i - Inner) / Outer;
    }
    GetAxes(rotator(Dir), X, Y, Z);
    return Normal(X + R * (Cos(A) * Y + Sin(A) * Z));
}
