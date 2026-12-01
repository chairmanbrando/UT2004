# Fortnite Mode

UT2004 has a third-person view built in: press F4 (or whatever's set to `ToggleBehindView`). It's disabled online outside of spectator mode so you might've never noticed. Even if you could've enabled it while playing, aiming in this mode is broken, presumably on purpose, as no matter the your look angle your shots come out horizontally.

But what if aiming from behind your character actually worked?

## <abbr title="Third-Person Perspective">TPP</abbr> Because Reasons

I'm not entirely sure what prompted me to try to "fix" this issue. In my staunch opinion, shooters of the more tactical variety are straight-up *ruined* by TPP. PUBG is chief among them and the one that really drew my ire years ago when it was the hottest game on Steam.

Being able to gather information without exposing yourself to danger is a cardinal sin in tactical game design. Imagine staying alive 25 minutes in a 30-minute match only to die suddenly and helplessly because a guy in a house was watching you from behind a wall. Thanks to TPP he was able to wait until you were most helpless, pre-aim the perfect shot, and step out already firing. It's lame, unfair, and has no counterplay because you don't and can't see the guy until it's too late.

However, all this sin business is perhaps only true if the game is slower in pace -- one in which a death is a Serious Event. Arena shooters are [in]famously *not* setup that way: death is frequent, expected, balanced for, and simply a part of how matches unfold. One doesn't "gather information" in the same way, so the sin of TPP is potentially far less glaring an issue. Thus, I decided to experiment. This also gave me a chance to add sprinting to the game: hold a key and run faster but lose the ability to shoot!

Does it all work? I think so! I'm surprised by how much I don't hate it in UT2004 whereas I will never play a slower game like PUBG if it's in TPP. Yes, you can still cheese the perspective by lining up shots while hidden behind walls. But being caught on the wrong side of it isn't nearly as infuriating in such a fast-paced, death-heavy game. I still wouldn't play a 1v1 in TPP, though.

This is all in theory, of course. I haven't played this online, so maybe TPP is just bad in every shooter game in the end. 🤷‍♀️

## Mutator Settings

**Lock Third Person**\
Off by default. Each life always starts in TPP; with this on, players can't switch to FPP.

**Sprinting**\
On by default. Turns the Sprint control (below) on or off for everyone.

**Sprint Widens View**\
Off by default. Sprinting widens your field of view by up to 10%, easing in as you speed up and back out as you slow down.

## Controls

#### Swap Camera Shoulder

Moves the camera between your right and left shoulder. Bind it under `Settings > Input > Configure Controls` in the Fortnite Mode section or from the console with `set input <key> SwapShoulder`. Your choice sticks through deaths, and each new match starts on the right.

#### Sprint

Hold to run up to 40% faster (as fast as the Speed combo) while moving forward. Bind it in the same menu section as above or with `set input <key> Button bSprint`. Sprinting while under the effects of the Speed combo does nothing; Speed is sprinting on steroids already.

You can't shoot or put up your shield while sprinting. The crosshair hides while you can't shoot as a handy reminder. There's no stamina to deal with, mostly because I hate that crap. You remain at sprinting speed until you release the key or do a move that stops it. Does this mean you can sprint your way home with a flag in your hands? Yes, it does.

However, regaining the ability to shoot is not instant! Ending a sprint keeps you locked out (thus keeping the crosshair hidden) for half a second. This happens regardless of how your sprinting ends: you let go of your key, run into a wall, get blasted the other direction, etc. Balance and such; you can sprint all you want but what might it cost if you overuse it?

## Compatibility

The "fix" that makes TPP possible lives in the player controller, so the mutator swaps in its own. That makes it incompatible with other mods that replace the controller like UTComp. Whichever loads first gets its controller, and the other's controller features don't work.

## Known Issues

The game's animations don't match your weapon with your crosshair placement. Your character simply doesn't aim the weapon high or low enough, and it's most obvious when aiming at more extreme vertical angles. The model would fold itself in half from the hip to follow the crosshair in such moments, so it doesn't. As a result various firing effects can look off. It's most noticeable with the Link Gun: the higher or lower your aim the more the beam will bend from the gun model to your crosshair. It's just a visual thing as far as I can tell; your shots go to your crosshair and that's what matters.

Your character does *not* switch to a left-handed stance when you swap shoulders. The animations for it don't exist. Could they be made to exist? I have no idea!
