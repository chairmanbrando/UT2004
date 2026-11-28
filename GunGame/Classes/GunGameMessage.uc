//==============================================================================
//  Center-screen messages about your tier. Switch is Kind * 100 + Tier;
//  RelatedPRI_1 is yours, for the GRI's tier names.
//  Kinds: 0 promoted, 1 demoted (to a Translocator tier: how to get off it), 2 out of ammo (Shield Gun kill refills), 3 rearmed,
//  4 sent to the bottom for a suicide after a Redeemer kill, 5 the same, to
//  everyone else, 6 the Booster for dying on tier 1 (GunGameBoost).
//==============================================================================

class GunGameMessage extends CriticalEventPlus;

var localized string PromotedText, PromotedTelefragText, FinalText, FinalTelefragText, DemotedText, DemotedTelefragText, OutOfAmmoText, RearmedText, RedeemerSuicideText, RedeemerSuicideOthersText, BoostText;
var float RedeemerSuicideLifeTime;
var color PromotedColor, DemotedColor, OutOfAmmoColor;

static function string GetString(optional int Switch, optional PlayerReplicationInfo RelatedPRI_1,
    optional PlayerReplicationInfo RelatedPRI_2, optional Object OptionalObject)
{
    local GunGameGRI G;
    local int Tier;
    local string S;

    Tier = Switch % 100;
    if ( RelatedPRI_1 != None )
        G = GunGameGRI(RelatedPRI_1.Level.GRI);
    if ( G == None )
        return "";

    switch ( Switch / 100 )
    {
        case 0:
            if ( Tier == G.NumTiers - 1 )
            {
                if ( G.IsTelefragTier(Tier) )
                    S = default.FinalTelefragText;
                else
                    S = default.FinalText;
            }
            else if ( G.IsTelefragTier(Tier) )
                S = default.PromotedTelefragText;
            else
                S = default.PromotedText;
            break;
        case 1:
            if ( G.IsTelefragTier(Tier) )
                S = default.DemotedTelefragText;
            else
                S = default.DemotedText;
            break;
        case 2:
            S = default.OutOfAmmoText;
            break;
        case 3:
            S = default.RearmedText;
            break;
        case 4:
            S = default.RedeemerSuicideText;
            break;
        case 5:
            S = Repl(default.RedeemerSuicideOthersText, "%o", RelatedPRI_1.PlayerName);
            break;
        case 6:
            S = default.BoostText;
            break;
    }
    S = Repl(S, "%t", Tier + 1);
    return Repl(S, "%w", G.TierName(Tier));
}

static function float GetLifeTime(int Switch)
{
    if ( Switch / 100 >= 4 )
        return default.RedeemerSuicideLifeTime;
    return Super.GetLifeTime(Switch);
}

static function color GetColor(optional int Switch, optional PlayerReplicationInfo RelatedPRI_1,
    optional PlayerReplicationInfo RelatedPRI_2)
{
    switch ( Switch / 100 )
    {
        case 1:
        case 4:
            return default.DemotedColor;
        case 5:
            return default.OutOfAmmoColor;
        case 2:
            return default.OutOfAmmoColor;
    }
    return default.PromotedColor;
}

defaultproperties
{
    PromotedText="Tier %t: %w"
    PromotedTelefragText="Tier %t: %w! Telefrag someone!"
    FinalText="Final Tier: %w! One more kill wins!"
    FinalTelefragText="Final Tier: %w! Telefrag someone to win!"
    DemotedText="Down to Tier %t: %w"
    DemotedTelefragText="Down to Tier %t: %w. Telefrag someone!"
    OutOfAmmoText="Out of ammo! Get a Shield Gun kill to refill your %w!"
    RearmedText="%w rearmed!"
    RedeemerSuicideText="Suiciding for another Redeemer? Nice try. Back to Tier 1!"
    RedeemerSuicideOthersText="%o wanted another Redeemer and is back to Tier 1. Get 'em!"
    BoostText="Having trouble, eh? Here's a little boost."
    RedeemerSuicideLifeTime=5.000000
    PromotedColor=(B=128,G=255,A=255)
    DemotedColor=(B=64,G=64,R=255,A=255)
    OutOfAmmoColor=(G=220,R=255,A=255)
    LifeTime=3
    PosY=0.300000
}
