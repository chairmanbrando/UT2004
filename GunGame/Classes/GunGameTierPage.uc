//==============================================================================
//  Gun Game's tier editor: the "Tiers" button in its game rules (a Custom
//  PlayInfo setting, as Invasion's waves are) opens this. Laid out like the
//  mutator tab: weapons on the left, the ladder on the right. Unlike
//  mutators, a weapon can go on the ladder any number of times, and the
//  ladder keeps its order, which the Move buttons change.
//  - Add puts the weapon after the selected tier (or at the end).
//  - A tier's ammo overrides (Ammo, AltAmmo) carry over, but are set in the ini.
//  The weapon list is the game's cache (CacheManager), as the mutator tab's is,
//  plus ExtraWeapons the cache leaves out (the instagib rifle, and Dual Assault
//  Rifles: two at once).
//==============================================================================

class GunGameTierPage extends GUICustomPropertyPage;

var automated GUISectionBackground sb_Tiers;
var automated GUIListBox lb_Weapons, lb_Tiers;
var automated GUIButton b_AddTier, b_RemoveTier, b_Up, b_Down, b_Defaults;

var array<GunGame.TierEntry> Entries;   // the ladder being edited
var array<CacheManager.WeaponRecord> Records;
var int MaxTiers;                       // GunGameGRI's TierWeapons size
var array<string> HiddenWeapons;        // the painters and the AVRiL
var array<string> ExtraWeapons;         // not in the cache: the instagib rifle, Dual Assault Rifles

var localized string WeaponsCaption, TiersCaption;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
    local int i;

    Super.InitComponent(MyController, MyOwner);

    // the lists are placed inside the frames by their own positions (a managed
    // component keeps its own height, which a list doesn't have)
    sb_Main.Caption = WeaponsCaption;
    sb_Main.bBoundToParent = true;
    sb_Main.bScaleToParent = true;
    sb_Main.SetPosition(0.03, 0.08, 0.38, 0.76);
    sb_Tiers.Caption = TiersCaption;

    class'CacheManager'.static.GetWeaponList(Records);
    for ( i = 0; i < Records.Length; i++ )
        if ( !IsHidden(Records[i].ClassName) )
            lb_Weapons.List.Add(Records[i].FriendlyName,, Records[i].ClassName);

    // weapons the cache leaves out (CacheExempt), named by their ItemName
    for ( i = 0; i < ExtraWeapons.Length; i++ )
        if ( class<Weapon>(DynamicLoadObject(ExtraWeapons[i], class'Class', true)) != None )
            lb_Weapons.List.Add(WeaponName(ExtraWeapons[i]),, ExtraWeapons[i]);

    lb_Weapons.List.OnDblClick = WeaponDblClick;
    lb_Tiers.List.OnDblClick = TierDblClick;
}

// weapons left out of the list: not made for shooting players
function bool IsHidden(string ClassName)
{
    local int i;

    for ( i = 0; i < HiddenWeapons.Length; i++ )
        if ( HiddenWeapons[i] ~= ClassName )
            return true;
    return false;
}

function SetOwner(GUIComponent NewOwner)
{
    Super.SetOwner(NewOwner);
    t_WindowTitle.Caption = Item.DisplayName;
    ParseTiers(Item.Value);
    RefreshTiers(0);
}

// From the property's text: ((WeaponClassName="...",Ammo=0,AltAmmo=0),(...))
function ParseTiers(string V)
{
    local array<string> Parts;
    local string S;
    local int i, n;

    Entries.Length = 0;
    if ( Left(V, 2) == "((" )
        V = Mid(V, 2);
    if ( Right(V, 2) == "))" )
        V = Left(V, Len(V) - 2);
    if ( V == "" )
        return;

    Split(V, "),(", Parts);
    for ( i = 0; i < Parts.Length; i++ )
    {
        S = ParseOption(Parts[i], ",", "WeaponClassName");
        Strip(S, "\"");
        if ( S == "" )
            continue;
        n = Entries.Length;
        Entries.Length = n + 1;
        Entries[n].WeaponClassName = S;
        Entries[n].Ammo = int(ParseOption(Parts[i], ",", "Ammo"));
        Entries[n].AltAmmo = int(ParseOption(Parts[i], ",", "AltAmmo"));
    }
}

// back into the property's text, for the PlayInfo panel to store
function string GetDataString()
{
    local string S;
    local int i;

    S = "(";
    for ( i = 0; i < Entries.Length; i++ )
    {
        if ( i > 0 )
            S $= ",";
        S $= "(WeaponClassName=\"" $ Entries[i].WeaponClassName $ "\",Ammo=" $ Entries[i].Ammo $ ",AltAmmo=" $ Entries[i].AltAmmo $ ")";
    }
    return S $ ")";
}

