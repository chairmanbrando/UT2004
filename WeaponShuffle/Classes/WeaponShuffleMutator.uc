//==============================================================================
//  Weapon Shuffle: moves the map's weapons between its weapon bases.
//  - On its first tick, once every actor has started up (so after every other
//    mutator's replacements), each weapon base holding an ordinary weapon is
//    found with its pickup. Superweapons (inventory group 0, as
//    xWeaponBase.PostBeginPlay judges them), weapon lockers and wildcard bases
//    (not xWeaponBases) stay put.
//  - The map's saved layout (WeaponShuffleLayout, WeaponShuffle.ini) is used
//    if there is one; otherwise each base, with ShuffleChance percent, swaps
//    with another at random. Swapping keeps the map's set of weapons.
//  - With bSkipTeamGames, team games other than Team Deathmatch (CTF, Double
//    Domination, Bombing Run...) aren't shuffled at random, as their maps are
//    balanced between the teams; a saved layout is still used, and the
//    mutate commands still work.
//  - A swap moves the pickups themselves, not new ones, so whatever other
//    mutators put there stays, and relinks them: the base's pickup, the
//    pickup's base, its bot marker (InventorySpot), and the base's event.
//  - With AmmoMode on, each ammo pickup placed in the map belongs to the
//    nearest base that started with its weapon (1: within AmmoRadius of it;
//    2: however far) and, after every layout change, is ammo for the weapon
//    that base holds: the same fire mode's, or the first's. It's replaced
//    with a fresh pickup on the same spot, linked as it was (bot marker,
//    event, tag). Ammo for weapons only in lockers or wildcards stays.
//  - "mutate shuffle" reshuffles from the map's own layout mid-match,
//    "mutate shuffle save" saves the current layout for this map, and
//    "mutate shuffle skip" saves that this map is never shuffled, "mutate
//    shuffle clear" deletes what's saved, and "mutate unshuffle" puts the
//    map's own layout back. Offline, from a listen server's host, or from an
//    admin.
//  Layouts are saved as which base's original weapon each base holds, by
//  actor name, so they still work with other weapon mutators.
//==============================================================================

class WeaponShuffleMutator extends Mutator
    config;

var config int ShuffleChance;
var config bool bSkipTeamGames;
var config int AmmoMode;        // 0 off, 1 near bases (AmmoRadius), 2 all
var config float AmmoRadius;
var float AmmoMaxRaise, AmmoRaiseStep;  // how far up a new ammo pickup is tried, and by how much each time

var bool bStarted;
var array<xWeaponBase> Bases;
var array<Pickup> Items;    // the pickup at each base now
var array<int> From;        // which base's original pickup that is
var array< class<Weapon> > OrigWeapons;   // each base's weapon at the start
var WeaponShuffleLayout Layout;

// An ammo pickup that follows a base's weapon: where it sits (its bottom, as
// pickups of other heights stand on the same spot), which base and fire
// mode's ammo it was, and its map links
struct AmmoSpot
{
    var Pickup Item;
    var class<Pickup> OrigClass;
    var vector Bottom;
    var rotator Rot;
    var int Base, Mode;
    var InventorySpot Marker;
    var name Tag, Event;
};
var array<AmmoSpot> AmmoSpots;

var localized string ChanceDisplayText, ChanceDescText, SkipTeamGamesDisplayText, SkipTeamGamesDescText;
var localized string AmmoModeDisplayText, AmmoModeDescText, AmmoModeOptions;
var localized string AmmoRadiusDisplayText, AmmoRadiusDescText;
var localized string ShuffledText, UnshuffledText, SavedText, SkipText, ClearedText, NoBasesText, UsageText;

