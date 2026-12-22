# Armor Reward

Armor remaining on your pathetic corpse is thrown from your body like Sonic the Hedgehog rings. These new baby shield pickups hang around for a bit and then disappear similar to a dropped weapon.

Unlike [Adrenaline Reward](../AdrenalineReward/), most kills will not drop stuff, so it's comparatively far less of a Sonic situation. The biggest factor is simply that most opponents won't be armored; adrenaline is much easier to come by than armor. But for those whomst are armored, how healthy they are overall affects the likelihood that armor ends up dropping from them.

- Kills of armored healthy players will probably have that armor fully drain before they die, dropping no armor shards.
- Kills on players on low health, however, have a chance to reach zero health with some armor left. The bigger the disparity between health and armor, the fewer hits they can survive. Fewer hits taken means less damage to armor and a better chance of still having some on death.

For example, imagine someone with 10 health snatching the 100A right in front of someone. He immediately takes 50 rocket damage and dies in one hit with about 60 armor remaining. Instead of it all being lost to the ether, the leftovers are divided into 12 5-armor chunks and thrown out. The armor he nabbed is no longer entirely wasted.

Note that in team games armor pickups are only grabble if you actually need that armor. The same applies to these tossed baby shields.

## Settings

- **Armor per shard:** 1-25. Default is 5, so a body with 50 armor left throws 10 shards.
- **Percent thrown:** How much of a fragged player's unused armor is thrown, 10-100%. Default is 100. The rest is lost.
- **Lifespan:** Seconds shards stay after landing before fading out. Default is 8, matching dropped weapons.
- **Quake 3 armor colors:** Makes the 100A red, the 50A yellow, and armor shards green. Off by default. (Since it's currently done by tinting rather than wholesale texture replacement, the 50A color doesn't really come through given its usual bright gold. Oh well!)
