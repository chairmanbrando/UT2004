//==============================================================================
//  The Lightning Gun bolt's crackle at a player it pierced (SniperFireHeavy):
//  a short stretch of bolt ending at the hit, so each victim gets the flare
//  the bolt's end has, plus its impact sound there. The main bolt is one line,
//  muzzle to where the shot stopped, so it only ends at the last hit.
//
//  NewLightningBolt.PostNetBeginPlay moves a bolt's start to the shooter's
//  third-person gun for anyone not seeing through their eyes, which would
//  stretch this back to the shooter; this skips that.
//==============================================================================

class LightningHitBolt extends BigLightningBolt;

simulated function PostNetBeginPlay()
{
}

defaultproperties
{
    mStartParticles=12
    mMaxParticles=12
}
