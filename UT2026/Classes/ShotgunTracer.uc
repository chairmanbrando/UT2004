//==============================================================================
//  One shotgun pellet's tracer (ShotgunAttachment spawns one per pellet, then
//  it removes itself). As NewTracer, a pellet passing near the local player
//  plays a bullet whizz, but only one per blast, not one per pellet.
//==============================================================================

class ShotgunTracer extends NewTracer;

var float LastWhizzTime;    // read and set as default, shared by all

simulated function SpawnParticle( int Amount )
{
    local PlayerController PC;
    local vector Dir, LinePos, RealLocation;

    Super(Emitter).SpawnParticle(Amount);

    if ( Instigator == None || Instigator.IsFirstPerson() || default.LastWhizzTime == Level.TimeSeconds )
        return;

    // as NewTracer: the local player near the pellet's line, but missed
    PC = Level.GetLocalPlayerController();
    if ( PC == None || PC.Pawn == None )
        return;
    Dir.X = Emitters[0].StartVelocityRange.X.Min;
    Dir.Y = Emitters[0].StartVelocityRange.Y.Min;
    Dir.Z = Emitters[0].StartVelocityRange.Z.Min;
    Dir = Normal(Dir);
    LinePos = Location + (Dir dot (PC.Pawn.Location - Location)) * Dir;
    if ( VSize(PC.Pawn.Location - LinePos) >= 150 )
        return;

    default.LastWhizzTime = Level.TimeSeconds;
    RealLocation = Location;
    SetLocation(LinePos);
    if ( FRand() < 0.5 )
        PlaySound(Sound'XEffects.Impact3Snd',,,,80);
    else
        PlaySound(Sound'XEffects.Impact7Snd',,,,80);
    SetLocation(RealLocation);
}

defaultproperties
{
    LifeSpan=1.000000
}
