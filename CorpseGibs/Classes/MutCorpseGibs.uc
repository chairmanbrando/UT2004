//==============================================================================
//  Corpse Gibs: explosions gib corpses lying around, not just the living.
//  - Stock ragdolls only get pushed around by damage. Most explosions also
//    only deal damage on the server, where a corpse is gone after a second,
//    so each client works out blasts against its own corpses instead: see
//    CorpseGibsInfo. No pawn class swap, so pawn-replacing mods still work.
//==============================================================================

class MutCorpseGibs extends Mutator;

function PostBeginPlay()
{
    Super.PostBeginPlay();
    Spawn(class'CorpseGibsInfo');
}

defaultproperties
{
    FriendlyName="Corpse Gibs"
    Description="Explosions gib corpses before they fade away. Details: https://github.com/chairmanbrando/UT2004/blob/main/CorpseGibs/README.md"
    GroupName="CorpseGibs"
    bAddToServerPackages=True
}
