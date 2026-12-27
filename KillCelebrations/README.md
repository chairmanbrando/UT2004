# Kill Celebrations

Extra messages that celebrate kills, each switchable in the mutator's settings. How and what do we celebrate? Well, it's like such as:

## Celebrations

#### Rocketman!

Kill an enemy with a rocket while they're in the air and you get a red **Rocketman!** message, shown like the sniper's "Head Shot!!".

Your victim must be high enough that a rocket hitting the floor below them couldn't have reached them: their feet about 3.4m (176 units) up, for a rocket's 220-unit blast. Thus, it takes a direct hit or one on a wall beside them.

#### Rocketboy!

Kill an enemy with a rocket from 50m or farther away and you get a red **Rocketboy!** message. Long-range rockets are funny but not as cool as midair blasts.

#### Air Bud!

The same, but with a flak shell: kill an airborne enemy with one and you get a green **Air Bud!** The shell's blast is also 220 units, so the same height rule applies.

#### Nice combo!

Kill an enemy with a shock combo while you're in the air and moving at 790 units per second or more in any direction, and you get a purple **Nice combo!** message.

Bonus: If your nice combo kills you too, you get **Worth it!** instead.

Why 790? Because 793 is the speed of a perfectly timed diagonal dodge-jump (assuming no modifications to your default 440 running speed), so you'll need to have done that or have launched yourself even faster somehow.

#### Thanks I Could Help, Bro!

Kill two or more enemies with one Lightning Gun shot and you get a light blue **Thanks I Could Help, Bro!** message.

"What the fuck does that mean?" you ask? It's a quote from one of my favorite videos from back when the internet was good: [Half-Life: Full Life Consequences](https://www.youtube.com/watch?v=OHxyZaZlaOs).

#### Oops...

Kill an enemy with an explosion that also kills you and you get a grey **Oops...** message.

#### Humiliation!

Kill an enemy with the Shield Gun and you get a gold **Humiliation!** message.

#### Smooch!

Kill an enemy from 1m or closer and you both get a blue **Smooch!** message.

#### Overkill! and Giblets!

Kill an enemy with a hit that does way more damage than it needed to dispatch that enemy and you get **Overkill!** with a readout of your overkill damage. If a hit blows them to bits, you get **Giblets!**

These are separate despite feeling similar in nature because it turns out gibbing mostly doesn't care about overkill damage. Mostly. Who knew, right? Whether a kill gibs comes down to a couple of dice rolls:

- The main roll is all about how big the killing hit was. Small hits rarely gib, hits around 100 damage gib about half the time, and 170+ always does.
- Hits to the body (not the arms, legs, or head) get a second, smaller roll if the first one fails. This one favors weakened enemies, so even a weak hit can sometimes finish off a nearly dead enemy in a shower of giblets. If you've ever flicked someone with tiny bit of damage and they exploded curiously, this is why.

Shock combos and some other things always gib.

#### Revenge!

Kill the enemy who last killed you within 15 seconds of your death and you get an orange **Revenge!** message. The time limit is a setting.

## Details

#### Kill Distance

Adds how far away your victim/killer was to the messages on your HUD.

- You killed Gorge (37m)
- You were killed by Gorge! (37m)

A meter is set as 52.5 Unreal units based on some internet post. I don't know how accurate that is, but it feels good enough in game.

#### Headshot Count

Your headshot kills for the match get counted on the usual "Head Shot!!" message from the second one on: "Head Shot!! (2)", "Head Shot!! (3)", and so on.

#### Holy Shit Count

Once a multi-kill reaches "Holy Shit!" (eight kills), the message shows its running total: "Holy Shit! (8)", "Holy Shit! (9)", and so on. With mature language turned off, the top message is "Ludicrous!" instead, and that's the one that gets counted.

#### Spree Bombs

Killing spree messages usually stop at **Wicked Sick**. Now they go even further beyond. Every 5 more kills gets you a **35-Bomb!**, **40-Bomb!**, and so on. Everyone else sees "Gorge dropped a 35-Bomb!" like they would for any other spree.

## Awards

The game's kill-count awards are normally only spoken by the announcer. These now also show up on screen where the killing spree messages go, when you earn them:

- **Flak Monkey!** for 15 flak kills
- **Combo Whore!** for 15 shock combo kills
- **Head Hunter!** for 15 headshot kills
- **Road Rampage!** for running over 10 people

And some new ones sans any announcer support, each for 15 kills:

- **Goober!** with the Bio Rifle
- **Hitscammer!** with the Shock Rifle's beam
- **Charlie Don't Surf!** with the Minigun
- **Elton John!** with rockets
- **This Ain't Quake 3!** with the Link Gun's beam
- **Doomguy!** with the Assault Rifle's bullets
- **Toasty!** with the Lightning Gun, headshots included

## Custom Message Support

Your edits to your death messages in `XGame.int` will keep working given that the distance is simply tacked on at the end.

- Gorge is bad at video games. (37m)
- Gorge is a butthole! (37m)

That tacking-on may not look the best, but it was easy to support. If you'd rather the distance be somewhere specific, put `%d` in your line and the number goes there instead. On these lines, the trailer comes right after the name with no space added, so start it with one if needed.

- Gorge, 37 meters away, has been slain.
- Did you not see Gorge standing there 37m away?

~~~ini
[xKillerMessagePlus]
YouKilled=" "
YouKilledTrailer=", %d meters away, has been slain."

[xVictimMessage]
YouWereKilledBy="Did you not see"
KilledByTrailer=" standing there %dm away?"
~~~

Note that `%d` only gets filled in while this mutator's distances are on. Without them the game shows it as-is, so you probably won't want to do this unless you're planning to always play with this mutator.

A few come from the game's own files instead, so you change them there:

- The "Head Shot!!" part of the headshot count is `DecapitationString` under `[SpecialKillMessage]` in `XGame.int`. Like with the kill distance, the count is added after it.
- "Flak Monkey!" and related are under `[DMStatsScreen]` in `UnrealGame.int`. Changing them there changes the end-of-match stats screen too.

#### Changing the new messages

Every message this mutator adds can be reworded too. Make a `KillCelebrations.int` file next to your `XGame.int` (in `System` on a stock install) and add only the lines you want to change. Anything you leave out keeps its usual text. Below, only "Rocketman!" is changed.

~~~ini
[RocketmanMessage]
RocketmanString="Fly, you fool!"

[RocketboyMessage]
RocketboyString="Rocketboy!"

[HelpBroMessage]
HelpBroString="Thanks I Could Help, Bro!"

[AirBudMessage]
AirBudString="Air Bud!"

[NiceComboMessage]
NiceComboString="Nice combo!"
WorthItString="Worth it!"

[OopsMessage]
OopsString="Oops..."

[HumiliationMessage]
HumiliationString="Humiliation!"

[SmoochMessage]
SmoochString="Smooch!"
SniperSmoochString="Other weapons exist, you know."

[OverkillMessage]
OverkillString="Overkill!"

[GibbedMessage]
GibbedString="Giblets!"

[RevengeMessage]
RevengeString="Revenge!"

[SpreeBombMessage]
SelfBombString="%n-Bomb!"
BombString="%p dropped a %n-Bomb!"

[AwardMessage]
AwardStrings[0]="Goober!"
AwardStrings[1]="Hitscammer!"
AwardStrings[2]="Charlie Don't Surf!"
AwardStrings[3]="Elton John!"
AwardStrings[4]="This Ain't Quake 3!"
AwardStrings[5]="Doomguy!"
AwardStrings[6]="Toasty!"
~~~