// the ladder list from Entries, numbered, with Sel selected
function RefreshTiers(int Sel)
{
    local int i;

    lb_Tiers.List.bNotify = false;
    lb_Tiers.List.Clear();
    for ( i = 0; i < Entries.Length; i++ )
        lb_Tiers.List.Add((i + 1) $ ". " $ WeaponName(Entries[i].WeaponClassName));
    lb_Tiers.List.bNotify = true;
    if ( Entries.Length > 0 )
        lb_Tiers.List.SetIndex(Clamp(Sel, 0, Entries.Length - 1));
    UpdateButtons();
}


function string WeaponName(string ClassName)
{
    local class<Weapon> W;
    local int i;

    for ( i = 0; i < Records.Length; i++ )
        if ( Records[i].ClassName ~= ClassName )
            return Records[i].FriendlyName;
    W = class<Weapon>(DynamicLoadObject(ClassName, class'Class', true));
    if ( W != None )
        return W.default.ItemName;
    return ClassName;
}


function UpdateButtons()
{
    local int i;

    i = lb_Tiers.List.Index;
    SetEnabled(b_AddTier, Entries.Length < MaxTiers && lb_Weapons.List.Index >= 0);
    SetEnabled(b_RemoveTier, i >= 0 && i < Entries.Length);
    SetEnabled(b_Up, i > 0 && i < Entries.Length);
    SetEnabled(b_Down, i >= 0 && i < Entries.Length - 1);
}

function SetEnabled(GUIComponent C, bool bEnabled)
{
    if ( bEnabled )
        C.EnableMe();
    else
        C.DisableMe();
}

function AddTier()
{
    local string ClassName;
    local int i;

    ClassName = lb_Weapons.List.GetExtra();
    if ( ClassName == "" || Entries.Length >= MaxTiers )
        return;
    i = lb_Tiers.List.Index;
    if ( i < 0 || i >= Entries.Length )
        i = Entries.Length - 1;
    i++;
    Entries.Insert(i, 1);
    Entries[i].WeaponClassName = ClassName;
    RefreshTiers(i);
}

function RemoveTier()
{
    local int i;

    i = lb_Tiers.List.Index;
    if ( i < 0 || i >= Entries.Length )
        return;
    Entries.Remove(i, 1);
    RefreshTiers(i);
}

// moves the selected tier by Dir (-1 up, 1 down)
function MoveTier(int Dir)
{
    local GunGame.TierEntry T;
    local int i;

    i = lb_Tiers.List.Index;
    if ( i < 0 || i >= Entries.Length || i + Dir < 0 || i + Dir >= Entries.Length )
        return;
    T = Entries[i];
    Entries[i] = Entries[i + Dir];
    Entries[i + Dir] = T;
    RefreshTiers(i + Dir);
}


function bool InternalOnClick(GUIComponent Sender)
{
    if ( Sender == b_AddTier )
        AddTier();
    else if ( Sender == b_RemoveTier )
        RemoveTier();
    else if ( Sender == b_Up )
        MoveTier(-1);
    else if ( Sender == b_Down )
        MoveTier(1);

    else if ( Sender == b_Defaults )
    {
        Entries = class'GunGame'.default.DefaultTiers;
        RefreshTiers(0);
    }
    else
        return Super.InternalOnClick(Sender);
    return true;
}

function bool WeaponDblClick(GUIComponent Sender)
{
    AddTier();
    return true;
}

function bool TierDblClick(GUIComponent Sender)
{
    RemoveTier();
    return true;
}

function InternalListChange(GUIComponent Sender)
{
    UpdateButtons();
}

