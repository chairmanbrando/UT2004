//==============================================================================
//  Classic Sniper Rifle ricochet tracer (Ricochet Sniper Shots): SniperTrail
//  from where the shot bounced, not the shooter's muzzle. Players it passes
//  close to still hear it whiz. Spawned by ClassicSniperFireHeavy.
//  A quarter as bright as the first leg (mColorRange tints it, and it's drawn
//  additively), so that leg, which leads back to the shooter, stands out more.
//==============================================================================

class RicochetTrail extends SniperTrail;

simulated function SpawnEffects()
{
    local PlayerController PC;
    local vector Start, Dir, LinePos;

    Start = Location;
    PC = Level.GetLocalPlayerController();
    if ( PC != None && PC.Pawn != None )
    {
        Dir = Normal(mSpawnVecA - Start);
        LinePos = Start + (Dir Dot (PC.Pawn.Location - Start)) * Dir;
        if ( (Dir Dot (PC.Pawn.Location - Start)) > 0 && VSize(PC.Pawn.Location - LinePos) < 150 )
        {
            SetLocation(LinePos);
            if ( FRand() < 0.5 )
                PlaySound(sound'Impact3Snd',,,, 80);
            else
                PlaySound(sound'Impact7Snd',,,, 80);
            SetLocation(Start);
        }
    }

    if ( HitNormal != vect(0,0,0) && EffectIsRelevant(mSpawnVecA + HitNormal * 2, false) )
        SpawnHitEffect();
}

defaultproperties
{
    mColorRange(0)=(B=64,G=64,R=64,A=255)
    mColorRange(1)=(B=64,G=64,R=64,A=255)
}
