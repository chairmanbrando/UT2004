//==============================================================================
//  Corpse Gibs: explosions gib corpses lying around, not just the living.
//  - Stock ragdolls only get pushed around by damage. Most explosions also
//    only deal damage on the server, where a corpse is gone after a second,
//    so each client works out blasts against its own corpses instead: see
//    CorpseGibsInfo. No pawn class swap, so pawn-replacing mods still work.
//  - With bFullDeathThrow, a body starts its ragdoll with all of the killing
//    hit's momentum rather than stock's fixed throw (CorpseGibsInfo).
//==============================================================================

class MutCorpseGibs extends Mutator;

var config bool bFullDeathThrow;

var localized string FullDeathThrowText, FullDeathThrowDesc;

function PostBeginPlay()
{
    local CorpseGibsInfo Info;

    Super.PostBeginPlay();
    Info = Spawn(class'CorpseGibsInfo');
    Info.InitDeathThrow(bFullDeathThrow);
}

static function FillPlayInfo(PlayInfo PlayInfo)
{
    Super.FillPlayInfo(PlayInfo);
    PlayInfo.AddSetting(default.RulesGroup, "bFullDeathThrow", default.FullDeathThrowText, 0, 1, "Check");
}

static event string GetDescriptionText(string PropName)
{
    switch ( PropName )
    {
        case "bFullDeathThrow": return default.FullDeathThrowDesc;
    }
    return Super.GetDescriptionText(PropName);
}

defaultproperties
{
    FullDeathThrowText="Full Death Throw"
    FullDeathThrowDesc="Bodies fly off with the full force of the shot that killed them, instead of the game's usual fixed toss. Rockets and combos launch them."
    FriendlyName="Corpse Gibs"
    Description="Explosions gib corpses before they fade away. Details: https://github.com/chairmanbrando/UT2004/blob/main/CorpseGibs/README.md"
    GroupName="CorpseGibs"
    bAddToServerPackages=True
}
