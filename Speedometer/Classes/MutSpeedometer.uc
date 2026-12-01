//==============================================================================
//  Speedometer: your speed on the HUD. Spawns a SpeedometerInfo, which gives
//  each client's HUD a SpeedometerOverlay.
//==============================================================================

class MutSpeedometer extends Mutator;

function PostBeginPlay()
{
    Super.PostBeginPlay();
    Spawn(class'SpeedometerInfo');
}

defaultproperties
{
    GroupName="Speedometer"
    FriendlyName="Speedometer"
    Description="Shows your horizontal (2D) and full (3D) speed on the HUD, in Unreal units per second, each with the highest it reached in the last second. Normal running speed is 440."
    bAddToServerPackages=True
}
