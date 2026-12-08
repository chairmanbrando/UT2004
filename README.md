# UT2004 Back from the Dead

Imagine spending all your Claude Tokens on a game released 22 years ago! How dumb would that be?!

## It's Free Now?!

I was surprised to find that there had been some semi-recent news about this old-ass game made for us Gen-X and millennial gamers: Its engine and asset sources weren't released but they *were* [handed over from Epic to a fan group called OldUnreal](https://www.techspot.com/news/110501-fans-bringing-unreal-tournament-2004-back-life-epic.html) who then released some patches to shore up some of its old-game nonsense. Furthermore, they were given the green light to compile the game and offer it for free! You can either [download the full game](https://github.com/OldUnreal/FullGameInstallers/releases) or apply their patch over your current install -- including Steam installations.

## A Brief History

UT2004 and I have a storied history that I won't get into. It was my first foray into online gaming since I'd somehow managed not to get involved in the Quake or CS scenes from earlier years. I guess only having a family PC on a cramped and messy desk until you head off to college tends to keep one gaming on consoles, eh?

I haven't paid mind to this game since 2007 or thereabouts. [UT3](https://en.wikipedia.org/wiki/Unreal_Tournament_3) was on the horizon, and everyone was hopeful it was gonna fix all the problems UT2004 had and then some. It was unfortunately more of a flop than a success, and everyone went their separate ways. Even Epic gave up on the franchise once they copied PUBG and put a battle royale mode into their otherwise dead game called Fortnite and made a billion dollars from it.

2007 was about the time my favorite community server was shut down and its weekly events ended for good. Many years later, in the throes of [the stupid plague stuff going on](https://en.wikipedia.org/wiki/Timeline_of_the_COVID-19_pandemic_in_the_United_States_(2021)), I bought the game anew on Steam -- not to play it online but just to reminisce. It was that or try to find my old CDs; easier to just buy the damned game again.

Enter late 2026: I've been unemployed for a good while with no more contract work coming in either. AI had thoroughly screwed me out of my career, so what was I to do but buy in? Can't beat 'em, join 'em, right? How many times did I hear that as a child watching cartoons?

So, I bought into Claude and, having no fun ideas for web apps and such, set him loose on UT2004's [game code](https://en.wikipedia.org/wiki/Unreal_Engine#UnrealScript).

## Installing My Crap

Each package's folder holds a ready-to-use build, laid out the way UT2004's own folders are. A file in `Whatever/System/` goes in your UT2004 `System` folder, `Whatever/Textures/Graybox.utx` goes in `Textures`, and so on. You don't need anything else from a package's folder; `Classes` and the like are the source the build is made from.

| File Type | What It Is/Be | Goes In |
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

A `.u` always needs its `.ucl` beside it. Without it, the mutator or game type won't show up in the menus. Allegedly.

To run a mutator or gametype on a server, also add its package to `ServerPackages` under `[Engine.GameEngine]` in the server's `UT2004.ini`, so connecting players download it:

~~~ini
ServerPackages=MutatorName
ServerPackages=GametypeName
~~~
