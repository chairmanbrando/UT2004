//==============================================================================
//  Flies one NewTracer-style streak (a sprite stretched by its velocity) from
//  Start toward End. Used by MinigunAttachmentFast and ShotgunAttachment.
//  A tracer lives distance / speed, so at UT2026's near-instant speeds a
//  close one would die between frames and never draw; under MinLifetime it
//  slows down instead. The streak keeps StreakLength (no longer than the
//  distance) at any speed, and grows in over its first GrowDist, as stock's
//  does over 0.03s at its 10000 speed.
//  Emitter.SpawnParticle only queues a particle; the emitter spawns it on its
//  next tick with the settings it has then. So settings made here must not be
//  changed on the same emitter again before then (ShotgunAttachment uses one
//  emitter per pellet).
//==============================================================================

class TracerUtil extends Object;

static function FireTracer(Emitter T, vector Start, vector End, float FullSpeed, float Pullback,
    float StreakLength, float MinLifetime, float GrowDist)
{
    local ParticleEmitter E;
    local vector Vel;
    local float Dist, Speed;

    if ( T == None || T.Emitters.Length == 0 )
        return;
    Dist = VSize(End - Start) - Pullback;
    if ( Dist <= 0 )
        return;

    Speed = FMin(FullSpeed, Dist / MinLifetime);
    Vel = Normal(End - Start) * Speed;

    E = T.Emitters[0];
    T.SetLocation(Start);
    E.StartVelocityRange.X.Min = Vel.X;
    E.StartVelocityRange.X.Max = Vel.X;
    E.StartVelocityRange.Y.Min = Vel.Y;
    E.StartVelocityRange.Y.Max = Vel.Y;
    E.StartVelocityRange.Z.Min = Vel.Z;
    E.StartVelocityRange.Z.Max = Vel.Z;
    E.LifetimeRange.Min = Dist / Speed;
    E.LifetimeRange.Max = E.LifetimeRange.Min;
    // length = start size * speed * multiplier
    E.ScaleSizeByVelocityMultiplier.X = FMin(StreakLength, Dist) / (E.StartSizeRange.X.Max * Speed);
    if ( E.SizeScale.Length > 1 )
        E.SizeScale[1].RelativeTime = GrowDist / Speed;
    T.SpawnParticle(1);
}