defaultproperties
{
    Begin Object Class=AltSectionBackground Name=TiersBackground
        WinTop=0.080000
        WinLeft=0.590000
        WinWidth=0.380000
        WinHeight=0.760000
        bBoundToParent=True
        bScaleToParent=True
        OnPreDraw=TiersBackground.InternalPreDraw
    End Object
    sb_Tiers=AltSectionBackground'GunGame.GunGameTierPage.TiersBackground'

    Begin Object Class=GUIListBox Name=WeaponsList
        bVisibleWhenEmpty=True
        bSorted=True
        OnCreateComponent=WeaponsList.InternalOnCreateComponent
        Hint="Weapons to add to the ladder. Double-click to add one."
        WinTop=0.160000
        WinLeft=0.050000
        WinWidth=0.340000
        WinHeight=0.650000
        bBoundToParent=True
        bScaleToParent=True
        TabOrder=0
        OnChange=GunGameTierPage.InternalListChange
    End Object
    lb_Weapons=GUIListBox'GunGame.GunGameTierPage.WeaponsList'

    Begin Object Class=GUIListBox Name=TiersList
        bVisibleWhenEmpty=True
        OnCreateComponent=TiersList.InternalOnCreateComponent
        Hint="The ladder, from the first tier to the last. Double-click to remove one."
        WinTop=0.160000
        WinLeft=0.610000
        WinWidth=0.340000
        WinHeight=0.650000
        bBoundToParent=True
        bScaleToParent=True
        TabOrder=6
        OnChange=GunGameTierPage.InternalListChange
    End Object
    lb_Tiers=GUIListBox'GunGame.GunGameTierPage.TiersList'

    Begin Object Class=GUIButton Name=AddTierButton
        Caption="Add"
        Hint="Adds the weapon as a tier after the selected one. Weapons can be added more than once."
        WinTop=0.150000
        WinLeft=0.425000
        WinWidth=0.150000
        WinHeight=0.055000
        bBoundToParent=True
        bScaleToParent=True
        TabOrder=1
        OnClickSound=CS_Up
        OnClick=GunGameTierPage.InternalOnClick
        OnKeyEvent=AddTierButton.InternalOnKeyEvent
    End Object
    b_AddTier=GUIButton'GunGame.GunGameTierPage.AddTierButton'

    Begin Object Class=GUIButton Name=RemoveTierButton
        Caption="Remove"
        Hint="Removes the selected tier."
        WinTop=0.220000
        WinLeft=0.425000
        WinWidth=0.150000
        WinHeight=0.055000
        bBoundToParent=True
        bScaleToParent=True
        TabOrder=2
        OnClickSound=CS_Down
        OnClick=GunGameTierPage.InternalOnClick
        OnKeyEvent=RemoveTierButton.InternalOnKeyEvent
    End Object
    b_RemoveTier=GUIButton'GunGame.GunGameTierPage.RemoveTierButton'

    Begin Object Class=GUIButton Name=UpButton
        Caption="Move Up"
        Hint="Moves the selected tier earlier in the ladder."
        WinTop=0.330000
        WinLeft=0.425000
        WinWidth=0.150000
        WinHeight=0.055000
        bBoundToParent=True
        bScaleToParent=True
        TabOrder=3
        OnClick=GunGameTierPage.InternalOnClick
        OnKeyEvent=UpButton.InternalOnKeyEvent
    End Object
    b_Up=GUIButton'GunGame.GunGameTierPage.UpButton'

    Begin Object Class=GUIButton Name=DownButton
        Caption="Move Down"
        Hint="Moves the selected tier later in the ladder."
        WinTop=0.400000
        WinLeft=0.425000
        WinWidth=0.150000
        WinHeight=0.055000
        bBoundToParent=True
        bScaleToParent=True
        TabOrder=4
        OnClick=GunGameTierPage.InternalOnClick
        OnKeyEvent=DownButton.InternalOnKeyEvent
    End Object
    b_Down=GUIButton'GunGame.GunGameTierPage.DownButton'

    Begin Object Class=GUIButton Name=DefaultsButton
        Caption="Defaults"
        Hint="Puts back Gun Game's standard ladder."
        WinTop=0.510000
        WinLeft=0.425000
        WinWidth=0.150000
        WinHeight=0.055000
        bBoundToParent=True
        bScaleToParent=True
        TabOrder=5
        OnClick=GunGameTierPage.InternalOnClick
        OnKeyEvent=DefaultsButton.InternalOnKeyEvent
    End Object
    b_Defaults=GUIButton'GunGame.GunGameTierPage.DefaultsButton'

    MaxTiers=32
    HiddenWeapons(0)="XWeapons.Painter"
    HiddenWeapons(1)="OnslaughtFull.ONSPainter"
    HiddenWeapons(2)="Onslaught.ONSAVRiL"
    ExtraWeapons(0)="XWeapons.SuperShockRifle"
    ExtraWeapons(1)="GunGame.DualAssaultRifle"
    WeaponsCaption="Weapons"
    TiersCaption="Tiers"
    DefaultLeft=0.100000
    DefaultTop=0.100000
    DefaultWidth=0.800000
    DefaultHeight=0.800000
    WinTop=0.100000
    WinLeft=0.100000
    WinWidth=0.800000
    WinHeight=0.800000
}
