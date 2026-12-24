# Map Fixer-Upper

Small fixes for things in maps that look wrong. Each one can be turned off in the mutator's settings.

## Settings

- **Weapon base textures:** Some maps got caught up in the UT2003-to-UT2004 transition and have a minor but still annoying bug: new weapon base models using the old weapon base's textures. This fixes that if it finds such a setup in the current map.
- **Calm water:** Water surfaces in a lot of maps "ripple" far too hard when shot or moved through, spiking the whole surface to the point it goes under the map. It's always looked stupid, but 22 years later it's just absurd. Thus, enabling this means these surfaces will no longer react to weapon fire or players moving through them. They will remain gently jiggling as though nothing happened.
- **Water splashes:** By default water surfaces only make splash effects when bullets from the Minigun or Assault Rifle hit them. More accurate splashing was relegated to water _volumes_ previously, and now both will do it. This setting makes all gunfire splash, including hitscan like Shock Rifle beams.
