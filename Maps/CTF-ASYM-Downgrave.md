# CTF-ASYM-Downgrave

#### Original: DM-CBP1-Downgrave by Sidney "Clawfist" Rauchberger

I've always enjoyed the atmosphere of this map, but for deathmatch I found it a bit underwhelming. The juxtapositional placements of the two armors got me thinking: What if this were a small and fast asymmetrical CTF map instead?

How small? Well, there's only four spawn points on each side, so keep the player counts low. More importantly, the flags are less than 4000 units apart according to a crow that took the measurement. Is this too tight or is it enjoyable chaos? We'll see!

Maybe it should've been a DOM map instead... 🤔

## Halftime Required!

It's _extremely_ recommended that you use my [CTF Halftime](../CTFHalftime/) mutator for this map. It's purposefully asymmetrical, each side having its own pros and cons, so switching sides halfway through is a must for a fair match! Think of it like a T-sided CS map: one side may have its work cut out for them, but both teams get a shot at it, so the better team still comes out on top.

## Asymmetry Abounds

Both sides have access to a couple weapons by their flag, two health packs, six health vials, four adrenaline pills, and an armor. Differences take over from there.

**Blue Base**:

- Small and more confined, weaker against projectiles
- Access to 100A
- An additional health pack
- Weapons: Shock Rifle, Link Gun

**Red Base**:

- Large and more open, weaker against hitscan
- Access to 50A
- Access to UDamage
- Weapons: Lightning Gun, Flak Cannon

The Rocket Launcher, Minigun, and Bio-Rifle are all more centrally located than not -- the first centered in the upper area (closer to Blue) and the other two low and to the sides (closer to Red).

You'll likely find that Blue has an easier time capturing because their base is more easily defensible -- both physically and because they have the better armor and an extra health pack. Hence the UDamage on the Red side: it gives them a chance to blast their way in and force a capture.

## Changes

Aside from making it CTF, I shuffled things around a decent bit.

- Flags have taken over the spots once held by armor pickups.

- The 100A is now on a ledge just above the Blue Flag. This forced the health vials that were on that ledge to be placed along the back wall instead.

- The 50A is now behind the Red Flag.

- Moved the Lightning Gun from behind the Red Flag to its side. Added the Flak Cannon to the other side. Since this would've left one of the lower paths without a weapon, I added the only one not yet in the map: the accursed Bio-Rifle.

- A UDamage was added on the ledge high above Red Base. This wasn't accessible in deathmatch since getting up there requires a Translocator. (Yes, bots know how to grab it.) It's a pretty good defensive spot for someone with a hitscan weapon. (Yes, bots know they can snipe from up here, but there's so much action they mostly don't bother.)

- Removed four player starts down in the lower area where the lifts are. These made sense in deathmatch but not here. A health pack was added in place of one of the spawn points in the lower center area.

- Because the central path was too short and easy, I've added a slow-moving door to block the way. Touch it and it waits one second before raising up over three seconds. You can crouch under a little earlier if needed. If you can defend against the onslaught while waiting, or use teamwork to have it ready for you, it's still the shortest route. Also, because of the static mesh I used, you can shoot and translocate through even when it's closed. Kinda cool, IMO.

- Added ammo to the upper-route rooms. There was previously just one ammo pickup per weapon spread around the map. Now there's two for each.

- Bot pathing was adjusted to allow for cleaner movement around the area as well as try to get them to take varied routes. They're more apt to do so with [UT2026 Bots](../UT2026Bots/), however, because that makes them take into account enemies seen and heard along each path. If you're now thinking, "Wait, they didn't do this before?!" you've just said the same thing I did when I set Claude on an adventure learning bot behaviors.

## Alternate UDamage Spots

Other placement options for the UDamage include:

- On top of the big gray boulder at the back of Red Base. It's decently out of the way, making the grabber vulnerable when going to fetch it.
- Above the Rocket Launcher: hide the base's model and make the pickup spawn amongst the rafters. Bots don't know how to grab such pickups by default, but Claude found a way to make it happen in a test map. If I decide to do this, they'll know how to use the Translocator to nab midair pickups.
- Cut into the low wall between the two lower-route health packs. Having to walk into a one-way tunnel, even if it's short, is dangerous.

Or I could just get rid of the damned thing. I don't think I will, though; it's my favorite pickup in the game, especially with my fixed and more-fun version of the [UDamage Reward](../UDamageRewardV2/) mutator. It adds to the dynamics of the gameplay: a direct counter to armor and a(nother) reason to get aggressive.

## Known Issues

In the Red base bots can get stuck on ledges that they think should be walkable when they aren't. Shooting them, even if they're on your team, will snap them out of it. They may also get stuck around the tree near the Lightning Gun.

I haven't moved downward the blocking volume keeping people inside the map on Red's side, so the top of the tower over their flag is still accessible via Translocator. Its less useful in terms of lines of sight than the UDamage ledge, but maybe it could be abused or at least annoying if people camp it. At least I didn't put a Redeemer up there.

Without my bot mutator mentioned above, the bots aren't super likely to use the upper routes. I've tried giving extra pathing cost to the lower ones to make them less desirable, but it's hard to make them listen to reason when route shortness is their main priority. The map probably needs whatever Assault-based scripts can make a flag carrier equally likely to take each available path.
