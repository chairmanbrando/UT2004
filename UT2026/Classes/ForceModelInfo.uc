//==============================================================================
//  Spawned by UT2026Mutator with bForceModel: every player and bot shows as
//  a character set here, in their team's skin, whoever they picked.
//  Replicated, and run everywhere: the server, so the mesh its headshot
//  checks use and the pain and death sounds it plays match what clients see,
//  and each client, which sets up its own copy of every pawn's looks.
//  - With no Species, everyone is one character (CharacterName, the
//    mutator's ForcedCharacter).
//  - With a Species (a SpeciesName, such as "Robot", or "Any"), and
//    optionally a Sex ("Male" or "Female"), the server picks each player a
//    character of that kind at random, from a shuffled bag so picks repeat
//    only once every one has been used, and keeps it for the match. Picks
//    replicate as Picks, so everyone sees the same character on the same
//    player. A client without a picked character (a custom one it doesn't
//    have) uses one of its own of that kind, chosen by PlayerID.
//  Each pawn is set up as stock does (xPawn.Setup, which only links a mesh
//  the first time: bAlreadySetup), again with the forced character's record.
//  Stock can set a pawn up as its own character after that: on a client, a
//  team change re-skins it with its own character's skin. So any pawn whose
//  mesh or skin isn't what this gave it is set up again.
//  A pawn waits for its PlayerReplicationInfo (its team), and its pick,
//  before it's forced, so the skin is right first time. A character whose
//  setup fails (stock falls back to a default character) isn't used again
//  here, logged.
//  Species stats (the stock Species Stats mutator) follow the forced
//  character too. DMTeamSkinInfo re-skins forced pawns in their own colour
//  outside team games, through RecordFor and NoteSkin.
//==============================================================================

class ForceModelInfo extends ReplicationInfo;

const MAXPICKS = 64;

struct PlayerPick
{
    var PlayerReplicationInfo PRI;
    var string Character;
};

var string CharacterName;           // everyone's character, without a Species
var string Species, Sex;            // pick at random within these instead
var PlayerPick Picks[MAXPICKS];     // the server's picks, one per player

struct LoadedCharacter
{
    var string Name;
    var xUtil.PlayerRecord Rec;
    var Mesh M;
    var bool bFailed;               // couldn't be loaded or set up here
};
var array<LoadedCharacter> Loaded;

var array<string> Candidates;       // characters of Species and Sex found here
var bool bFoundCandidates;
var array<string> Bag;              // server: candidates not yet picked this round

struct ForcedPawn
{
    var xPawn P;
    var int Char;                   // its Loaded entry
    var Material Skin;              // its body skin as forced, None on a dedicated server
};
var array<ForcedPawn> Forced;

replication
{
    reliable if ( Role == ROLE_Authority )
        CharacterName, Species, Sex, Picks;
}

// the mutator's settings; a Species with no characters to pick from falls
// back to the one character
function SetCharacters(string InCharacter, string InSpecies, string InSex)
{
    CharacterName = InCharacter;
    Species = InSpecies;
    Sex = InSex;
    if ( Sex ~= "Any" )
        Sex = "";
    if ( Species == "" )
        return;
    FindCandidates();
    if ( Candidates.Length == 0 )
    {
        log(self$": no characters of species"@Species@Sex$", forcing"@CharacterName@"instead");
        Species = "";
        Sex = "";
    }
}

simulated function Tick(float DeltaTime)
{
    local xPawn P;
    local int i, c;

    if ( Role == ROLE_Authority && Species != "" )
        UpdatePicks();

    for ( i = Forced.Length - 1; i >= 0; i-- )
        if ( Forced[i].P == None || Forced[i].P.bDeleteMe || Forced[i].P.bTearOff )
            Forced.Remove(i, 1);

    foreach DynamicActors(class'xPawn', P)
    {
        // invisible pawns' skins are the invisibility material, their own
        // kept aside (xPawn.RealSkins) until it wears off
        if ( P.bTearOff || P.bDeleteMe || P.bDeRes || P.bInvis )
            continue;
        if ( P.PlayerReplicationInfo == None )
            continue;
        c = CharacterFor(P.PlayerReplicationInfo);
        if ( c < 0 )
            continue;
        i = FindForced(P);
        if ( i >= 0 && Forced[i].Char == c && P.Mesh == Loaded[c].M
            && (Level.NetMode == NM_DedicatedServer || P.Skins.Length == 0 || P.Skins[0] == Forced[i].Skin) )
            continue;
        Force(P, i, c);
    }
}

// the Loaded entry to force on PRI's pawn; -1 for none (yet)
simulated function int CharacterFor(PlayerReplicationInfo PRI)
{
    local int i, c, n;

    if ( Species == "" )
    {
        if ( CharacterName == "" )
            return -1;
        c = LoadCharacter(CharacterName);
        if ( Loaded[c].bFailed )
            return -1;
        return c;
    }

    for ( i = 0; i < MAXPICKS; i++ )
        if ( Picks[i].PRI == PRI )
            break;
    if ( i == MAXPICKS || Picks[i].Character == "" )
        return -1;
    c = LoadCharacter(Picks[i].Character);
    if ( !Loaded[c].bFailed )
        return c;

    // not here: one of this machine's own of the kind, the same for this
    // player every time
    FindCandidates();
    for ( n = 0; n < Candidates.Length; n++ )
    {
        c = LoadCharacter(Candidates[(PRI.PlayerID + n) % Candidates.Length]);
        if ( !Loaded[c].bFailed )
            return c;
    }
    return -1;
}

