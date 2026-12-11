# Corpse Gibs

Post-death but before derezzing, you can now gib corpses. After all, why not add insult to injury?

#### Quick functionality notes

- Any explosive projectile can do the job.
- It takes 80 post-death explosive damage to trigger.
- Damage that did the killing doesn't count.
- Skeletons and bodies already fading out are left alone.
- Low gore mode turns it off.

#### A sad caveat

This is mostly a client-side effect. The server stops caring about a dead player/bot quite quickly, handing the ragdolling over to the client to deal with, so no one's corpse positions truly match. It's possible, then, perhaps even likely in practice, that the guy you're trying to disrespect won't actually see his sad, dead body getting blown to bits after the fact. Bummer, I know.
