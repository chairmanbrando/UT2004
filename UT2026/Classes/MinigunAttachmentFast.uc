//==============================================================================
//  Minigun attachment with near-instant tracers, to match the weapon's hitscan.
//  Tracers are a client-side particle flown from the muzzle to the hit location
//  at mTracerSpeed (lifetime = distance / speed), so this has to be a subclass
//  the clients spawn; changing values on the server wouldn't reach them.
//  TracerUtil.FireTracer keeps the stock streak length at that speed, and
//  slows close ones down so they last long enough to draw.
//==============================================================================

class MinigunAttachmentFast extends MinigunAttachment;

var float TracerLength;
var float TracerMinLifetime;
var float TracerGrowDist;

// MinigunAttachment's, flying the tracer with TracerUtil
simulated function UpdateTracer()
{
    local vector SpawnLoc, End;

    if ( Level.NetMode == NM_DedicatedServer )
        return;

    if ( mTracer == None )
        mTracer = Spawn(mTracerClass);

    if ( mTracer != None && Level.TimeSeconds > mLastTracerTime + mTracerInterval )
    {
        SpawnLoc = GetTracerStart();

        // a hit location that hasn't changed: along the view instead
        if ( mHitLocation == mOldHitLocation )
            End = SpawnLoc + VSize(mHitLocation - SpawnLoc) * vector(Instigator.GetViewRotation());
        else
            End = mHitLocation;

        class'TracerUtil'.static.FireTracer(mTracer, SpawnLoc, End,
            mTracerSpeed, mTracerPullback, TracerLength, TracerMinLifetime, TracerGrowDist);

        mLastTracerTime = Level.TimeSeconds;
        GotoState('TickTracer');
    }

    mOldHitLocation = mHitLocation;
}

defaultproperties
{
    mTracerSpeed=100000.000000
    TracerLength=400.000000
    TracerMinLifetime=0.040000
    TracerGrowDist=300.000000
}
