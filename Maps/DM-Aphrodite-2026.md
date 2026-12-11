# DM-Aphrodite-2026

#### Original: DOM-CBP1-Aphrodite / DM-Aphroditex by Tynan Sylvester

I must confess that I'm unsure of the history of this map and if the DM version was an official release by the author. Adding an "X" to its name feels mighty familiar to my own edits of maps way back when, so there's a nonzero chance this DOM-to-DM conversion was done myself 20 years ago.

In any case, I always loved the look and feel of this map. It's very unique amongst the spat of industrials and whatnot, though at the cost of some ability to pick out targets from afar. But it was always fine to me given the perilous catwalks and fast combat. To better succeed as a deathmatch map, however, the empty areas needed things. So, I added those things and then some...

## List of Changes

This should be the complete list, but there's a chance I've forgotten something(s). Also, if you've got feedback, let it be known!

#### Added the UDamage at one end of the map and the 100A at the other.

One side of the map, where DOM point B was, has but one way back to the main combat area, so that's where I put the UDamage. The A side has three paths back and felt more suitable for the 100A.

I considered adding an additional passage or two back from the B side, even built and tested them, but I ultimately decided risking the biscuit for the UDamage was worth the restricted movement and removed them.

- The first attempt was a thin walkway around the right of the wall. The idea was that it'd give you a second option to get back to the nearby area while being slow and dangerous.
- The second attempt had me cut a passage through the wall up by the four health vials. I initially thought lines of sight to that passage would make it sufficiently dangerous, but the more I thought about it the more I figured it was too quick an egress and too safe -- in part because of its proximity to health pickups.

#### Chopped one of the columns near the UDamage.

Part of the second connectivity attempt above was removing the lower ~25% of the center column to increase lines of sight. Despite removing the passage that prompted it, I've kept the chopped column in place so that the little platform there is more able to be fought on.

#### Added four more health chargers.

The DOM map only had one by the B point, probably because the Big Keg is on the map. Still, I've always felt health packs were underpowered in UT2004: 30 seconds to respawn and only 25 health returned as a reward? Kinda lame.

There's five health chargers on the map now, an increase of 400%! This may be too many, but I also don't care that much. It's so easy to knock 25 health off a target, and this map's prone to having people blast you off stable ground to your doom anyway.

I also added two health vials under a staircase. Game-breaking stuff, I know.

#### Shuffled most weapon spawn locations.

Only the Bio Rifle weapon based got physically moved, from a lower platform up to a catwalk. The others were done by switching the spawned weapon in the bases' properties.

The goal was to make hitscan weapons riskier to nab and push some of the action over to the UDamage side. Without moving weapons around, all that side had was the 50A and the Minigun, so more was needed to entice the bots to visit. Bots obviously aren't an accurate predictor of how matches against humans would go, but they're an indicator of potential problems.

Similarly, various ammo positions and amounts were adjusted. Each weapon on the map now has two ammo pickups whereas it varied between 0-2 before.

#### Adjusted bot pathing.

Extraneous path nodes were moved or removed, a handful of new ones were added to ensure better coverage of the whole map, and, perhaps most importantly, I made sure there were more connections for them to jump between ledges and catwalks. They should be less stupid now and more willing to hop from an upper area to a lower one.

#### Added more spawn points.

In the DOM version the spawn points were all mostly clustered on the A half of the map. I spread some of the existing ones out and added a few more here and there until it felt more balanced. Like the DOM version, though, I kept spawn points out of the UDamage and 100A "rooms" entirely.

#### Fixed an issue with the Link Gun's base not showing for some reason.

Dunno why it wasn't showing up, but copy-pasting and deleting the original fixed it. 🤷‍♀️

#### Added a hidden Redeemer.

Yes, super weapons are dumb, but some of the fun in maps made with additive geometry is finding and "exploiting" unintentionally accessible spots if there's a possible reward involved.

Here, reaching this dumb weapon requires some acrobatics (which bots can't/won't do) and at least one shield jump, during which you're likely to be killed, so I don't reckon folks would actually go for it or that it would take away from the match too much if they did. If it's a bother you can always run the "No Super Weapons" mutator.
