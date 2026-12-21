//==============================================================================
//  Shock ball that doesn't block projectiles. It stays a projectile target, so
//  shock beams hit it for combos; UT2026's other hitscan weapons trace past it
//  (HitscanUtil), and its own projectiles skip it in their ProcessTouch (RocketProjFast,
//  SeekingRocketProjFast, FlakChunkFast, FlakShellSolid, LinkProjectileFast,
//  GrenadeHeavy, BioGlobPass). The ball likewise flies through projectiles,
//  except other shock balls: two that meet both explode, as stock.
//  Fired by UT26ShockRifle (ShockProjFireNoBlock).
//  Combos set off by anyone but the ball's owner, teammates included, are
//  StolenComboScale (1.5x) as big: damage, radius, knockback, effect
//  (ShockComboBig) and sound radius (UT2026Mutator.bBigStolenCombos).
//==============================================================================

class ShockProjectileNoBlock extends ShockProjectile;

var float StolenComboScale;
var class<ShockCombo> ComboEffectClass;
var float ComboSoundRadius;

// ShockProjectile's; the ball's owner is told apart by controller, so a ball
// fired before dying is still theirs after they respawn
event TakeDamage( int Damage, Pawn EventInstigator, vector HitLocation, vector Momentum, class<DamageType> DamageType)
{
    if ( DamageType == ComboDamageType && EventInstigator != None
        && class'UT2026Mutator'.default.bBigStolenCombos
        && EventInstigator.Controller != InstigatorController )
    {
        ComboDamage *= StolenComboScale;
        ComboRadius *= StolenComboScale;
        ComboMomentumTransfer *= StolenComboScale;
        ComboSoundRadius *= StolenComboScale;
        ComboEffectClass = class'ShockComboBig';
    }
    Super.TakeDamage(Damage, EventInstigator, HitLocation, Momentum, DamageType);
}

// ShockProjectile's, spawning ComboEffectClass and playing the sound out to
// ComboSoundRadius
function SuperExplosion()
{
    local actor HitActor;
    local vector HitLocation, HitNormal;

    HurtRadius(ComboDamage, ComboRadius, class'DamTypeShockCombo', ComboMomentumTransfer, Location );

    Spawn(ComboEffectClass);
    if ( (Level.NetMode != NM_DedicatedServer) && EffectIsRelevant(Location,false) )
    {
        HitActor = Trace(HitLocation, HitNormal,Location - Vect(0,0,120), Location,false);
        if ( HitActor != None )
            Spawn(class'ComboDecal',self,,HitLocation, rotator(vect(0,0,-1)));
    }
    PlaySound(ComboSound, SLOT_None,1.0,,ComboSoundRadius);
    DestroyTrails();
    Destroy();
}

simulated function ProcessTouch(Actor Other, vector HitLocation)
{
    if ( Projectile(Other) != None && ShockProjectile(Other) == None )
        return;
    Super.ProcessTouch(Other, HitLocation);
}

defaultproperties
{
    Damage=25.000000
    MomentumTransfer=105000.000000
    StolenComboScale=1.500000
    ComboEffectClass=Class'XEffects.ShockCombo'
    ComboSoundRadius=800.000000
}