// Name's Loaded entry, loaded if new
simulated function int LoadCharacter(string Name)
{
    local int i;

    for ( i = 0; i < Loaded.Length; i++ )
        if ( Loaded[i].Name ~= Name )
            return i;
    Loaded.Length = i + 1;
    Loaded[i].Name = Name;
    Loaded[i].bFailed = true;
    Loaded[i].Rec = class'xUtil'.static.FindPlayerRecord(Name);
    if ( Loaded[i].Rec.Species == None || Loaded[i].Rec.MeshName == "" )
    {
        log(self$": no character named"@Name$", not forced");
        return i;
    }
    Loaded[i].M = Mesh(DynamicLoadObject(Loaded[i].Rec.MeshName, class'Mesh', true));
    if ( Loaded[i].M == None )
    {
        log(self$": couldn't load"@Name$"'s mesh"@Loaded[i].Rec.MeshName$", not forced");
        return i;
    }
    Loaded[i].bFailed = false;
    return i;
}

// every character here of Species and Sex, by name
simulated function FindCandidates()
{
    local array<xUtil.PlayerRecord> Recs;
    local int i, j;

    if ( bFoundCandidates )
        return;
    bFoundCandidates = true;
    class'xUtil'.static.GetPlayerList(Recs);
    for ( i = 0; i < Recs.Length; i++ )
    {
        if ( Recs[i].Species == None || Recs[i].MeshName == "" || Recs[i].DefaultName == "" )
            continue;
        if ( !(Species ~= "Any") && !(Recs[i].Species.default.SpeciesName ~= Species)
            && !(string(Recs[i].Species.Name) ~= ("SPECIES_"$Species)) )
            continue;
        if ( Sex != "" && !(Recs[i].Sex ~= Sex) )
            continue;
        for ( j = 0; j < Candidates.Length; j++ )
            if ( Candidates[j] ~= Recs[i].DefaultName )
                break;
        if ( j == Candidates.Length )
            Candidates[j] = Recs[i].DefaultName;
    }
}

// server: a pick for every player without one; leavers' picks are dropped
function UpdatePicks()
{
    local GameReplicationInfo GRI;
    local int i, j, Free;

    for ( i = 0; i < MAXPICKS; i++ )
        if ( Picks[i].PRI == None && Picks[i].Character != "" )
            Picks[i].Character = "";

    GRI = Level.GRI;
    if ( GRI == None )
        return;
    for ( i = 0; i < GRI.PRIArray.Length; i++ )
    {
        if ( GRI.PRIArray[i] == None || GRI.PRIArray[i].bOnlySpectator )
            continue;
        Free = -1;
        for ( j = 0; j < MAXPICKS; j++ )
        {
            if ( Picks[j].PRI == GRI.PRIArray[i] )
                break;
            if ( Free < 0 && Picks[j].PRI == None )
                Free = j;
        }
        if ( j < MAXPICKS || Free < 0 )
            continue;
        Picks[Free].PRI = GRI.PRIArray[i];
        Picks[Free].Character = PickCharacter();
    }
}

// server: the next character from the shuffled bag, refilled when empty,
// skipping any that failed here
function string PickCharacter()
{
    local int i, Tries;
    local string Name;

    for ( Tries = 0; Tries < 2 * Candidates.Length + 1; Tries++ )
    {
        if ( Bag.Length == 0 )
            for ( i = 0; i < Candidates.Length; i++ )
                Bag[i] = Candidates[i];
        if ( Bag.Length == 0 )
            return "";
        i = Rand(Bag.Length);
        Name = Bag[i];
        Bag.Remove(i, 1);
        if ( !Loaded[LoadCharacter(Name)].bFailed )
            return Name;
    }
    return "";
}

// for DMTeamSkinInfo: the record P was forced with; false if it hasn't been
simulated function bool RecordFor(xPawn P, out xUtil.PlayerRecord Rec)
{
    local int i;

    i = FindForced(P);
    if ( i < 0 || P.Mesh != Loaded[Forced[i].Char].M )
        return false;
    Rec = Loaded[Forced[i].Char].Rec;
    return true;
}

// for DMTeamSkinInfo: P's re-skinned in another colour, which isn't stock's
// doing, so it's not to be set up again for it
simulated function NoteSkin(xPawn P)
{
    local int i;

    i = FindForced(P);
    if ( i >= 0 && P.Skins.Length > 0 )
        Forced[i].Skin = P.Skins[0];
}
simulated function int FindForced(xPawn P)
{
    local int i;

    for ( i = 0; i < Forced.Length; i++ )
        if ( Forced[i].P == P )
            return i;
    return -1;
}

// as stock sets a pawn up (xPawn.PostNetReceive, PossessedBy), from scratch.
// Setup adds its species' taunts to the pawn's (SpeciesType.Setup), so the
// first setup's go first: else it'd keep, and play, ones its new mesh hasn't.
simulated function Force(xPawn P, int i, int c)
{
    P.TauntAnims.Length = 0;
    P.bAlreadySetup = false;
    P.Setup(Loaded[c].Rec, true);
    if ( P.Mesh != Loaded[c].M )
    {
        log(self$": setting up"@Loaded[c].Name@"failed, not forced again");
        Loaded[c].bFailed = true;
        return;
    }
    if ( i < 0 )
    {
        i = Forced.Length;
        Forced.Length = i + 1;
        Forced[i].P = P;
    }
    Forced[i].Char = c;
    if ( P.Skins.Length > 0 )
        Forced[i].Skin = P.Skins[0];
    else
        Forced[i].Skin = None;
}

defaultproperties
{
}
