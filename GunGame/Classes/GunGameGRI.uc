//==============================================================================
//  Gun Game's replication info: the tier weapons, as given (after mutators'
//  replacements), for clients' scoreboard and messages.
//==============================================================================

class GunGameGRI extends GameReplicationInfo;

var class<Weapon> TierWeapons[32];
var byte TierDual[32];
var byte NumTiers;

var localized string DualText;      // %w: the weapon's name

replication
{
    reliable if ( bNetInitial && Role == ROLE_Authority )
        TierWeapons, TierDual, NumTiers;
}

simulated function string TierName(int Tier)
{
    local string S;

    if ( Tier < 0 || Tier >= NumTiers || TierWeapons[Tier] == None )
        return "";
    S = TierWeapons[Tier].default.ItemName;
    if ( TierDual[Tier] != 0 )
        S = Repl(DualText, "%w", S);
    return S;
}

// a Translocator tier, whose kill is a telefrag (on the last tier, the win)
simulated function bool IsTelefragTier(int Tier)
{
    return Tier >= 0 && Tier < NumTiers && ClassIsChildOf(TierWeapons[Tier], class'TransLauncher');
}

defaultproperties
{
    DualText="%ws"
}
