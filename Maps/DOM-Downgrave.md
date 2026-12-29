# CTF-ASYM-Downgrave

#### Original: DM-CBP1-Downgrave by Sidney "Clawfist" Rauchberger

Following the _rousing_ success of my asymmetric CTF version, I figured I'd give DOM a shot.

## Changes from CTF

The _stuff_ I did to the DM version to make it CTF all remain in place for the most part. The moved armor pickups, the door along the shortest route, moving weapons closer to the Red objective, more ammo pickups, and so on are all there.

- Each side's outermost two spawn points were moved away from the DOM point and into the central area: Blue's moved upstairs outside the Rocket Launcher room and Red's downstairs near the lifts. You're still never far from a point on spawn, of course.

- The UDamage was moved from up on the high ledge to a boulder at the far end of Red's base. No Translocators in DOM, so it's gotta be accessible. It's far enough out of the way that it's likely more dangerous to go for than its position in CTF.

- Removed the `AIScript`s and `SniperVolume` from the Red base. The former seemed to make the bots try to defend a point they hadn't even captured yet, and the latter stopping being relevant since the bots can't snipe from an upper ledge they can no longer reach.

## Known Issues

With stock behavior bots don't ever seem to go for the UDamage even though I pathed to it. The UDamage is ~2200 units away (as the crow flies) from the Red point, and this means its outside of their consideration if the point needs defending or retaking. And since that's more or less constant, they leave it alone.
