# Gun Game

So many other games have it, so why not UT2004? Yes, I'm sure this gametype has existed at some point in the game's life already. It's not exactly the most creative of ideas. But I wanted to make new stuff rather than find and use old stuff. 🤷‍♀️

If you're not familiar with what *Gun Game* is from prior encounters, it's simple: There's a ladder of weapons and everyone starts at the bottom. Getting a kill with your current weapon moves you up one rung/tier; each death (including suicides) brings you down one. Rather than end on a certain frag count, the round ends when someone gets a kill with the ladder's final, topmost weapon -- or if time runs out before that happens, of course.

## How Goes It?

Since UT2004 is a little more involved than your standard two-gun military shooter, there are some key differences to keep in mind compared to versions you've likely played before.

- You get a Shield Gun alongside each tier's weapon. If you need to "tactically retreat" (i.e. run away!) from a fight with your shield up, you still can.

- All Shield Gun kills refill your ammo for that tier's weapon. If you run out of ammo for your main weapon, you'll switch to your Shield Gun automatically. Go hunting with it or grab some ammo from the map if that's easier.

- Because, yes, there are still pickups and powerups. That's a core component of arena shooters! Grab armor before going after someone blasting a scary weapon. Go double-damage to make it easier to blast up the tiers. Fall back to some health packs to heal. The gameplay of UT2004 is still there! Weapon pickups in the map are removed and never drop for obvious reasons.

- Adrenaline is off by default. Struggling players, those dying repeatedly on the ladder's lowest tier, are given a booster effect (slow health generation) that lasts until they've moved up a tier.

- Bots have been reprogrammed. By default they would constantly retreat from better-armed enemies and/or hunt for better weapons instead of fighting. With some tuning they now stand their ground and actively try to kill stuff. If they run out of ammo, they'll charge with a Shield Gun to get more. They will break off a fight for a nearby power-up (UDamage, the big shield, keg o' health), though, and when their enemy is too far away for their weapon to do much (flak across the map), they'll grab whatever pickups are close by instead of plinking away. With nothing to grab, they hold their fire and close in, switching to anyone better placed who shows up on the way. They've even learned how to telefrag, though they're not great at it, since they'd get stuck forever when the Translocator is chosen as a tier's weapon.

- The Redeemer gets a pass because it's absurd. Dying to it doesn't punish you and drop you down a tier -- whether it's your own or an enemy's. It'd be too frustrating otherwise. As it stands you can include it for funsies without pissing everyone off. Even bots know they can kill themselves with it, and they will do so if no other option becomes clear in a few seconds!

## The Weapon Ladder

This is the game's tier list by default, but know that this is almost completely up to you.

  1. Dual Assault Rifles
  2. Minigun
  3. Link Gun
  4. Mine Layer
  5. Grenade Launcher
  6. Redeemer
  7. Flak Cannon
  8. Rocket Launcher
  9. Shock Rifle
  10. Sniper Rifle (classic)
  11. Lightning Gun
  12. Instagib Shock Rifle
  13. Bio Rifle
  14. Translocator (telefrag to win!)

You can edit the list on the Game Rules screen, ballooning it up to 32 tiers if you so choose.

Move weapons up and down the list until they feel "right" for your current mood. Add the same weapon six times, fill the place up with Redeemers, annoy everyone by requiring a Shield Gun kill to proceed to the penultimate round, and so on. Don't want to see or hear a Minigun ever again? Remove it from the list and never put it back.

There are but two weapon restrictions: No AVRiL and No Painters. They either don't work well enough or aren't fun to use in a deathmatch context.

## Other Settings

**Deaths Demote**: On by default. If turned off only suicides drop you a weapon tier.

**Ammo Pickups**: Three options cover what to do about ammo pickups inside the map.

  - **None:** No pickups exist and weapons start with double ammo.
  - **Default:** The map's ammo pickups work as normal. If you need ammo for a specific weapon, either get a Shield Gun kill or meander your way to the correct pickups.
  - **Any Weapon:** Every ammo pickup gives ammo for your current weapon (minus a few exceptions like the Redeemer) regardless of its type.

**Boost After Deaths**: If Adrenaline is disabled (as it is by default), getting killed this many times in a row on the lowest weapon tier will grant you health generation. The default death count is 3; set it to 0 to disable it.

**Enable Adrenaline**: You can enable adrenaline if you so desire. I advise against this as the combos upset game balance and reward better players more than they assist lesser ones. UT2004 as a whole is better without adrenaline, IMO, let alone this gametype.

## Advanced Settings

**Ammo Amount Overrides**: This can only be changed in `UT2004.ini` which is where the game saves game settings. Under `[GunGame.GunGame]` you'll find each weapon tier line looks like this:

~~~ini
Tiers=(WeaponClassName="XWeapons.FlakCannon",Ammo=0,AltAmmo=0)
~~~

With 0 meaning "grant the usual amount", `Ammo` is the starting amount for that weapon. If that weapon is also the Assault Rifle, `AltAmmo` is the number of starting grenades. Relatedly, dual Assault Rifles is its own class name:

~~~ini
Tiers=(WeaponClassName="GunGame.DualAssaultRifle",Ammo=0,AltAmmo=0)
~~~

This was done to simplify the tier-editing UI a bit.
