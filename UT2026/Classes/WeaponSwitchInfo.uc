//==============================================================================
//  Quake-style weapon switching (UT2026Mutator.bQ3WeaponSwitch): every weapon
//  puts down and brings up in the same SwitchTime (0.33s, stock's default),
//  with its put-down and select animations retimed to match, and a weapon that
//  was just fired stays up for its whole refire time first (MinReloadPct 1).
//  Weapon.PutDown holds the weapon up for the time left minus
//  FireRate * (1 - MinReloadPct), so MinReloadPct is the share of the refire
//  that must pass: stock 0.5, the Lightning Gun 0.25, the AVRiL 0.
//  A switch asked for during the refire still happens, once it's over;
//  fire-on-release modes still can't switch while charging (Weapon.PutDown).
//  Both the server and the owning client run the switch timers (Weapon.PutDown
//  / BringUp / Timer are simulated), so both need the new values: UT2026Mutator
//  sets weapons as they spawn on the server (bots' included), and this actor,
//  spawned only with the setting on and replicated to every client, sets the
//  local player's weapons there, checking each tick for new ones.
//==============================================================================

class WeaponSwitchInfo extends ReplicationInfo;

var float SwitchTime;   // every weapon's put-down and bring-up time

// Sets W's switch times and refire hold, once: a weapon already on the new
// values was already set
static function SetWeapon(Weapon W)
{
    local float Time;

    Time = default.SwitchTime;
    if ( W == None || (W.PutDownTime == Time && W.BringUpTime == Time && W.MinReloadPct == 1) )
        return;

    W.PutDownTime = Time;
    W.BringUpTime = Time;
    W.MinReloadPct = 1;
    // each animation was made to last its stock time
    if ( W.default.PutDownTime > 0 )
        W.PutDownAnimRate = W.default.PutDownAnimRate * W.default.PutDownTime / Time;
    if ( W.default.BringUpTime > 0 )
        W.SelectAnimRate = W.default.SelectAnimRate * W.default.BringUpTime / Time;
}

simulated function Tick(float DeltaTime)
{
    local PlayerController PC;
    local Inventory Inv;

    if ( Level.NetMode == NM_DedicatedServer )
    {
        Disable('Tick');
        return;
    }

    PC = Level.GetLocalPlayerController();
    if ( PC == None || PC.Pawn == None )
        return;

    for ( Inv = PC.Pawn.Inventory; Inv != None; Inv = Inv.Inventory )
        if ( Weapon(Inv) != None )
            SetWeapon(Weapon(Inv));
}

defaultproperties
{
    SwitchTime=0.330000
}