function Tick(float DeltaTime)
{
    if ( !bStarted )
    {
        bStarted = true;
        FindBases();
        if ( Bases.Length > 1 )
        {
            if ( AmmoMode > 0 )
                FindAmmo();
            if ( !LoadLayout() )
            {
                if ( IsSkippedGame() )
                    log(self$": not shuffling"@GetURLMap()@"in"@Level.Game.Class$", a team game other than Team Deathmatch");
                else
                    Shuffle();
            }
        }
    }
    Disable('Tick');
}

// a team game other than Team Deathmatch, with bSkipTeamGames
function bool IsSkippedGame()
{
    return ( bSkipTeamGames && Level.Game.bTeamGame && !Level.Game.IsA('xTeamGame') );
}

// Every weapon base with an ordinary weapon and a pickup found for it
function FindBases()
{
    local xWeaponBase B;
    local Pickup P;
    local int i;

    foreach AllActors(class'xWeaponBase', B)
    {
        if ( B.WeaponType == None || B.WeaponType.default.InventoryGroup == 0 )
            continue;
        P = BasePickup(B);
        if ( P == None )
            continue;
        i = Bases.Length;
        Bases[i] = B;
        Items[i] = P;
        From[i] = i;
        OrigWeapons[i] = PickupWeapon(P, B);
    }
}

// The weapon a base's pickup gives: its own (another mutator's replacement
// may not match the base's WeaponType), or else the base's
function class<Weapon> PickupWeapon(Pickup P, xWeaponBase B)
{
    if ( P != None && class<Weapon>(P.InventoryType) != None )
        return class<Weapon>(P.InventoryType);
    return B.WeaponType;
}

// A weapon's ammo pickup for a fire mode, if it has one
function class<Pickup> AmmoPickupOf(class<Weapon> W, int Mode)
{
    local class<Ammunition> A;

    if ( W == None || W.default.FireModeClass[Mode] == None )
        return None;
    A = W.default.FireModeClass[Mode].default.AmmoClass;
    if ( A == None )
        return None;
    return A.default.PickupClass;
}

// Each ammo pickup placed in the map goes with the nearest base that started
// with its weapon (with AmmoMode 1, only within AmmoRadius of it)
function FindAmmo()
{
    local Ammo A;
    local class<Pickup> AmmoClass;
    local float Dist, BestDist;
    local int i, m, Best, BestMode, n;

    foreach DynamicActors(class'Ammo', A)
    {
        if ( A.bDropped )
            continue;
        Best = -1;
        for ( i = 0; i < Bases.Length; i++ )
        {
            for ( m = 0; m < 2; m++ )
            {
                AmmoClass = AmmoPickupOf(OrigWeapons[i], m);
                if ( AmmoClass == None || !ClassIsChildOf(A.Class, AmmoClass) )
                    continue;
                Dist = VSize(A.Location - Bases[i].Location);
                if ( (AmmoMode == 1 && Dist > AmmoRadius) || (Best >= 0 && Dist >= BestDist) )
                    break;
                Best = i;
                BestMode = m;
                BestDist = Dist;
                break;
            }
        }
        if ( Best < 0 )
            continue;

        n = AmmoSpots.Length;
        AmmoSpots.Length = n + 1;
        AmmoSpots[n].Item = A;
        AmmoSpots[n].OrigClass = A.Class;
        AmmoSpots[n].Bottom = A.Location - A.CollisionHeight * vect(0,0,1);
        AmmoSpots[n].Rot = A.Rotation;
        AmmoSpots[n].Base = Best;
        AmmoSpots[n].Mode = BestMode;
        AmmoSpots[n].Marker = A.MyMarker;
        AmmoSpots[n].Tag = A.Tag;
        AmmoSpots[n].Event = A.Event;
    }
}

