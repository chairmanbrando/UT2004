# UT2004 but More

Imagine spending all your Claude Tokens on a game released 22 years ago! How dumb would that be?!

## Installation

Each package's folder holds a ready-to-use build, laid out the way UT2004's own folders are. A file in `GunGame/System/` goes in your UT2004 `System` folder, `Graybox/Textures/Graybox.utx` goes in `Textures`, and so on. You don't need anything else from a package's folder: `Classes` and the like are the source the build is made from.

| File type | What it is | Goes in |
| --- | --- | --- |
| `.u` | Code package (mutators, game types) | `System` |
| `.ucl` | Tells the game's menus what a `.u` holds | `System` |
| `.int` | English text for a package | `System` |
| `.utx` | Textures | `Textures` |
| `.usx` | Static meshes | `StaticMeshes` |
| `.uax` | Sounds | `Sounds` |
| `.ukx` | Animations | `Animations` |
| `.umx` | Music | `Music` |
| `.ut2` | Map | `Maps` |

A `.u` always needs its `.ucl` beside it. Without it, the mutator or game type won't show up in the menus.

Once they're in, mutators show up in the Mutators list under Instant Action or Host Game, and Gun Game shows up in the list of game types. To run a mutator or gametype on a server, also add its package to `ServerPackages` under `[Engine.GameEngine]` in the server's `UT2004.ini`, so connecting players download it:

~~~ini
ServerPackages=AdrenalineReward
ServerPackages=GunGame
~~~

