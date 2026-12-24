//==============================================================================
//  Assault Rifle attachment that draws each shotgun blast's pellet tracers and
//  impacts client side: the server sends the trace start, aim, spread and
//  pattern seed (SetShot), and AssaultShotgunFire.ShotPelletDir rebuilds the same
//  pellet directions from them, so only one hit's worth of data replicates.
//  When dual-wielding, half the tracers come from each gun. Each pellet's
//  tracer is its own ShotgunTracer, flown by TracerUtil.FireTracer.
//  Shots are counted in ShotCount, not SpawnHitCount, which would make
//  AssaultAttachment spawn its single bullet impact. Used by UT26AssaultShotgun.
//  Each pellet splashes where it crosses water (PelletSplash), as stock's
//  bullets do through CheckForSplash, with the inherited SplashEffect.
//==============================================================================

class ShotgunAttachment extends AssaultAttachment;

var vector ShotStart;       // to-hit trace start; mHitLocation is the aim's far end
var float ShotSpread;
var int ShotSeed;           // pellet pattern seed
var byte ShotPellets;
var byte ShotCount;
var byte OldShotCount;
var bool bGotInitial;

// tracers: see TracerUtil.FireTracer
var class<Emitter> TracerClass;
var float TracerSpeed;
var float TracerPullback;
var float TracerLength;
var float TracerMinLifetime;
var float TracerGrowDist;

replication
{
    reliable if ( bNetDirty && Role == ROLE_Authority )
        ShotStart, ShotSpread, ShotSeed, ShotPellets, ShotCount;
}

// server: a shot was fired
function SetShot(vector Start, vector AimEnd, float Spread, int Seed, int Pellets)
{
    NetUpdateTime = Level.TimeSeconds - 1;
    ShotStart = Start;
    mHitLocation = AimEnd;
    ShotSpread = Spread;
    ShotSeed = Seed;
    ShotPellets = Pellets;
    ShotCount++;

    // a listen server's or standalone player sees it here
    if ( Level.NetMode != NM_DedicatedServer )
        SpawnPellets();
}

// clients: a new shot arrived (the first update only syncs the count, so an
// attachment becoming relevant doesn't redraw an old shot)
simulated event PostNetReceive()
{
    if ( !bGotInitial )
    {
        bGotInitial = true;
        OldShotCount = ShotCount;
        return;
    }
    if ( ShotCount == OldShotCount )
        return;
    OldShotCount = ShotCount;
    SpawnPellets();
}

// bOffhand: from the second gun when dual-wielding
simulated function vector GetTracerStart(bool bOffhand)
{
    local Weapon W;
    local vector Start;

    if ( Instigator != None && Instigator.IsFirstPerson() && Instigator.Weapon != None )
    {
        // the second gun is drawn mirrored (AssaultRifle.RenderDualOverlay)
        W = Instigator.Weapon;
        if ( bOffhand )
            W.Hand *= -1;
        Start = W.GetEffectStart();
        if ( bOffhand )
            W.Hand *= -1;
        return Start;
    }
    if ( bOffhand )
    {
        if ( TwinGun.mMuzFlash3rd != None )
            return TwinGun.mMuzFlash3rd.Location;
        return TwinGun.Location;
    }
    if ( mMuzFlash3rd != None )
        return mMuzFlash3rd.Location;
    return Location;
}

simulated function SpawnPellets()
{
    local PlayerController PC;
    local vector Dir, End, HitLocation, HitNormal, TracerStart, OffhandStart;
    local Actor Other;
    local int Seed, i;
    local bool bDual, bSplash;

    PC = Level.GetLocalPlayerController();
    if ( Instigator == None || PC == None || PC.ViewTarget == None )
        return;
    if ( Instigator.Controller != PC && VSize(PC.ViewTarget.Location - ShotStart) > 5000 )
        return;

    // when dual-wielding, the second half of the pellets come from the other gun
    bDual = ( TwinGun != None && !bDualGun );
    TracerStart = GetTracerStart(false);
    if ( bDual )
        OffhandStart = GetTracerStart(true);

    bSplash = ( !Level.bDropDetail && Level.DetailMode != DM_Low && SplashEffect != None
        && (Instigator.PhysicsVolume == None || !Instigator.PhysicsVolume.bWaterVolume) );

    Dir = Normal(mHitLocation - ShotStart);
    Seed = ShotSeed;
    for ( i = 0; i < ShotPellets; i++ )
    {
        if ( bDual && i == ShotPellets / 2 )
            TracerStart = OffhandStart;
        End = ShotStart + class'AssaultShotgunFire'.default.TraceRange * class'AssaultShotgunFire'.static.ShotPelletDir(Dir, ShotSpread, ShotSeed, Seed, i, ShotPellets);
        Other = class'HitscanUtil'.static.TraceShot(self, HitLocation, HitNormal, End, ShotStart);
        if ( Other == None )
            HitLocation = End;
        else if ( Pawn(Other) == None || Vehicle(Other) != None )
            Spawn(class'HitEffect'.static.GetHitEffect(Other, HitLocation, HitNormal),,, HitLocation, rotator(HitNormal));
        if ( bSplash )
            PelletSplash(HitLocation);

        // a new emitter per pellet: one emitter spawns its queued particles
        // all with its last settings, so a shared one drew every pellet's
        // tracer along the last pellet's line
        class'TracerUtil'.static.FireTracer(Spawn(TracerClass,,, TracerStart), TracerStart, HitLocation,
            TracerSpeed, TracerPullback, TracerLength, TracerMinLifetime, TracerGrowDist);
    }
}

// WeaponAttachment.CheckForSplash, for one pellet from ShotStart to End
simulated function PelletSplash(vector End)
{
    local Actor HitActor;
    local vector HitLocation, HitNormal;

    bTraceWater = true;
    HitActor = Trace(HitLocation, HitNormal, End, ShotStart, true);
    bTraceWater = false;
    if ( FluidSurfaceInfo(HitActor) != None || (PhysicsVolume(HitActor) != None && PhysicsVolume(HitActor).bWaterVolume) )
        Spawn(SplashEffect,,, HitLocation, rot(16384,0,0));
}

defaultproperties
{
    TracerClass=Class'ShotgunTracer'
    TracerSpeed=100000.000000
    TracerPullback=50.000000
    TracerLength=400.000000
    TracerMinLifetime=0.040000
    TracerGrowDist=300.000000
    bRapidFire=False
    bNetNotify=True
}
