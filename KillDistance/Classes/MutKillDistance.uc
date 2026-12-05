//==============================================================================
//  Kill Distance: "You killed X (37m)" on the killer's HUD, and "You were
//  killed by X! (37m)" on the victim's (KillDistanceVictimMessage).
//  - The game's death message (xDeathMessage, every stock game type's but
//    Invasion's) becomes KillDistanceDeathMessage, whose "You killed" line is
//    KillDistanceMessage. Other death messages are left alone, and so the
//    line stays stock there.
//  - KillDistanceRules measures each kill and sends the killer, and anyone
//    spectating them, the line again with the distance; it's a unique
//    message, so it replaces the plain one.
//==============================================================================

class MutKillDistance extends Mutator;

function PostBeginPlay()
{
    local GameRules G;

    Super.PostBeginPlay();
    if ( Level.Game.DeathMessageClass == class'xDeathMessage' )
        Level.Game.DeathMessageClass = class'KillDistanceDeathMessage';

    G = Spawn(class'KillDistanceRules');
    if ( Level.Game.GameRulesModifiers == None )
        Level.Game.GameRulesModifiers = G;
    else
        Level.Game.GameRulesModifiers.AddGameRules(G);
}

defaultproperties
{
    GroupName="KillDistance"
    FriendlyName="Kill Distance"
    Description="Adds how far away your victim was to the 'You killed' message, and your killer to the 'You were killed by' one, in meters."
    bAddToServerPackages=True
}
