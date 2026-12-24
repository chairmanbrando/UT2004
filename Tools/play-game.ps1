# play <game> [map filter] [?Option=Value...]
# play <map filter> [?Option=Value...]
#
# Starts an offline match of <game> on a random map of that type, with the
# mutators last picked in the game's Instant Action menu (User.ini,
# [GUI2K4.UT2K4Tab_MutatorSP] LastActiveMutators). Launching with a map on the
# command line skips the menu, so its mutators have to be passed along here.
# Everything else (time limit, goal score, bots, ...) comes from each game
# type's saved settings, as the menu leaves them.
#
#   play ctf                 random CTF map
#   play dm rank             random DM map with "rank" in its name
#   play dm wip              maps with "WIP" in their names, which are skipped
#                            unless the filter has "wip" in it (same for "TEST")
#   play ctf face ?NumBots=8?Difficulty=5   extra URL options (see RandomDM.ps1)
#   play tdm ?Mutator=UT2026.UT2026Mutator  your own mutator list instead
#   play idm                 DM with instagib added (also itdm, ivctf, ibr,
#                            idom, ions; ictf is the stock Instagib CTF game)
#   play rankin              not a game: a random map of any game type with
#                            "rankin" in its name, played as its prefix's game
#                            (DM-Rankin as dm, CTF-Rankin as ctf, ...)
#
# Run through play.cmd beside it, like build.cmd: this file isn't named
# play.ps1 so that "play" in PowerShell finds play.cmd, which bypasses the
# script execution policy.

param([Parameter(ValueFromRemainingArguments = $true)][string[]]$Words)

# game types: class, the map name prefix they play on, and for an instagib
# variant ($true), the instagib mutator added (unless one's already there)
$Games = [ordered]@{
    dm    = @('XGame.xDeathMatch',             'DM')
    idm   = @('XGame.xDeathMatch',             'DM',   $true)
    tdm   = @('XGame.xTeamGame',               'DM')
    itdm  = @('XGame.xTeamGame',               'DM',   $true)
    ctf   = @('XGame.xCTFGame',                'CTF')
    ictf  = @('XGame.InstagibCTF',             'CTF')
    vctf  = @('XGame.xVehicleCTFGame',         'VCTF')
    ivctf = @('XGame.xVehicleCTFGame',         'VCTF', $true)
    br    = @('XGame.xBombingRun',             'BR')
    ibr   = @('XGame.xBombingRun',             'BR',   $true)
    dom   = @('XGame.xDoubleDom',              'DOM')
    idom  = @('XGame.xDoubleDom',              'DOM',  $true)
    ons   = @('Onslaught.ONSOnslaughtGame',    'ONS')
    ions  = @('Onslaught.ONSOnslaughtGame',    'ONS',  $true)
    as    = @('UT2k4Assault.ASGameInfo',       'AS')
    lms   = @('BonusPack.xLastManStandingGame', 'DM')
    mut   = @('BonusPack.xMutantGame',         'DM')
    inv   = @('SkaarjPack.Invasion',           'DM')
    gg    = @('GunGame.GunGame',               'DM')
}

# each map prefix's game for a map search (play <map filter>): the first
# non-instagib one listed above that plays on it
$PrefixGames = @{}
foreach ($Key in $Games.Keys) {
    $P = $Games[$Key][1]
    if ($Games[$Key].Count -eq 2 -and -not $PrefixGames.ContainsKey($P)) { $PrefixGames[$P] = $Key }
}

function Show-Usage {
    Write-Host 'usage: play <game> [map filter] [?Option=Value...]'
    Write-Host '       play <map filter> [?Option=Value...]'
    Write-Host ('games: ' + ($Games.Keys -join ', '))
}

$Root = Split-Path $PSScriptRoot -Parent
$System = Join-Path $Root 'System'

$Type = $null; $Filter = $null; $Options = ''
foreach ($W in $Words) {
    if ($W.StartsWith('?')) { $Options += $W }
    elseif (-not $Type) { $Type = $W.ToLower() }
    elseif (-not $Filter) { $Filter = $W }
    else { Show-Usage; exit 1 }
}
if (-not $Type) { Show-Usage; exit 1 }
# not a game: a map search across every game type's maps, the game picked from
# the map found
$Search = -not $Games.Contains($Type)
if ($Search) {
    if ($Filter) { Show-Usage; exit 1 }
    $Filter = $Type
    $Type = $null
}

