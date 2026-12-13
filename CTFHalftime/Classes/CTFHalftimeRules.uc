//==============================================================================
//  Nobody takes damage during the halftime freeze (CTFHalftimeMutator): the
//  frozen pawns can't dodge whatever's still around them (lava, a closing
//  door), and a death then would score.
//  With GoalScore set (the mutator's bDoubleGoalScore: twice the game's), a
//  team needs that many to win instead. The game's own GoalScore is left
//  alone (it's config, so a change could be saved); TeamGame.CheckScore asks
//  the game rules first, and this does its check against GoalScore instead.
//==============================================================================

class CTFHalftimeRules extends GameRules;

var bool bFrozen;
var int GoalScore;      // the score to win, in place of the game's; 0 leaves it to the game

function int NetDamage(int OriginalDamage, int Damage, Pawn Injured, Pawn InstigatedBy, vector HitLocation, out vector Momentum, class<DamageType> DamageType)
{
    if ( bFrozen )
    {
        Momentum = vect(0,0,0);
        return 0;
    }
    return Super.NetDamage(OriginalDamage, Damage, Injured, InstigatedBy, HitLocation, Momentum, DamageType);
}

// TeamGame.CheckScore's, against GoalScore
function bool CheckScore(PlayerReplicationInfo Scorer)
{
    if ( Super.CheckScore(Scorer) )
        return true;
    if ( GoalScore <= 0 || TeamGame(Level.Game) == None )
        return false;
    if ( Scorer != None && Scorer.Team != None && Scorer.Team.Score >= GoalScore )
        Level.Game.EndGame(Scorer, "teamscorelimit");
    if ( Scorer != None && TeamGame(Level.Game).bOverTime )
        Level.Game.EndGame(Scorer, "timelimit");
    return true;
}

defaultproperties
{
}
