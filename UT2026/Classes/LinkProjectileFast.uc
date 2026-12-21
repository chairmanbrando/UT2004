//==============================================================================
//  Link Gun plasma bolt: launched at 2000 (stock 1000) and holding that speed
//  for AccelDelay seconds, then accelerating at AccelRate (stock 3000/s^2,
//  from launch) up to MaxSpeed: 2000 -> 4000 over one second by default.
//  MaxSpeed stays the stock 4000, so LinkAdjust still raises it for linked
//  bolts. Damage lowered 30 -> 20. Runs on clients too, for the visuals.
//  The trail's smoke puffs (NewLinkTrail's Emitters[1], behind the bolt) start
//  when the bolt starts accelerating; its plasma streak (Emitters[0]) keeps its
//  stock timing. Same mechanism as NewLinkTrail.Delay, for one emitter.
//==============================================================================

class LinkProjectileFast extends LinkProjectile;

var float AccelDelay;	// seconds at launch speed before accelerating
var float AccelRate;	// acceleration once it starts

simulated function PostNetBeginPlay()
{
    Super.PostNetBeginPlay();
    Acceleration = vect(0,0,0);
    SetTimer(AccelDelay, false);
    if ( Trail != None && Trail.Emitters.Length > 1 && Trail.Emitters[1] != None )
    {
        Trail.Emitters[1].InitialDelayRange.Min = AccelDelay;
        Trail.Emitters[1].InitialDelayRange.Max = AccelDelay;
    }
}

simulated function Timer()
{
    Acceleration = Normal(Velocity) * AccelRate;
}

// shock balls don't block projectiles (ShockProjectileNoBlock)
simulated function ProcessTouch(Actor Other, vector HitLocation)
{
    if ( ShockProjectileNoBlock(Other) != None )
        return;
    Super.ProcessTouch(Other, HitLocation);
}

defaultproperties
{
    AccelDelay=0.500000
    AccelRate=2000.000000
    Speed=2000.000000
    MaxSpeed=4000.000000
    Damage=20.000000
}
