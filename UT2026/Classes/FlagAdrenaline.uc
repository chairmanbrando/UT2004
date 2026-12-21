//==============================================================================
//  Server-side: whoever carries a flag (CTF) or the ball (Bombing Run), both
//  a GameObject in PlayerReplicationInfo.HasFlag, gains PerSecond adrenaline a
//  second while they hold it, up to their cap. Awarded 1 at a time, every
//  1 / PerSecond seconds: AwardAdrenaline clamps to whole numbers, which would
//  drop fractions. Spawned and started by UT2026Mutator in team games.
//==============================================================================

class FlagAdrenaline extends Info;

function Start(int PerSecond)
{
    SetTimer(1.0 / PerSecond, true);
}

function Timer()
{
    local Controller C;

    for ( C = Level.ControllerList; C != None; C = C.NextController )
        if ( C.Pawn != None && C.PlayerReplicationInfo != None && C.PlayerReplicationInfo.HasFlag != None )
            C.AwardAdrenaline(1);
}
