# Kill Distance

Adds how far away your victim/killer was to the messages on your HUD.

- You killed Gorge (37m)
- You were killed by Gorge! (37m)

A meter is set as 52.5 Unreal units based on some internet post. I don't know how accurate that is, but it feels good enough in game.

## Custom Message Support

Your edits to these messages in `XGame.int` will keep working given that the distance is simply tacked on at the end.

- Gorge is bad at video games. (37m)
- Gorge is a butthole! (37m)

That tacking-on may not look the best, but it's the simplest option that doesn't rely on specific integration with arbitrary settings.

~~~ini
[xKillerMessagePlus]
YouKilled=" "
YouKilledTrailer="is bad at video games."

[xVictimMessage]
YouWereKilledBy=" "
KilledByTrailer=" is a mean butthole!"
~~~
