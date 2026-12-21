Bot fixes found along the way but not done yet.

### Aiming and dodging

- **Planned wall dodges:** `TryToDuck` still dodges bots toward walls planning to wall dodge off them. Now that wall dodge is blocked, they just land against the wall. Could steer them away from walls instead.

### Standing still to shoot

- **Ranged attack stops:** a bot that chooses a ranged attack (`Bot.RangedAttack`) stops, turns if needed, fires, then stands for 0.1s plus `0.2 + (0.5 to 1.0) * 0.4 * (7 - skill)` seconds: 1.7-3.1s at Novice, 0.9-1.5s at Adept, 0.3s at Godlike. Then it decides again and often picks another stop. Two ways in:
  - the stop's length, via the weapon's `RangedAttackTime` or by cutting the state's last `Sleep` short;
  - how often a stop is picked over strafing: `ChooseAttackMode` stands to shoot unless `FRand() <= 0.17 * (skill + Tactics - 1)`, about half the time at Adept, and always with a sniping weapon past 2000 * (1 to 2) units (`SniperRifle.RecommendRangedAttack`). Keeping the sniper stops while cutting them for splash and rapid-fire weapons covers the "standing still to fire rockets" grievance.

### From Gun Game's bot

These work in `GunGame\Classes\GunGameBot.uc` and could move into UT26Bot for every game type. Gun Game spawns its own bot class, so it would then need to extend UT26Bot (and get its settings without the mutator).

- **Shock Rifle:** beam instead of balls at visible enemies past 1200 units (`BeamAtRange`). Covers part of the Shock Rifle grievance.
- **Mine Layer:** shoots mines at the floor toward the enemy instead of lobbing them at them (`AdjustAim`).
- **Redeemer:** holds fire until the warhead would land outside its own blast, firing anyway after 3 seconds (`WeaponFireAgain`, `RedeemerTooClose`).
- **Retreating:** only compares health and height, not weapons, so having weak weapons don't send bots running (`RelativeStrength`, `ChooseAttackMode`). Probably Gun Game-only, since there everyone's stuck with their tier weapon.
