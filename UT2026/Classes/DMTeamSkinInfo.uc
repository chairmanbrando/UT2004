//==============================================================================
//  Spawned by UT2026Mutator with bDMTeamSkins, outside team games; run on
//  each client, it splits the team-coloured skins between everyone, red and
//  blue in turn by PlayerID (players and bots get theirs one after another,
//  so it comes out even), and keeps each player's for the match.
//  - Stock, with GRI.bForceTeamSkins (which the mutator also sets, so the
//    first setup is already a team skin), gives every model its species'
//    colour (SpeciesType.DMTeam): red but for the robots, Juggernauts and
//    Skaarj, so with forced models everyone can be one colour.
//  - Re-skinned as stock re-skins on a team change (SpeciesType.SetTeamSkin,
//    which records the colour as xPawn.TeamSkin), with the record the pawn
//    was set up with: its own character's, the default character's if this
//    client forces that (xPawn.ForceDefaultCharacter), or ForceModelInfo's.
//    SetTeamSkin uses the bright version where there is one (DMMutator's
//    bBrightSkins, on by default): only the UT2003 characters have them.
//  - A forced pawn waits for ForceModelInfo to set it up, and is told its
//    new skin (NoteSkin), so it doesn't take the change for stock's and set
//    the pawn up again.
//  - Not while invisible (its skins are the invisibility material then), and
//    not for corpses, which keep theirs.
//==============================================================================

class DMTeamSkinInfo extends ReplicationInfo;

var ForceModelInfo ForceModel;
var bool bLookedForForceModel;

simulated function Tick(float DeltaTime)
{
    local xPawn P;
    local int Team;
    local xUtil.PlayerRecord Rec;

    if ( Level.NetMode == NM_DedicatedServer )
    {
        Disable('Tick');
        return;
    }
    if ( !bLookedForForceModel )
    {
        foreach DynamicActors(class'ForceModelInfo', ForceModel)
            break;
        // it can reach a client after this does
        bLookedForForceModel = ( ForceModel != None || Level.TimeSeconds > 5 );
    }

    foreach DynamicActors(class'xPawn', P)
    {
        if ( P.bTearOff || P.bDeleteMe || P.bDeRes || P.bInvis || !P.bAlreadySetup || P.Species == None )
            continue;
        if ( P.PlayerReplicationInfo == None || P.PlayerReplicationInfo.Team != None )
            continue;
        Team = P.PlayerReplicationInfo.PlayerID % 2;
        if ( P.TeamSkin == Team )
            continue;
        if ( !RecordFor(P, Rec) )
            continue;
        P.Species.static.SetTeamSkin(P, Rec, Team);
        if ( ForceModel != None )
            ForceModel.NoteSkin(P);
    }
}

// the record P was set up with; false if it's still to be forced
simulated function bool RecordFor(xPawn P, out xUtil.PlayerRecord Rec)
{
    if ( ForceModel != None )
        return ForceModel.RecordFor(P, Rec);
    Rec = class'xUtil'.static.FindPlayerRecord(P.PlayerReplicationInfo.CharacterName);
    if ( Rec.Species == None || P.ForceDefaultCharacter() )
        Rec = class'xUtil'.static.FindPlayerRecord(P.GetDefaultCharacter());
    return ( Rec.Species != None );
}
