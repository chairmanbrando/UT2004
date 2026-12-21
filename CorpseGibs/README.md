# Corpse Gibs

Post-death but before derezzing, you can now gib corpses. After all, why not add insult to injury?

## How Goes It?

- Any explosive projectile can do the job.
- It takes 80 post-death explosive damage to trigger.
- Damage that did the killing doesn't count.
- Skeletons and bodies already fading out are left alone.
- Low gore mode turns it off.

## A Sad Caveat

This is mostly a client-side effect. The server stops caring about a dead player/bot quite quickly, handing the ragdolling and gibbing and whatnot over to the client to deal with, so no one's corpse positions truly match.

It's possible, then, perhaps even likely in practice, that the guy you're trying to disrespect won't actually see his sad, dead body getting blown to bits after the fact. For it to happen your client-side ragdoll needs to be more or less where his client-side ragdoll is, and I don't know how likely that is. All ragdolls share the same starting conditions more or less, so maybe things are roughly equivalent most of the time, but if not there's nothing to be done about it.

Bummer, I know. If there's a possible fix at all, it would mean somehow ensuring corpse positions are shared to all clients. Simulating ragdolls on the server is a ton of extra wasteful work (if it's even possible!), and it'd probably look like jittery crap due to the tick rate. Removing ragdolling and having corpses zorp to the ground is dumb too. Even tracking corpses and relaying messages about them between client and server is a pain.

So, just do your [felony abuse of a corpse](https://www.youtube.com/watch?v=hbkzg898LEM) and hope for the best. 🤷‍♀️

## Settings

- **Full Death Throw**: Upon a killing blow, bodies fly off with the full force of the shot plus all of their current momentum. In stock form the game adjusts and heavily limits corpse velocity, and this... doesn't. It's usually some good, believable fun, but it _does_ get a bit absurd at times.
- **Max Corpse Throw Speed**: Keeps the above absurdity in check by capping how fast the killing shot (or a corpse desecration) can send a body flying. For reference, the game usually imparts a 200 unit-per-second kick based on the hit direction, so a setting of 1000 means a "kick cap" of 5x stock.
- **Bullets Don't Stop Corpses**: Assault Rifle and Minigun bullets normally stop a flying body dead in its tracks because of reasons. This only works offline and on listen servers since online clients never see bullets hit their copy of a body.
