//==============================================================================
//  Brightens player models, and the weapons they hold, on every client.
//  AmbientGlow and bUnlit only affect rendering and aren't replicated, so this
//  replicates the settings and each client applies them to the xPawns it sees
//  plus their attached weapon models (WeaponAttachments, incl. dual rifles).
//  - PawnGlow: minimum brightness (stock 40, or 20 with bright skins); 0 leaves
//    it stock. 255 would make models pulse, so the setting stops at 254.
//  - bFullBright: no lighting at all, full texture brightness.
//  Dead (torn off) pawns get their stock lighting back, once, so corpses are
//  lit like the level and don't distract. Pawns already de-res'ing are left
//  alone, since the de-res effect sets its own glow.
//  Either setting can change mid-match ("mutate brightness", "mutate unlit"):
//  living pawns and their weapons get their stock lighting back first, then
//  the new settings are applied as usual.
//==============================================================================

class PawnBrightness extends ReplicationInfo;

var byte PawnGlow;
var bool bFullBright;
var byte AppliedGlow;           // the settings last applied here, to spot a change
var bool bAppliedFullBright;

// each brightened pawn's own AmbientGlow, from before it was raised, to put
// back when it dies
struct GlowRecord
{
    var xPawn P;
    var byte Glow;
};
var array<GlowRecord> Records;

replication
{
    reliable if ( Role == ROLE_Authority )
        PawnGlow, bFullBright;
}

simulated function PostBeginPlay()
{
    Super.PostBeginPlay();
    if ( Level.NetMode != NM_DedicatedServer )
        SetTimer(0.2, true);
}

// on a timer rather than once per pawn, since skin setup can reset AmbientGlow
// after a pawn appears, and weapon attachments change whenever weapons switch
simulated function Timer()
{
    local xPawn P;
    local int i;

    if ( PawnGlow != AppliedGlow || bFullBright != bAppliedFullBright )
    {
        Unbrighten();
        AppliedGlow = PawnGlow;
        bAppliedFullBright = bFullBright;
    }

    RestoreDead();

    foreach DynamicActors(class'xPawn', P)
    {
        if ( P.bTearOff || P.bDeleteMe )
            continue;
        if ( PawnGlow > 0 && P.AmbientGlow != PawnGlow )
            Record(P);
        Brighten(P);
        for ( i = 0; i < P.Attached.Length; i++ )
            if ( WeaponAttachment(P.Attached[i]) != None )
                Brighten(P.Attached[i]);
    }
}

// remembers P's current AmbientGlow, its own (stock or bright skins), before
// it's raised; again if skin setup has since reset it
simulated function Record(xPawn P)
{
    local int i;

    for ( i = 0; i < Records.Length; i++ )
        if ( Records[i].P == P )
            break;
    if ( i == Records.Length )
    {
        Records.Length = i + 1;
        Records[i].P = P;
    }
    Records[i].Glow = P.AmbientGlow;
}

// gives dead pawns their stock lighting back, then forgets them (and any
// that are gone)
simulated function RestoreDead()
{
    local xPawn P;
    local int i;

    for ( i = Records.Length - 1; i >= 0; i-- )
    {
        P = Records[i].P;
        if ( P == None || P.bDeleteMe )
        {
            Records.Remove(i, 1);
            continue;
        }
        if ( !P.bTearOff )
            continue;
        if ( !P.bDeRes )
            P.AmbientGlow = Records[i].Glow;
        Records.Remove(i, 1);
    }

    // full bright doesn't need a record: pawns are lit normally in stock
    if ( bFullBright )
        foreach DynamicActors(class'xPawn', P)
            if ( P.bTearOff && P.bUnlit && !P.bDeleteMe )
                P.bUnlit = false;
}

// Undoes the last applied settings on living pawns and their weapons: each
// pawn's own glow from its record, weapons' from their class, and lighting
// back on. Dead ones were already restored (RestoreDead).
simulated function Unbrighten()
{
    local xPawn P;
    local int i;

    for ( i = 0; i < Records.Length; i++ )
    {
        P = Records[i].P;
        if ( P != None && !P.bDeleteMe && !P.bTearOff && !P.bDeRes )
            P.AmbientGlow = Records[i].Glow;
    }
    Records.Length = 0;

    foreach DynamicActors(class'xPawn', P)
    {
        if ( P.bTearOff || P.bDeleteMe )
            continue;
        if ( bAppliedFullBright )
            P.bUnlit = false;
        for ( i = 0; i < P.Attached.Length; i++ )
            if ( WeaponAttachment(P.Attached[i]) != None )
            {
                if ( AppliedGlow > 0 )
                    P.Attached[i].AmbientGlow = P.Attached[i].default.AmbientGlow;
                if ( bAppliedFullBright )
                    P.Attached[i].bUnlit = P.Attached[i].default.bUnlit;
            }
    }
}

simulated function Brighten(Actor A)
{
    if ( PawnGlow > 0 && A.AmbientGlow != PawnGlow )
        A.AmbientGlow = PawnGlow;
    if ( bFullBright && !A.bUnlit )
        A.bUnlit = true;
}

defaultproperties
{
}
