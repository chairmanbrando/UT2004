//==============================================================================
//  A map's saved weapon layout, in WeaponShuffle.ini under the map's name:
//  for each weapon base (by actor name), the base whose original weapon it
//  holds. Weapon is the name of the weapon it had when saved, only for
//  reading: loading goes by Base and From alone. bNoShuffle (mutate shuffle
//  skip) saves no layout, just that the map keeps its own.
//==============================================================================

class WeaponShuffleLayout extends Object
    config(WeaponShuffle)
    perobjectconfig;

struct LayoutEntry
{
    var string Base, From, Weapon;
};

var config bool bNoShuffle;
var config array<LayoutEntry> Entries;
