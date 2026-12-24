//==============================================================================
//  Does the fixes wherever the map is drawn: on the server unless it's
//  dedicated (FixMap, called by the mutator once the settings are in), and on
//  every client, which gets this as it joins (bAlwaysRelevant), once its
//  settings have arrived (PostNetBeginPlay).
//  Weapon bases: a base counts as caught in the conversion if it has UT2004's
//  mesh (its class's NewStaticMesh) and its skins are only the old texture
//  (OldSkin), so a mapper's own skins are left alone.
//  Water: shots (ShootStrength, which projectiles' touches use too), things
//  moving through (TouchStrength, RippleVelocityFactor) stop rippling it; its
//  noise is untouched, and so are its effects (TouchEffect, ShootEffect).
//  Water splashes: hitscan bullets splash where they cross water (the minigun's
//  and assault rifle's attachments, WeaponAttachment.CheckForSplash), but
//  beams don't. On a map with water, each new shock beam and lightning bolt
//  (ShockBeamEffect, NewLightningBolt, and any subclass: instagib's, other
//  mods') gets the same check, start (Location, the muzzle by then) to end
//  (mSpawnVecA), with SplashClass where it crosses. The beams are only read;
//  each is checked once (Checked), when its end has arrived.
//  Projectiles splash entering a water volume (PhysicsVolume.PlayEntrySplash)
//  but not a fluid surface, which only plays its TouchEffect, for anything.
//  One with no TouchEffect gets FluidTouchSplash, which splashes only for a
//  projectile; a mapper's own touch effects are kept.
//==============================================================================

class MapFixerUpperInfo extends ReplicationInfo;

var bool bWeaponBases, bCalmWater, bWaterSplashes;
var Material OldSkin;
var class<Actor> SplashClass;
var float SplashViewDist;           // splashes farther than this from your view aren't made
var bool bWatchBeams;               // this map has water, and splashes are on
var array<xEmitter> Checked;        // beams already checked, while they last

replication
{
    reliable if ( bNetInitial && Role == ROLE_Authority )
        bWeaponBases, bCalmWater, bWaterSplashes;
}

simulated event PostNetBeginPlay()
{
    Super.PostNetBeginPlay();
    if ( Level.NetMode == NM_Client )
        FixMap();
}

simulated function FixMap()
{
    if ( bWeaponBases )
        FixBases();
    if ( bCalmWater )
        CalmWater();
    if ( bWaterSplashes )
        SetTouchSplashes();
    bWatchBeams = ( bWaterSplashes && HasWater() );
}

simulated function SetTouchSplashes()
{
    local FluidSurfaceInfo F;

    foreach AllActors(class'FluidSurfaceInfo', F)
        if ( F.TouchEffect == None )
            F.TouchEffect = class'FluidTouchSplash';
}

simulated function FixBases()
{
    local xWeaponBase B;
    local int i, Fixed;

    foreach AllActors(class'xWeaponBase', B)
    {
        if ( B.NewStaticMesh == None || B.StaticMesh != B.NewStaticMesh || B.Skins.Length == 0 )
            continue;
        for ( i = 0; i < B.Skins.Length; i++ )
            if ( B.Skins[i] != None && B.Skins[i] != OldSkin )
                break;
        if ( i < B.Skins.Length )
            continue;
        B.Skins.Length = 0;
        Fixed++;
    }
    if ( Fixed > 0 )
        log(self$" fixed"@Fixed@"weapon base skins");
}

simulated function CalmWater()
{
    local FluidSurfaceInfo F;
    local int Calmed;

    foreach AllActors(class'FluidSurfaceInfo', F)
    {
        F.ShootStrength = 0;
        F.TouchStrength = 0;
        F.RippleVelocityFactor = 0;
        Calmed++;
    }
    if ( Calmed > 0 )
        log(self$" calmed"@Calmed@"water surfaces");
}

// a fluid surface or a water volume anywhere in the map
simulated function bool HasWater()
{
    local FluidSurfaceInfo F;
    local PhysicsVolume V;

    foreach AllActors(class'FluidSurfaceInfo', F)
        return true;
    foreach AllActors(class'PhysicsVolume', V)
        if ( V.bWaterVolume )
            return true;
    return false;
}

simulated function Tick(float DeltaTime)
{
    local xEmitter E;
    local int i;

    if ( !bWatchBeams || Level.NetMode == NM_DedicatedServer )
        return;

    for ( i = Checked.Length - 1; i >= 0; i-- )
        if ( Checked[i] == None || Checked[i].bDeleteMe )
            Checked.Remove(i, 1);

    foreach DynamicActors(class'xEmitter', E)
    {
        if ( (ShockBeamEffect(E) == None && NewLightningBolt(E) == None) || E.mSpawnVecA == vect(0,0,0) )
            continue;
        for ( i = 0; i < Checked.Length; i++ )
            if ( Checked[i] == E )
                break;
        if ( i < Checked.Length )
            continue;
        Checked[Checked.Length] = E;
        CheckForSplash(E, E.Location, E.mSpawnVecA);
    }
}

// WeaponAttachment.CheckForSplash, for a beam from Start to End
simulated function CheckForSplash(Actor Beam, vector Start, vector End)
{
    local Actor HitActor;
    local vector HitLocation, HitNormal, Dir;
    local PlayerController PC;
    local int i;

    if ( Level.bDropDetail || Level.DetailMode == DM_Low || SplashClass == None )
        return;
    if ( Beam.Instigator != None && Beam.Instigator.PhysicsVolume != None && Beam.Instigator.PhysicsVolume.bWaterVolume )
        return;
    if ( Beam.PhysicsVolume != None && Beam.PhysicsVolume.bWaterVolume )
        return;

    // players are stepped past: a beam can start inside its shooter (the
    // lightning gun's, from a point off the pawn's middle), and no line
    // through a collision cylinder is longer than its diagonal
    Dir = Normal(End - Start);
    for ( i = 0; i < 4; i++ )
    {
        bTraceWater = true;
        HitActor = Trace(HitLocation, HitNormal, End, Start, true);
        bTraceWater = false;
        if ( Pawn(HitActor) == None )
            break;
        Start = HitLocation + Dir * (2 * Sqrt(Square(HitActor.CollisionRadius) + Square(HitActor.CollisionHeight)) + 1);
        if ( (End - Start) Dot Dir <= 0 )
            return;
    }
    if ( FluidSurfaceInfo(HitActor) == None && (PhysicsVolume(HitActor) == None || !PhysicsVolume(HitActor).bWaterVolume) )
        return;

    PC = Level.GetLocalPlayerController();
    if ( PC != None && PC.ViewTarget != None && VSize(PC.ViewTarget.Location - HitLocation) > SplashViewDist )
        return;
    Spawn(SplashClass,,, HitLocation, rot(16384,0,0));
}

defaultproperties
{
    OldSkin=Texture'XGameTextures.WildcardChargerTex'
    SplashClass=Class'XGame.BulletSplash'
    SplashViewDist=4000.000000
}