// Each tracked ammo pickup becomes ammo for the weapon now at its base, for
// the same fire mode (or the first, if that has none), or goes back to what
// the map had if that weapon has no ammo pickup at all
function UpdateAmmo()
{
    local class<Pickup> Want;
    local int i;

    for ( i = 0; i < AmmoSpots.Length; i++ )
    {
        Want = AmmoPickupOf(PickupWeapon(Items[AmmoSpots[i].Base], Bases[AmmoSpots[i].Base]), AmmoSpots[i].Mode);
        if ( Want == None )
            Want = AmmoPickupOf(PickupWeapon(Items[AmmoSpots[i].Base], Bases[AmmoSpots[i].Base]), 0);
        if ( Want == None )
            Want = AmmoSpots[i].OrigClass;
        if ( AmmoSpots[i].Item == None || AmmoSpots[i].Item.bDeleteMe || AmmoSpots[i].Item.Class != Want )
            ReplaceAmmo(i, Want);
    }
}

// A fresh pickup of the class in the old one's spot, linked as it was.
// Pickups collide with the world (Pickup.bCollideWorld) and spawn only where
// they fit, and mappers place them by eye: a tall pickup's collision can sink
// into the floor where its mesh sits on it, so a shorter one standing on the
// same bottom is buried. Where it won't fit, it's tried AmmoRaiseStep higher
// each time, up to AmmoMaxRaise, so it ends up just clear of the floor.
// The spawn goes through the mutator chain; if a mutator replaces it, its
// replacement is found where it spawned.
function ReplaceAmmo(int i, class<Pickup> NewClass)
{
    local Pickup Old, Fresh;
    local vector Start, Loc;
    local float Raise;

    Old = AmmoSpots[i].Item;
    Start = AmmoSpots[i].Bottom + NewClass.default.CollisionHeight * vect(0,0,1);
    for ( Raise = 0; Raise <= AmmoMaxRaise && Fresh == None; Raise += AmmoRaiseStep )
    {
        Loc = Start + Raise * vect(0,0,1);
        Fresh = Spawn(NewClass,, AmmoSpots[i].Tag, Loc, AmmoSpots[i].Rot);
        if ( Fresh == None )
            Fresh = FindReplacement(Old, Loc);
    }
    if ( Fresh == None )
    {
        log(self$": couldn't fit"@NewClass@"within"@int(AmmoMaxRaise)@"units above"@Start$"; left"@Old);
        return;
    }

    if ( Old != None && !Old.bDeleteMe )
    {
        Old.MyMarker = None;
        Old.Destroy();
    }
    AmmoSpots[i].Item = Fresh;
    Fresh.Event = AmmoSpots[i].Event;
    Fresh.MyMarker = AmmoSpots[i].Marker;
    if ( AmmoSpots[i].Marker != None )
        AmmoSpots[i].Marker.markedItem = Fresh;
}

// another mutator's replacement for an ammo pickup just spawned at Loc: one
// right there that isn't the old one or already tracked
function Pickup FindReplacement(Pickup Old, vector Loc)
{
    local Pickup P;
    local int j;
    local bool bTracked;

    foreach RadiusActors(class'Pickup', P, 16, Loc)
    {
        if ( P == Old || P.bDeleteMe || P.bDropped || Ammo(P) == None )
            continue;
        bTracked = false;
        for ( j = 0; j < AmmoSpots.Length && !bTracked; j++ )
            bTracked = ( AmmoSpots[j].Item == P );
        if ( !bTracked )
            return P;
    }
    return None;
}

// The base's own pickup, or, if a mutator replaced it (ReplaceWith leaves the
// new one unlinked), the nearest pickup above it
function Pickup BasePickup(xWeaponBase B)
{
    local Pickup P, Best;
    local float Dist, BestDist;

    if ( B.myPickUp != None && !B.myPickUp.bDeleteMe )
        return B.myPickUp;

    foreach B.RadiusActors(class'Pickup', P, B.SpawnHeight + 64)
    {
        if ( P.bDropped || P.Location.Z < B.Location.Z )
            continue;
        Dist = VSize(P.Location - B.Location);
        if ( Best == None || Dist < BestDist )
        {
            Best = P;
            BestDist = Dist;
        }
    }
    return Best;
}

