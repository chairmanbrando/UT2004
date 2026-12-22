//==============================================================================
//  Armor Reward's game rules: a player killed by another (not a suicide)
//  throws ThrowPercent of their unused armor from their body as one shard per
//  ShardAmount (any remainder is lost).
//  Unused armor is just their ShieldStrength here: Pawn.TakeDamage takes the
//  killing hit's share out of it (xPawn.ShieldAbsorb) before health, so by the
//  time the death is scored, what's left is what dying wasted. Killed in a
//  vehicle, it's their driver's armor, thrown from the vehicle.
//==============================================================================

class ArmorRewardRules extends GameRules;

var MutArmorReward Mut;

function ScoreKill(Controller Killer, Controller Killed)
{
    local xPawn X;
    local int Amount, n;

    if ( Killer != None && Killed != None && Killer != Killed && Killed.Pawn != None )
    {
        X = xPawn(Killed.Pawn);
        if ( X == None && Vehicle(Killed.Pawn) != None )
            X = xPawn(Vehicle(Killed.Pawn).Driver);
        if ( X != None && X.ShieldStrength > 0 )
        {
            Amount = Mut.GetShardAmount();
            n = (int(X.ShieldStrength) * Mut.GetThrowPercent() / 100) / Amount;
            if ( n > 0 )
                ThrowShards(Killed.Pawn, n, Amount);
        }
        // if ( X != None )
        //     Log("ArmorReward:" @ X.GetHumanReadableName() @ "died with" @ X.ShieldStrength @ "armor and" @ X.Health @ "health, threw" @ n @ "shards");
    }
    Super.ScoreKill(Killer, Killed);
}

// n shards from P's middle, each tossed its own way
function ThrowShards(Pawn P, int n, int Amount)
{
    local ArmorShardPickup S;
    local class<ArmorShardPickup> ShardClass;
    local int i;

    ShardClass = class'ArmorShardPickup';
    if ( Mut.bQuakeColors )
        ShardClass = class'GreenArmorShard';
    for ( i = 0; i < n; i++ )
    {
        S = Spawn(ShardClass,,, P.Location);
        if ( S == None )
            continue;
        S.ShieldAmount = Amount;
        S.Velocity = ThrowVelocity(P);
        S.InitDrop(Mut.MyLifeSpan);
    }
}

// A random direction across the ground, 50-399 out (plus the body's own speed
// that way) and 50-699 up
function vector ThrowVelocity(Pawn P)
{
    local rotator R;
    local vector V;

    R.Yaw = Rand(65536);
    V = vector(R);
    V *= (P.Velocity dot V) + Rand(350) + 50;
    V.Z = Rand(650) + 50;
    return V;
}

defaultproperties
{
}