if (Get-Process UT2004 -ErrorAction SilentlyContinue) {
    Write-Host 'UT2004 is already running.' -ForegroundColor Red
    exit 1
}

if ($Search) {
    $Maps = @(Get-ChildItem (Join-Path $Root 'Maps') -Filter '*-*.ut2' |
        Where-Object { $PrefixGames.ContainsKey(($_.BaseName -split '-', 2)[0]) })
}
else {
    $Game, $Prefix, $Instagib = $Games[$Type]
    $Maps = @(Get-ChildItem (Join-Path $Root 'Maps') -Filter "$Prefix-*.ut2")
}
if ($Filter) { $Maps = @($Maps | Where-Object { $_.BaseName -like "*$Filter*" }) }
# works in progress and test maps (WIP or TEST in the name, in capitals) only
# when the filter asks for them
foreach ($Skip in 'WIP', 'TEST') {
    if ($Filter -notmatch "(?i)$Skip") { $Maps = @($Maps | Where-Object { $_.BaseName -cnotmatch $Skip }) }
}
if ($Maps.Count -eq 0) {
    if ($Search) {
        Write-Host "'$Filter' isn't a game, and no maps match it" -ForegroundColor Red
        Show-Usage
        exit 1
    }
    $What = "$Prefix-*"
    if ($Filter) { $What += " matching '$Filter'" }
    Write-Host "no $What maps in Maps\" -ForegroundColor Red
    exit 1
}
$Map = ($Maps | Get-Random).BaseName
if ($Search) {
    $Type = $PrefixGames[($Map -split '-', 2)[0]]
    $Game, $Prefix, $Instagib = $Games[$Type]
}

$Url = "${Map}?Game=$Game"
if ($Options -notmatch '(?i)\?Mutator=') {
    # the Instant Action menu's (MutatorSP), not the host-a-server one's (MutatorMP)
    $Section = ''
    foreach ($Line in Get-Content (Join-Path $System 'User.ini')) {
        if ($Line -match '^\s*\[') { $Section = $Line.Trim(); continue }
        if ($Section -eq '[GUI2K4.UT2K4Tab_MutatorSP]' -and $Line -match '^\s*LastActiveMutators\s*=\s*(.*)$') {
            if ($Matches[1].Trim()) { $Url += '?Mutator=' + $Matches[1].Trim() }
            break
        }
    }
}
$Url += $Options

# instagib or zoom instagib, either one, already in the list counts
if ($Instagib -and $Url -notmatch '(?i)[?=,]XGame\.Mut(Zoom)?InstaGib(,|\?|$)') {
    if ($Url -match '(?i)\?Mutator=') { $Url = $Url -replace '(?i)(\?Mutator=[^?]*)', '$1,XGame.MutInstaGib' }
    else { $Url += '?Mutator=XGame.MutInstaGib' }
}

# AutoDemo's server-side demo only records the players, their fire and what's
# spawned in a networked game: an offline one leaves them out, so it's hosted
# as a listen server instead (no one else can join without knowing it's up)
if ($Url -match '(?i)[?=,]AutoDemo\.' -and $Url -notmatch '(?i)\?Listen(\?|=|$)') { $Url += '?Listen' }

Write-Host "$Map ($Game)" -ForegroundColor Green
if ($Url -match '\?Mutator=([^?]*)') {
    # Pkg.MutPkg, Pkg.PkgMutator and the like shown as just Pkg; others in full
    $Shown = foreach ($M in ($Matches[1] -split ',')) {
        $Pkg, $Class = $M -split '\.', 2
        if ($Class -and $Class.IndexOf($Pkg, [StringComparison]::OrdinalIgnoreCase) -ge 0) { $Pkg } else { $M }
    }
    Write-Host ('mutators: ' + ($Shown -join ', ')) -ForegroundColor DarkGray
}
Start-Process (Join-Path $System 'UT2004.exe') -ArgumentList $Url -WorkingDirectory $System
