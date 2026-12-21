//==============================================================================
//  Classic Sniper Rifle tracer: a bright gold beam from the muzzle to the hit,
//  seen by everyone, the shooter included. The stock rifle's own beam effect
//  (ClassicBulletTrail, unused by it) with a texture of its own
//  (Textures\SniperTrail.tga, white-hot core and gold glow). At a wall it
//  spawns SpawnHitEffect's effect; with bNearMissSound, players it passes
//  close to hear a bullet whiz. Spawned by ClassicSniperFireHeavy.
//==============================================================================

class SniperTrail extends ClassicBulletTrail;

#exec TEXTURE IMPORT NAME=SniperTrailTex FILE=Textures\SniperTrail.tga MIPS=On

var bool bNearMissSound;

// ClassicBulletTrail's, with SpawnHitEffect and bNearMissSound
simulated function SpawnEffects()
{
    local xWeaponAttachment Attachment;
    local PlayerController PC;
    local vector Dir, LinePos, NewLocation;

    // start at the muzzle: the 1st-person weapon's, or the 3rd-person one's
    if ( Instigator != None )
    {
        if ( Instigator.IsFirstPerson() )
        {
            if ( Instigator.Weapon != None && Instigator.Weapon.Instigator == Instigator )
                SetLocation(Instigator.Weapon.GetEffectStart());
            else
                SetLocation(Instigator.Location);
        }
        else
        {
            Attachment = xPawn(Instigator).WeaponAttachment;
            if ( Attachment != None && (Level.TimeSeconds - Attachment.LastRenderTime) < 1 )
                NewLocation = Attachment.GetTipLocation();
            else
                NewLocation = Instigator.Location + Instigator.EyeHeight * vect(0,0,1) + Normal(mSpawnVecA - Instigator.Location) * 25.0;

            // the local player, if the shot passed close by
            PC = Level.GetLocalPlayerController();
            if ( bNearMissSound && PC != None && PC.Pawn != None )
            {
                Dir = Normal(mSpawnVecA - NewLocation);
                LinePos = NewLocation + (Dir Dot (PC.Pawn.Location - NewLocation)) * Dir;
                if ( VSize(PC.Pawn.Location - LinePos) < 150 )
                {
                    SetLocation(LinePos);
                    if ( FRand() < 0.5 )
                        PlaySound(sound'Impact3Snd',,,, 80);
                    else
                        PlaySound(sound'Impact7Snd',,,, 80);
                }
            }
            SetLocation(NewLocation);
        }
    }

    if ( HitNormal != vect(0,0,0) && EffectIsRelevant(mSpawnVecA + HitNormal * 2, false) )
        SpawnHitEffect();
}

// at a wall hit: mSpawnVecA, facing out along HitNormal
simulated function SpawnHitEffect()
{
    Spawn(class'SniperWallHitEffect',,, mSpawnVecA, rotator(-1 * HitNormal));
}

defaultproperties
{
    bNearMissSound=True
    mLifeRange(0)=0.650000
    mSizeRange(0)=10.000000
    mSizeRange(1)=10.000000
    LifeSpan=0.650000
    Texture=Texture'UT2026.SniperTrailTex'
    Skins(0)=Texture'UT2026.SniperTrailTex'
}
