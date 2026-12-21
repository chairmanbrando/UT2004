//==============================================================================
//  Corpse Gibs: explosions gib corpses lying around, not just the living.
//  - Stock ragdolls only get pushed around by damage. Most explosions also
//    only deal damage on the server, where a corpse is gone after a second,
//    so each client works out blasts against its own corpses instead: see
//    CorpseGibsInfo. No pawn class swap, so pawn-replacing mods still work.
//  - With bFullDeathThrow, a body starts its ragdoll with all of the killing
//    hit's momentum rather than stock's fixed throw, up to MaxThrowSpeed
//    (CorpseGibsInfo).
//  - With bBulletsKeepMomentum, bullets hitting a corpse push it instead of
//    stopping it dead (CorpseGibsInfo), offline and on a listen server.
//==============================================================================

class MutCorpseGibs extends Mutator;

var config bool bFullDeathThrow;
var config bool bBulletsKeepMomentum;
var config int MaxThrowSpeed;      // the most a shot or blast throws a corpse; 0 for no cap

var localized string FullDeathThrowText, FullDeathThrowDesc, MaxThrowText, MaxThrowDesc, KeepMomentumText, KeepMomentumDesc;

function PostBeginPlay()
{
    local CorpseGibsInfo Info;

    Super.PostBeginPlay();
    Info = Spawn(class'CorpseGibsInfo');
    Info.InitDeathThrow(bFullDeathThrow, Max(MaxThrowSpeed, 0), bBulletsKeepMomentum);
}

static function FillPlayInfo(PlayInfo PlayInfo)
{
    Super.FillPlayInfo(PlayInfo);
    PlayInfo.AddSetting(default.RulesGroup, "bFullDeathThrow", default.FullDeathThrowText, 0, 1, "Check");
    PlayInfo.AddSetting(default.RulesGroup, "MaxThrowSpeed", default.MaxThrowText, 0, 1, "Text", "4;0:9999");
    PlayInfo.AddSetting(default.RulesGroup, "bBulletsKeepMomentum", default.KeepMomentumText, 0, 1, "Check");
}

static event string GetDescriptionText(string PropName)
{
    switch ( PropName )
    {
        case "bFullDeathThrow": return default.FullDeathThrowDesc;
        case "MaxThrowSpeed":   return default.MaxThrowDesc;
        case "bBulletsKeepMomentum": return default.KeepMomentumDesc;
    }
    return Super.GetDescriptionText(PropName);
}

defaultproperties
{
    MaxThrowSpeed=1000
    bBulletsKeepMomentum=True
    KeepMomentumText="Bullets Don't Stop Corpses"
    KeepMomentumDesc="Assault Rifle and Minigun bullets normally stop a flying body dead. With this, they push it along like other shots do. Offline and for a listen server's host only: online, other players never see bullets hit their copy of a body."
    MaxThrowText="Max Corpse Throw Speed"
    MaxThrowDesc="The fastest a killing shot (with Full Death Throw) or a later blast can send a body, on top of how it was already moving. Running is 440; a point-blank rocket is about 500, a shock combo 1500. 0 for no limit."
    FullDeathThrowText="Full Death Throw"
    FullDeathThrowDesc="Bodies fly off with the full force of the shot that killed them, instead of the game's usual fixed toss. Rockets and combos launch them."
    FriendlyName="Corpse Gibs"
    Description="Explosions gib corpses before they fade away. Details: https://github.com/chairmanbrando/UT2004/blob/main/CorpseGibs/README.md"
    GroupName="CorpseGibs"
    bAddToServerPackages=True
}