// Swaps the pickups at bases i and j, each keeping its own height above its
// base (replacement pickups can sit differently)
function bool Swap(int i, int j)
{
    local Pickup PI, PJ;
    local vector OffI, OffJ;
    local class<Weapon> W;
    local class<Pickup> PU;
    local int k;

    PI = Items[i];
    PJ = Items[j];
    if ( PI == None || PJ == None || PI.bDeleteMe || PJ.bDeleteMe )
        return false;
    OffI = PI.Location - Bases[i].Location;
    OffJ = PJ.Location - Bases[j].Location;
    if ( !PI.SetLocation(Bases[j].Location + OffI) )
        return false;
    if ( !PJ.SetLocation(Bases[i].Location + OffJ) )
    {
        PI.SetLocation(Bases[i].Location + OffI);
        return false;
    }

    Link(Bases[i], PJ);
    Link(Bases[j], PI);
    W = Bases[i].WeaponType;
    Bases[i].WeaponType = Bases[j].WeaponType;
    Bases[j].WeaponType = W;
    PU = Bases[i].PowerUp;
    Bases[i].PowerUp = Bases[j].PowerUp;
    Bases[j].PowerUp = PU;

    Items[i] = PJ;
    Items[j] = PI;
    k = From[i];
    From[i] = From[j];
    From[j] = k;
    return true;
}

// as xPickUpBase.SpawnPickup links a new pickup
function Link(xWeaponBase B, Pickup P)
{
    B.myPickUp = P;
    P.PickupBase = B;
    P.Event = B.Event;
    P.MyMarker = B.myMarker;
    if ( B.myMarker != None )
        B.myMarker.markedItem = P;
}

// Puts base Want[i]'s original pickup at each base i
function ApplyLayout(array<int> Want)
{
    local int i, j;

    for ( i = 0; i < Bases.Length; i++ )
    {
        if ( From[i] == Want[i] )
            continue;
        for ( j = i + 1; j < Bases.Length; j++ )
        {
            if ( From[j] == Want[i] )
            {
                Swap(i, j);
                break;
            }
        }
    }
}

// From the map's own layout, each base swaps with another at random,
// ShuffleChance percent of the time; returns how many bases changed
function int Shuffle()
{
    local int i, j, Moved;

    RestoreLayout();
    for ( i = 0; i < Bases.Length; i++ )
    {
        if ( FRand() * 100 >= ShuffleChance )
            continue;
        j = Rand(Bases.Length - 1);
        if ( j >= i )
            j++;
        Swap(i, j);
    }

    UpdateAmmo();

    for ( i = 0; i < Bases.Length; i++ )
        if ( From[i] != i )
            Moved++;
    log(self$": shuffled"@GetURLMap()$", "$Moved@"of"@Bases.Length@"weapon bases changed");
    return Moved;
}

// every base's original pickup back at it (ammo follows on UpdateAmmo)
function RestoreLayout()
{
    local array<int> Want;
    local int i;

    for ( i = 0; i < Bases.Length; i++ )
        Want[i] = i;
    ApplyLayout(Want);
}

// the map's own layout, ammo too
function Unshuffle()
{
    RestoreLayout();
    UpdateAmmo();
    log(self$": unshuffled"@GetURLMap());
}

function WeaponShuffleLayout GetLayout()
{
    if ( Layout == None )
        Layout = new(None, GetURLMap()) class'WeaponShuffleLayout';
    return Layout;
}

function int FindBase(string BaseName)
{
    local int i;

    for ( i = 0; i < Bases.Length; i++ )
        if ( string(Bases[i].Name) ~= BaseName )
            return i;
    return -1;
}

