//==============================================================================
//  Fixes a stock bug with hidden weapons (Handedness 2): firing lights up the
//  1st-person weapon (xWeaponAttachment.WeaponLight), which only follows the
//  player because Weapon.RenderOverlays moves it to the view each frame. With
//  the weapon hidden, RenderOverlays returns before that, so the weapon stays
//  where it spawned (the pickup it came from) and the muzzle light flashes
//  there. This actor, replicated to every client, keeps the local player's
//  hidden weapon at their eyes instead.
//==============================================================================

class HiddenWeaponFix extends ReplicationInfo;

simulated function Tick(float DeltaTime)
{
    local PlayerController PC;
    local Pawn P;

    if ( Level.NetMode == NM_DedicatedServer )
    {
        Disable('Tick');
        return;
    }

    PC = Level.GetLocalPlayerController();
    if ( PC == None )
        return;
    P = PC.Pawn;
    if ( P == None || P.Weapon == None || Vehicle(P) != None )
        return;

    if ( PC.Handedness < -1 || PC.Handedness > 1 )
        P.Weapon.SetLocation(P.Location + P.EyePosition());
}
