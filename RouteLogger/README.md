# RouteLogger

If you're curious to know what it takes to entice bots to certain spots on your map, this little guy (or these little guys) can help. Instead of having to sit there and watch that area of the map to see if bots come by, use these named triggers and check your logs later.

Sprinkle them around strategically and name them accordingly. You can then spectate a bot match (i.e. put it on behind your other windows) and check the logs afterward. Now you'll know, e.g., if your new lift jump or health pack are being targeted by the bots. If you think they should be and they aren't, adjust something in the map and try again until they do. Or ignore it because you know better than some dumb bots. The point is that you've got some actual data to work with now.

## Usage

- Load the package in the Actor Browser.
- Alternatively, add RouteLogger as another line of `EditPackages` in `UT2004.ini`.
- Open up `Triggers > Trigger` in said Browser and select RouteLogger.
- Right-click your 3D viewport to "Add RouteLogger Here".
- Adjust its collision radius and height according to your needs. You can view it by right-clicking a viewport's menu bar and clicking `Actors > Radii View`.
- Optionally (and recommended if using more than one), give it a name under `Events > Tag`.

That's it; you don't even have to rebuild! Now every pawn (including players) walking into the collision area of one of these is logged to `UT2004.log` with the name/tag you've set. For bots the log also includes what they were heading for.

While you're in the settings, you'll also find a RouteLogger section. Herein are but two options:

- `bShowOnScreen` announces visits in the chat area too. Possibly useful if you're playing your map instead of spectating it.
- `RevisitTime` is a timeout for the same pawn hitting the trigger area again.

A player pawn will be logged like this:

    ScriptLog: RouteLogger NewLiftJump (RouteLogger1): Odnarb at 40.24

While a bot will also show its next target:

    ScriptLog: RouteLogger NewHealthPack (RouteLogger3): Greith (bot) heading for InventorySpot125 via HealthPackPlus4 at 216.10

These are examples for my own testing. It's not a big deal if the bots ignore the lift jump because I know it's mostly a way to juke or flank an opponent, something a bot's never gonna do. But it's more of a big deal if they never or very rarely go for the new health pack. It could signal that that part of the map isn't drawing the bots into it and it perhaps needs more _stuff_.

## Important Note!

A map saved with one of these triggers needs this package to load, so remove them before release! As a reminder, a chat message at match start says how many loggers the map's got. I was gonna do a warning in UnrealEd upon building the map's paths, but not only is that annoying but could be missed if you're done pathing as triggers don't require a rebuild to work.
