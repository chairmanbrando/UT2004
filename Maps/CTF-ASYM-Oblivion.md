# CTF-ASYM-Oblivion

#### Original: DM-1on1-Oblivion2k4.ut2 by MsM

The _original_ original was the first map in the UT single-player campaign, DM-Oblivion, by Pancho 'XceptOne' Eekels. [MsM](https://unrealarchive.org/authors/msm/index.html) is/was a fan of that game and ported over a bunch of its maps.

Given my experiments with [asymmetrical CTF](./CTF-ASYM-Downgrave.md), I thought this might be another interesting one to convert for funsies. Does it work? Kinda, but even 2v2 can feel cramped.

## Halftime Required!

It's _extremely_ recommended that you use my [CTF Halftime](../CTFHalftime/) mutator for this map. It's purposefully asymmetrical, each side having its own pros and cons, so switching sides halfway through is a must for a fair match! Think of it like a T-sided CS map: one side may have its work cut out for them, but both teams get a shot at it, so the better team still comes out on top.

## Asymmetry Abounds

Each team's base is wildly different as per the original layout. The basics are the same, however: three ways in and out, four spawn points, one weapon, two health packs, and three adrenaline pills.

**Blue Base**:

- Big, wide, and protected
- Easy to retreat into
- Offers some Z-axis combat
- Contains the Flak Cannon

**Red Base**:

- Small and tight but open
- Dangerous to retreat into
- No Z-axis or protection
- Contains the Rocket Launcher

The middle section is where you'll find tha 50A, Shock Rifle, its ammo, and a couple more health packs. There's also a column mercifully breaking up much of the view into the Red base down the central hallway. I don't think the map would be viable, as CTF or even DM, without it. That XceptOne guy is pretty good, it seems.

## Changes

Aside from the laborious effort of converting the DM map to CTF, the following changes were made to ensure it fit the asymmetrical CTF bill.

- Translocators are disabled. I'll test it otherwise, but my hunch is that the map's too small for it and would be (even) worse with it in there.

- Blocking volumes over floor grates were made to stop projectiles like rockets where they'd previously go through and explode somewhere in the inaccessible void below. I don't know if this was an oversight or matched the original map, but it's extremely annoying having what you think is a good rocket/shell "miss" the floor and deal less damage than you expect because it explodes further away from your target.

- Similarly, blocking volumes were added to the windows so that projectiles explode at the face of the hardware covering them rather than going through and exploding on the glass. This mostly only matters in the Red base where fights frequently happen right next to those windows, but all six windows got the treatment nonetheless. Relatedly, hanging chains in the side alcoves were set not to collide with stuff.

- One of the crates in the Blue base was smallerized to make it, and therefore the other two, jumpable. (The big ones can be directly jumped onto with a boost-dodge, but those aren't canon in UT2004.) One of Blue's health packs is on top of this new small one. The other was moved to a wall near the flag. The room's ammo was moved to where the health packs were near the middle hallway entrance.

- Swapped the Shock Rifle and Rocket Launcher and their ammo pickups -- with adjustments where needed to fit in the Red flag. It's Flak Cannon vs. Rocket Launcher as each base's defensive weapon with the Shock Rifle considered a desirable central weapon. The original considered it to be the best weapon in the map given its dangerous positioning in a "long" dead-end hallway -- now known as Red Base.

- Player spawns are more base-centric with four in each. One pair faces outward into the map while the other points inward toward the flag.

- Removed glass panes from upper middle route to allow for switching paths from center to either side. Part of being a good flag runner is being tricksy, and three static lanes doesn't allow for much tricksiness.

- Added a jump pad from one lower path up to the center area. The other side (with the Shock Rifle) got three health vials instead. This does put more health slightly on Blue's side, but... asymmetry and whatnot. The Shock Rifle ammo is slightly closer to Red as compensation. 🤷‍♀️

- Moved one of the central hallway's health packs over to the otherwise empty (aside from ammo) alcove opposite the Shock Rifle. Added four health vials around the remaining singular health pack still in the central hallway.

- Made a few of the overhead lights in Blue base ~4% brighter. Added a lantern/flashlight to the Flak Cannon box because I was tired of it being so damned dark.

- Added static meshes near the Red base's windows to "fix" a rendering problem. See [Known Issues](#known-issues) below.

## In the Wind

I might swap the base weapons. I'm not sure yet which feels best. Hell, I'm not even sure yet if I'm overvaluing the Shock in a map with halls this narrow. Maybe the DM map's weapon layout, with Red starting with the Shock Rifle and the Rocket Launcher being in the middle, would be better to really hammer home the asymmetry.

Would the map feel better or worse with "super" pickups in the center? What if the 100A was low and the Big Keg high? Is the map better or worse when attackers (and defenders who venture out and back to their base) are tankier? Would the 100A and UDamage complement each other and make the map that much more dynamic? I'll need to test it all.

## Known Issues

#### Dumb Skybox Voids

Near the Red flag you can get close to and peer out of the windows and see into the corners of the nearby hallways through the void. It's not much of a tactical advantage since you can only see a bit, but it's not nothing. And it looks bad. I tried various approaches to fixing this:

- Antiportal actors between the skybox brushes and the hallways.
- Empty and unlit (as in pure black) brushes in their place instead.
- Antiportal actors inside the skyboxes. I was thinking maybe they didn't work when placed in the void.
- Antiportal brushes between they skyboxes and the hallways.
- Connecting the skyboxes directly to the window brushes.

None worked. The "fake backdrop" technology in this old game renders the sky as though at an infinite distance, so it's always "behind" the corners of the hallways you can see.

I "solved" the problem by putting a couple decorations on the "outside" of the "ship" that this level represents. These block most of your vision back toward the hallway corners. The corners are still visible if you actually look, but at a glance you won't notice this nonsense.

#### Bots can stalemate?

Not sure I've seent this in all my years of playing this game. Granted, it's not like I ever spent much time watching bots play themselves. Still, in watching a 2v2 bot match here I saw them fall into a stalemate for a bit where no action took place over a couple minutes or so.

The attackers each had the other team's flag and were camping their respective base, waiting for the return of their own flag. Rather than go try to get their flag back, however, both defenders chose to guard their nearby flag runner. I looped back and forth across the map as a spectator and saw Blue defending Blue and Red defending Red with not much else actually happening.

They would occasionally spot one another down the central hallway, albeit it briefly given the aforementioned central column, and in this brief window they'd fire off a base-to-base shot or two. It was only by chance that a rocket launched by Red from flag pedestal to flag pedestal got things moving again: that long-range rocket killed the Blue guy with his flag. That got the bots to snap out of their stalemate and start being useful again. The Blue defender finally wandered over and won the ensuing flag fight, giving Blue another point.

I don't know if this can happen with a person involved in the match, and I suspect it wouldn't happen in a match with six or more bots. But given the tiny size of the map I'm not sure even 3v3 is a smart way to play this.

