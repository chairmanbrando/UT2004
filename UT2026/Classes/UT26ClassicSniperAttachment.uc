//==============================================================================
//  Classic Sniper Rifle attachment without the smoke puff on firing: the
//  tracer (SniperTrail) shows the shot instead. Otherwise as stock: the
//  weapon light, and in third person the muzzle flash.
//==============================================================================

class UT26ClassicSniperAttachment extends ClassicSniperAttachment;

// ClassicSniperAttachment's, without spawning ClassicSniperSmoke
simulated event ThirdPersonEffects()
{
    local vector FlashOffset;
    local coords C;

    if ( (FlashCount != 0) && (Level.NetMode != NM_DedicatedServer) )
    {
        if ( FiringMode == 0 )
            WeaponLight();

        if ( !Instigator.IsFirstPerson() && Level.TimeSeconds - Instigator.LastRenderTime < 0.2 )
        {
            if ( mMuzFlash3rd == None )
                mMuzFlash3rd = Spawn(class'XEffects.AssaultMuzFlash3rd');

            C = Instigator.GetBoneCoords('righthand');
            FlashOffset = -1 * C.ZAxis * (Instigator.CollisionRadius + 35);
            mMuzFlash3rd.SetLocation(C.Origin + FlashOffset + C.ZAxis * 23 + C.YAxis * 4.5);
            mMuzFlash3rd.SetDrawScale(1.0);
            mMuzFlash3rd.SetRotation(rotator(-1 * C.ZAxis));
            mMuzFlash3rd.mStartParticles++;
        }
    }

    Super(xWeaponAttachment).ThirdPersonEffects();
}
