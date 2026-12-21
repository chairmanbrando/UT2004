//==============================================================================
//  A head stomp at full tilt, shield first: landing on someone at
//  StompBoostSpeed or faster, looking nearly straight down with the Shield
//  Gun's shield up, gibs them (UT2026Rules.Restomp). A kind of DamTypeStomp,
//  and so of Crushed, for anything checking for those (DamageNumbers' boing).
//==============================================================================

class DamTypePancake extends DamTypeStomp
    abstract;

defaultproperties
{
    DeathString="%k pancaked %o!"
    bAlwaysGibs=True
}
