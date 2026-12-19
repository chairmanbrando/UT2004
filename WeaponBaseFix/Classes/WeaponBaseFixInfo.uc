//==============================================================================
//  Fixes the weapon bases wherever they're drawn: the server unless it's
//  dedicated, and every client, which gets this as it joins (bAlwaysRelevant).
//  A base counts as caught in the conversion if it has UT2004's mesh (its
//  class's NewStaticMesh) and its skins are only the old texture (OldSkin), so
//  a mapper's own skins are left alone.
//==============================================================================

class WeaponBaseFixInfo extends ReplicationInfo;

var Material OldSkin;

simulated event PostBeginPlay()
{
    Super.PostBeginPlay();
    if ( Level.NetMode != NM_DedicatedServer )
        FixBases();
}

simulated function FixBases()
{
    local xWeaponBase B;
    local int i, Fixed;

    foreach AllActors(class'xWeaponBase', B)
    {
        if ( B.NewStaticMesh == None || B.StaticMesh != B.NewStaticMesh || B.Skins.Length == 0 )
            continue;
        for ( i = 0; i < B.Skins.Length; i++ )
            if ( B.Skins[i] != None && B.Skins[i] != OldSkin )
                break;
        if ( i < B.Skins.Length )
            continue;
        B.Skins.Length = 0;
        Fixed++;
    }
    if ( Fixed > 0 )
        log(self$" fixed"@Fixed@"weapon base skins");
}

defaultproperties
{
    OldSkin=Texture'XGameTextures.WildcardChargerTex'
}
