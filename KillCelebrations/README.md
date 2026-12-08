# Kill Celebrations

Extra messages that celebrate kills, each switchable in the mutator's settings. How and what do we celebrate? Well, it's like such as:

## Kill Distance

Adds how far away your victim/killer was to the messages on your HUD.

- You killed Gorge (37m)
- You were killed by Gorge! (37m)

A meter is set as 52.5 Unreal units based on some internet post. I don't know how accurate that is, but it feels good enough in game.

## Rocketman!

Kill an enemy with a rocket while they're in the air and you get a **Rocketman!** message, shown like the sniper's "Head Shot!!".

Your victim must be high enough that a rocket hitting the floor below them couldn't have reached them: their feet about 3.4m (176 units) up, for a rocket's 220-unit blast. Thus, it takes a direct hit or one on a wall beside them.

## Nice combo!

Kill an enemy with a shock combo while you're in the air and moving at 790 units per second or more in any direction, and you get a purple **Nice combo!** message.

Bonus: If your combo kills you too, you get **Worth it!** instead.

## Smooch!

Kill an enemy from 1m or closer and you both get a blue **Smooch!** message.

## Overkill! and Giblets!

Kill an enemy with a hit that does way more damage than it needed to dispatch that enemy and you get **Overkill!** If a hit blows them to bits, you get **Giblets!**

These are separate despite feeling similar in nature because it turns out gibbing mostly doesn't care about overkill damage. Who knew, right? Whether a kill gibs comes down to a couple of dice rolls:

- The main roll is all about how big the killing hit was. Small hits rarely gib, hits around 100 damage gib about half the time, and 170+ always does.
- Hits to the body (not the arms, legs, or head) get a second, smaller roll if the first one fails. This one favors weakened enemies, so even a weak hit can sometimes finish off a nearly dead enemy in a shower of giblets.

Shock combos and some other things always gib.

## Headshot Count

Your headshot kills for the match get counted on the usual "Head Shot!!" message from the second one on: "Head Shot!! (2)", "Head Shot!! (3)", and so on.

## Awards

The game's kill-count awards are normally only spoken by the announcer. These now also show up on screen where the killing spree messages go, when you earn them:

- **Flak Monkey!** for 15 flak kills
- **Combo Whore!** for 15 shock combo kills
- **Head Hunter!** for 15 headshot kills
- **Road Rampage!** for running over 10 people

And some new ones sans any announcer support, each for 15 kills:

- **Goober!** with the Bio Rifle
- **Hitscammer!** with the Shock Rifle's beam
- **Vietnam!** with the Minigun
- **Elton John!** with rockets
- **This ain't Quake 3!** with the Link Gun's beam

## Custom Message Support

Your edits to your death messages in `XGame.int` will keep working given that the distance is simply tacked on at the end.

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

#### Changing the new messages

Every message this mutator adds can be reworded too. Make a `KillCelebrations.int` file next to your `XGame.int` (in `System` on a stock install) and add only the lines you want to change. Anything you leave out keeps its usual text. Below, only "Rocketman!" is changed.

~~~ini
[RocketmanMessage]
RocketmanString="Fly, you fool!"

[NiceComboMessage]
NiceComboString="Nice combo!"
WorthItString="Worth it!"

[SmoochMessage]
SmoochString="Smooch!"

[OverkillMessage]
OverkillString="Overkill!"

[GibbedMessage]
GibbedString="Giblets!"

[AwardMessage]
AwardStrings[0]="Goober!"
AwardStrings[1]="Hitscammer!"
AwardStrings[2]="Vietnam!"
AwardStrings[3]="Elton John!"
AwardStrings[4]="This ain't Quake 3!"
~~~

A few come from the game's own files instead, so you change them there:

- The "Head Shot!!" part of the headshot count is `DecapitationString` under `[SpecialKillMessage]` in `XGame.int`. Like with the kill distance, the count is added after it.
- "Flak Monkey!" and related are under `[DMStatsScreen]` in `UnrealGame.int`. Changing them there changes the end-of-match stats screen too.
