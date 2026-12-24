# Auto Demo

Records a demo of every match, Instant Action included, always under the same name. Each new match records over the last one, so the latest match (or the one you're in) is always in `Demos\Replay.demo`. It works like a replay buffer for when you see something weird or crazy and want to watch it again.

Demos can be viewed through the main menu under **Community → Demos**. It's a server-side demo, so you can follow any player or fly around freely.

## Good Things to Know

- **Offline matches don't record properly.** Instant Action's demos come out with no players, gunfire, or weapons. You'll find just a map with spawn effects and map pickups that disappear ghost-like. Host the match instead (Host Game, or `?Listen` on the command line) and you'll get a functional demo, even if you're playing with bots.
- The default settings record a demo with a frame rate of 90 and a very high byte-per-second limit, so they'll be a lot bigger than you encountered 20 years ago. I mean, probably; not like any of us can actually remember those Olden Days when we still had hope for a future.
- Copy or rename the demo before your next match starts if you want to keep it.
- The name is a setting: **Demo Name**, `Replay` by default.
- If the match was started with the game's own `?DemoRec=` option, that recording wins and this one stays out of the way.