// The map's saved layout, if it has one and it still fits the map
function bool LoadLayout()
{
    local WeaponShuffleLayout L;
    local array<int> Want;
    local array<byte> Used;
    local int i, b, f;

    L = GetLayout();
    if ( L.bNoShuffle )
    {
        log(self$": "$GetURLMap()@"is saved as not shuffled");
        return true;
    }
    if ( L.Entries.Length == 0 )
        return false;

    for ( i = 0; i < Bases.Length; i++ )
        Want[i] = i;
    for ( i = 0; i < L.Entries.Length; i++ )
    {
        b = FindBase(L.Entries[i].Base);
        f = FindBase(L.Entries[i].From);
        if ( b >= 0 && f >= 0 )
            Want[b] = f;
    }
    // each base's weapon used once, or it doesn't fit (the map changed)
    Used.Length = Bases.Length;
    for ( i = 0; i < Bases.Length; i++ )
    {
        if ( Used[Want[i]] != 0 )
        {
            log(self$": the saved layout for"@GetURLMap()@"doesn't fit the map; shuffling instead");
            return false;
        }
        Used[Want[i]] = 1;
    }

    ApplyLayout(Want);
    UpdateAmmo();
    log(self$": using the saved layout for"@GetURLMap());
    return true;
}

function SaveLayout()
{
    local WeaponShuffleLayout L;
    local int i;

    L = GetLayout();
    L.bNoShuffle = false;
    L.Entries.Length = Bases.Length;
    for ( i = 0; i < Bases.Length; i++ )
    {
        L.Entries[i].Base = string(Bases[i].Name);
        L.Entries[i].From = string(Bases[From[i]].Name);
        L.Entries[i].Weapon = WeaponLabel(PickupWeapon(Items[i], Bases[i]));
    }
    L.SaveConfig();
}

// the weapon's display name ("Shock Rifle"), the same whichever mutator's
// version it is; its class if it has none
function string WeaponLabel(class<Weapon> W)
{
    if ( W == None )
        return "";
    if ( W.default.ItemName != "" )
        return W.default.ItemName;
    return string(W);
}

// no layout, just that the map's own is kept; put back now too
function SkipLayout()
{
    local WeaponShuffleLayout L;

    Unshuffle();
    L = GetLayout();
    L.bNoShuffle = true;
    L.Entries.Length = 0;
    L.SaveConfig();
}

function ClearLayout()
{
    local WeaponShuffleLayout L;

    L = GetLayout();
    L.bNoShuffle = false;
    L.Entries.Length = 0;
    L.ClearConfig();
}

function Mutate(string MutateString, PlayerController Sender)
{
    local string Cmd, Arg;

    if ( !Divide(MutateString, " ", Cmd, Arg) )
    {
        Cmd = MutateString;
        Arg = "";
    }

    if ( Cmd ~= "Shuffle" && CanCommand(Sender) )
    {
        if ( Bases.Length < 2 )
            Sender.ClientMessage(NoBasesText);
        else if ( Arg == "" )
            Sender.ClientMessage(Repl(Repl(ShuffledText, "%n", Shuffle()), "%t", Bases.Length));
        else if ( Arg ~= "save" )
        {
            SaveLayout();
            Sender.ClientMessage(Repl(SavedText, "%m", GetURLMap()));
        }
        else if ( Arg ~= "skip" )
        {
            SkipLayout();
            Sender.ClientMessage(Repl(SkipText, "%m", GetURLMap()));
        }
        else if ( Arg ~= "clear" )
        {
            ClearLayout();
            Sender.ClientMessage(Repl(ClearedText, "%m", GetURLMap()));
        }
        else
            Sender.ClientMessage(UsageText);
    }
    else if ( Cmd ~= "Unshuffle" && CanCommand(Sender) )
    {
        if ( Bases.Length < 2 )
            Sender.ClientMessage(NoBasesText);
        else
        {
            Unshuffle();
            Sender.ClientMessage(UnshuffledText);
        }
    }

    Super.Mutate(MutateString, Sender);
}

