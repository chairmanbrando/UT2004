//==============================================================================
//  Lets a bot crouch only to get through low passages. Bot AI asks to crouch in
//  combat (CheckIfShouldCrouch, aiming and camping), when advancing cautiously
//  (SquadAI.CautiousAdvance) and when shielding or sniping, all by setting
//  Pawn.bWantsToCrouch from its state code. This replaces that each tick with
//  whether the path the bot is following is too low to walk standing: the
//  ReachSpec to its MoveTarget is shorter than the pawn's standing height.
//  Bots keep bCanCrouch, so the route finder still uses crouch-only paths.
//  Leaving a low passage, the pawn stands once there's room (the engine won't
//  uncrouch it under something too low).
//
//  Order matters: actors tick in spawn order, and the pawn's physics acts on
//  bWantsToCrouch during its own tick. UT2026BotsMutator spawns this as the
//  bot itself spawns, so it ticks after the bot (whose AI set the flag) and
//  before every pawn the bot gets later, and a combat crouch never starts.
//==============================================================================

class BotCrouchControl extends Info;

function Tick(float DeltaTime)
{
    local Bot B;
    local Pawn P;
    local bool bNeedCrouch;

    B = Bot(Owner);
    if ( B == None || B.bDeleteMe )
    {
        Destroy();
        return;
    }

    P = B.Pawn;
    if ( P == None || !P.bCanCrouch )
        return;

    bNeedCrouch = B.CurrentPath != None && B.CurrentPath.End != None
        && B.MoveTarget == B.CurrentPath.End
        && B.CurrentPath.CollisionHeight < P.default.CollisionHeight;

    if ( P.bWantsToCrouch != bNeedCrouch )
        P.bWantsToCrouch = bNeedCrouch;
}

defaultproperties
{
}
