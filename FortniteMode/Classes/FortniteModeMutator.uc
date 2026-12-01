//==============================================================================
//  Fortnite Mode: play in third person. Players get FortnitePlayer, which aims
//  at the crosshair in behind view (stock fires every shot level there) and
//  starts each life in it, and with bLockThirdPerson keeps players in it on
//  foot. Behind view (F4) is allowed online too.
//  The game's player controller is swapped only if it's stock's (xPlayer):
//  another mod's controller (UTComp's, say) is left alone, as is aiming then.
//==============================================================================

class FortniteModeMutator extends Mutator
    config;

var config bool bLockThirdPerson;
var config bool bAllowSprint;
var config bool bSprintFOV;

var localized string ThirdPersonDisplayText, ThirdPersonDescText;
var localized string SprintDisplayText, SprintDescText;
var localized string SprintFOVDisplayText, SprintFOVDescText;

// before anyone joins, so everyone gets ours
function PostBeginPlay()
{
    local class<PlayerController> Old;

    Super.PostBeginPlay();
    Level.Game.bAllowBehindView = true;

    Old = Level.Game.PlayerControllerClass;
    if ( Old == None )
        Old = class<PlayerController>(DynamicLoadObject(Level.Game.PlayerControllerClassName, class'Class', true));
    if ( Old == class'xPlayer' )
    {
        Level.Game.PlayerControllerClassName = string(class'FortnitePlayer');
        Level.Game.PlayerControllerClass = class'FortnitePlayer';
    }
    else
        log(self$": the game's player controller is"@Level.Game.PlayerControllerClassName$", not xPlayer; left as is, and behind-view aiming with it");
}

static function FillPlayInfo(PlayInfo PlayInfo)
{
    Super.FillPlayInfo(PlayInfo);
    PlayInfo.AddSetting(default.RulesGroup, "bLockThirdPerson", default.ThirdPersonDisplayText, 0, 1, "Check");
    PlayInfo.AddSetting(default.RulesGroup, "bAllowSprint", default.SprintDisplayText, 0, 2, "Check");
    PlayInfo.AddSetting(default.RulesGroup, "bSprintFOV", default.SprintFOVDisplayText, 0, 3, "Check");
}

static event string GetDescriptionText(string PropName)
{
    if ( PropName == "bLockThirdPerson" )
        return default.ThirdPersonDescText;
    if ( PropName == "bAllowSprint" )
        return default.SprintDescText;
    if ( PropName == "bSprintFOV" )
        return default.SprintFOVDescText;
    return Super.GetDescriptionText(PropName);
}

defaultproperties
{
    ThirdPersonDisplayText="Lock Third Person"
    ThirdPersonDescText="Players on foot can't switch to first person (F4 or behindview 0). Each life starts in third person either way."
    bAllowSprint=True
    SprintDisplayText="Sprinting"
    SprintDescText="A bindable Sprint button: 40% faster moving forward, no firing. Does nothing during a Speed combo."
    SprintFOVDisplayText="Sprint Widens View"
    SprintFOVDescText="Sprinting widens the field of view by up to 10%, following your speed up to a sprint and back down."
    GroupName="FortniteMode"
    bAddToServerPackages=True
    FriendlyName="Fortnite Mode"
    Description="Third person that works: in behind view (F4) your shots go where the crosshair points, not level. Each life starts in it. Adds bindable Sprint and Swap Camera Shoulder controls. Details: https://github.com/chairmanbrando/UT2004/blob/main/FortniteMode/README.md"
}
