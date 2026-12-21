//==============================================================================
//  Landing on someone's head (stock: Crushed, from Pawn.BaseChange), swapped
//  in by UT2026Rules so a stomp kill has its own message. A kind of Crushed,
//  so anything checking for that (DamageNumbers' boing) still knows it.
//==============================================================================

class DamTypeStomp extends Crushed
    abstract;

defaultproperties
{
    DeathString="%o got stomped by %k."
}
