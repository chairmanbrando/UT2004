# Weapon Shuffle

Disappointed in how a map has its weapons laid out? Want some variety after 22 years? Try this! It randomly moves the map's weapons between its weapon bases at the start of each match so you don't have to edit the map to try a different setup.

## How Goes It?

Each weapon base, with a chance you set (80% by default), swaps its weapon with another base picked at random. Swapping keeps the map's set of weapons intact: a map with two Flak Cannons still has two, just possibly somewhere else. Dumb weapons (Redeemer, Ion Painter) stay put since they're usually somewhere hard to reach on purpose. Weapon lockers are left alone too.

This mutator runs after every other has made its changes, so weapons swapped in by other mutators get shuffled as well.

Ammo can follow the weapons too. Each ammo pickup belongs to the nearest weapon base that started with its weapon, and it becomes ammo for whatever that base holds now. If the Shock Rifle and Flak Cannon swap places, the shock cores around the Shock Rifle's old spot turn into flak shells, and vice versa.

## Console Commands

Offline, as a listen server's host, or as an admin:

- `mutate shuffle` reshuffles mid-match, starting from the map's own layout each time.
- `mutate shuffle save` saves the current layout for this map. Whenever the map next loads with this mutator, it uses that layout instead of shuffling.
- `mutate shuffle skip` marks this map as never shuffled, for maps whose own layout is fine.
- `mutate shuffle clear` deletes this map's saved layout (or skip flag) so it gets shuffled again next load.
- `mutate unshuffle` puts every weapon (and its ammo) back where the map has it, for the rest of the match or until you shuffle again.

Saved layouts are stored in `System/WeaponShuffle.ini`. They record which base's original weapon each base holds rather than weapon names, so a saved layout still works if you change your weapon mutators.

The idea, if you're not just looking for variety, is to find a "better" setup for the map and save it for future matches. Being able to shuffle mid-match means you can do it before the countdown starts as you're flying around.

## Mutator Settings

**Shuffle Chance**\
80 by default. The percent chance that each weapon base swaps its weapon with another's. Maps with a saved layout ignore it.

**Skip Team Games**\
On by default. Team games other than Team Deathmatch aren't shuffled since their maps are balanced between the two teams and a shuffle can easily hand one side the better weapons. CTF _can_ be made workable with shuffles by way of my [CTF Halftime](../CTFHalftime/) mutator, however.

**Ammo Follows Weapons**\
"Near Bases" by default. This option converts only ammo within Ammo Radius of its base. "All" converts every ammo pickup on the map, however far. "Off" leaves the ammo as the map has it.

**Ammo Radius**\
880 by default. How far from its base, in Unreal units, ammo can be and still follow it on "Near Bases" mode. For scale, at normal running speed you cover 440 units per second, so ammo within two seconds of its base is affected.
