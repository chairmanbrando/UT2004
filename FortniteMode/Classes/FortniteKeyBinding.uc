//==============================================================================
//  Adds Fortnite Mode's commands to the controls menu. The menu finds this
//  through the Object= line in FortniteMode.int.
//==============================================================================

class FortniteKeyBinding extends GUIUserKeyBinding;

defaultproperties
{
    KeyData(0)=(KeyLabel="Fortnite Mode",bIsSection=True)
    KeyData(1)=(Alias="SwapShoulder",KeyLabel="Swap Camera Shoulder")
    KeyData(2)=(Alias="Button bSprint",KeyLabel="Sprint")
}