// offline, the listen server's host (who has a local viewport), or an admin
function bool CanCommand(PlayerController Sender)
{
    if ( Sender == None )
        return false;
    return ( Level.NetMode == NM_Standalone || Viewport(Sender.Player) != None
        || (Sender.PlayerReplicationInfo != None && Sender.PlayerReplicationInfo.bAdmin) );
}

static function FillPlayInfo(PlayInfo PlayInfo)
{
    Super.FillPlayInfo(PlayInfo);
    PlayInfo.AddSetting(default.RulesGroup, "ShuffleChance", default.ChanceDisplayText, 0, 1, "Text", "3;0:100");
    PlayInfo.AddSetting(default.RulesGroup, "bSkipTeamGames", default.SkipTeamGamesDisplayText, 0, 1, "Check");
    PlayInfo.AddSetting(default.RulesGroup, "AmmoMode", default.AmmoModeDisplayText, 0, 2, "Select", default.AmmoModeOptions);
    PlayInfo.AddSetting(default.RulesGroup, "AmmoRadius", default.AmmoRadiusDisplayText, 0, 3, "Text", "5;0:10000");
}

static event string GetDescriptionText(string PropName)
{
    if ( PropName == "ShuffleChance" )
        return default.ChanceDescText;
    if ( PropName == "bSkipTeamGames" )
        return default.SkipTeamGamesDescText;
    if ( PropName == "AmmoMode" )
        return default.AmmoModeDescText;
    if ( PropName == "AmmoRadius" )
        return default.AmmoRadiusDescText;
    return Super.GetDescriptionText(PropName);
}

defaultproperties
{
    ShuffleChance=80
    ChanceDisplayText="Shuffle Chance"
    ChanceDescText="Percent chance that each weapon base swaps its weapon with another base's. Maps with a saved layout (mutate shuffle save) use it instead."
    bSkipTeamGames=True
    SkipTeamGamesDisplayText="Skip Team Games"
    SkipTeamGamesDescText="Don't shuffle in team games other than Team Deathmatch, such as CTF, whose maps are balanced between the teams. Maps with a saved layout still use it."
    AmmoMode=1
    AmmoModeDisplayText="Ammo Follows Weapons"
    AmmoModeDescText="Each ammo pickup belongs to the nearest weapon base that started with its weapon, and becomes ammo for whatever weapon that base holds now. Near Bases: only ammo within Ammo Radius of that base. All: every ammo pickup, however far. Off: ammo stays as the map has it."
    AmmoModeOptions="0;Off;1;Near Bases;2;All"
    AmmoRadius=880.000000
    AmmoMaxRaise=64.000000
    AmmoRaiseStep=2.000000
    AmmoRadiusDisplayText="Ammo Radius"
    AmmoRadiusDescText="With Ammo Follows Weapons on Near Bases, how far from its weapon base (in Unreal units) ammo can be and still follow it. A player is about 50 units wide."
    ShuffledText="Weapons shuffled: %n of %t bases changed."
    UnshuffledText="Weapons back where the map has them."
    SavedText="Weapon layout saved for %m; it'll be used whenever the map loads."
    SkipText="%m won't be shuffled when it loads; weapons are back where the map has them."
    ClearedText="Saved weapon layout for %m deleted; it'll be shuffled whenever the map loads."
    NoBasesText="This map doesn't have enough weapon bases to shuffle."
    UsageText="Usage: mutate shuffle (reshuffle), mutate shuffle save, mutate shuffle skip, mutate shuffle clear, mutate unshuffle"
    GroupName="Arena"
    FriendlyName="Weapon Shuffle"
    Description="Moves the map's weapons between its weapon bases at the start of each match. Superweapons, lockers and wildcard bases stay put. Like a layout? 'mutate shuffle save' keeps it for that map. Details: https://github.com/chairmanbrando/UT2004/blob/main/WeaponShuffle/README.md"
}
