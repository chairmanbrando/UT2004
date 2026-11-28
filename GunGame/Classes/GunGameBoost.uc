//==============================================================================
//  The Booster combo (health regeneration), without adrenaline: for players
//  who keep dying on tier 1 (GunGame.BoostDeaths). Combos drain adrenaline
//  and end at none; this one lasts till GunGame takes it away (a promotion)
//  or its pawn dies (xPawn ends combos then).
//==============================================================================

class GunGameBoost extends ComboDefensive;

simulated function Tick(float DeltaTime)
{
    if ( Pawn(Owner) == None || Pawn(Owner).Controller == None )
        Destroy();
}

function AdrenalineEmpty();

defaultproperties
{
}
