//==============================================================================
//  Gun Game's base mutator (GameInfo.MutatorClass): hides weapon bases (kept,
//  as bots path by them), disables lockers, removes weapon pickups, and (per
//  GunGame's settings) ammo pickups, adrenaline pickups and combos.
//  Replicated, like the Arena mutator, for clients: bases and lockers are
//  static, so each client has its own to hide.
//==============================================================================

class GunGameMutator extends DMMutator
    HideDropDown
    CacheExempt;

simulated function BeginPlay()
{
    local WeaponLocker L;
    local xWeaponBase B;

    foreach AllActors(class'WeaponLocker', L)
        L.GotoState('Disabled');
    foreach AllActors(class'xWeaponBase', B)
        HideBase(B);
    Super.BeginPlay();
}

// the base and its spiral effect (which a hidden base doesn't spawn)
simulated function HideBase(xWeaponBase B)
{
    B.WeaponType = None;
    B.PowerUp = None;
    B.bHidden = true;
    if ( B.myEmitter != None )
    {
        B.myEmitter.Destroy();
        B.myEmitter = None;
    }
}

function bool CheckReplacement(Actor Other, out byte bSuperRelevant)
{
    local GunGame G;

    G = GunGame(Level.Game);

    if ( xWeaponBase(Other) != None )
    {
        HideBase(xWeaponBase(Other));
        return true;
    }
    if ( WeaponLocker(Other) != None )
    {
        Other.GotoState('Disabled');
        return true;
    }
    // all but the one GunGame.MakeDual hands a tier weapon
    if ( WeaponPickup(Other) != None && (G == None || !G.bMakingDual) )
        return false;
    if ( G != None && !G.bAdrenaline )
    {
        if ( AdrenalinePickup(Other) != None || (Combo(Other) != None && GunGameBoost(Other) == None) )
            return false;
        if ( Controller(Other) != None )
            Controller(Other).bAdrenalineEnabled = false;
    }
    if ( Ammo(Other) != None && G != None && G.AmmoPickups == 0 )
        return false;
    return true;
}

defaultproperties
{
    bNetTemporary=True
    bAlwaysRelevant=True
    RemoteRole=ROLE_SimulatedProxy
}
