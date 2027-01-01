# build <package> [<package> ...] | build all
#
# Rebuilds UnrealScript packages: deletes System\<Package>.u for each one named
# and runs "ucc make" from System, which compiles every EditPackages entry
# whose .u is missing. ucc is run with System\Build.ini (ini=Build.ini), made
# here each time: UT2004.ini plus build-packages.txt's packages, which are kept
# out of UT2004.ini so UnrealEd doesn't load them and they can be rebuilt with
# it open. Names are matched against both, ignoring case. "all" means every
# package with its source in the game folder (a <Package>\Classes folder). If
# <Package>\System exists, the new .u and .ucl are copied there for release.
# Run through build.cmd beside it: this file isn't named build.ps1 so that
# "build" in PowerShell finds build.cmd, which bypasses the script execution
# policy, rather than this.

param([Parameter(ValueFromRemainingArguments = $true)][string[]]$Names)

$Root = Split-Path $PSScriptRoot -Parent
$System = Join-Path $Root 'System'
$Ini = Join-Path $System 'UT2004.ini'
$BuildIni = Join-Path $System 'Build.ini'
$ListFile = Join-Path $PSScriptRoot 'build-packages.txt'
$Enc = [Text.Encoding]::Default     # the game's inis are ANSI

$IniLines = [IO.File]::ReadAllLines($Ini, $Enc)
$IniPackages = @($IniLines | Where-Object { $_ -match '^\s*EditPackages\s*=\s*(\S+)' } |
    ForEach-Object { $Matches[1] })
$Extra = @()
if (Test-Path $ListFile) {
    $Extra = @(Get-Content $ListFile | ForEach-Object { $_.Trim() } |
        Where-Object { $_ -ne '' -and -not $_.StartsWith('#') } |
        Where-Object { $IniPackages -notcontains $_ })
}
$EditPackages = @($IniPackages + $Extra)
$Own = @($EditPackages | Where-Object { Test-Path (Join-Path $Root "$_\Classes") })

if (-not $Names -or $Names.Count -eq 0) {
    Write-Host 'usage: build <package> [<package> ...]   or   build all'
    Write-Host ('packages: ' + ($Own -join ', '))
    exit 1
}

$Packages = @()
foreach ($Name in $Names) {
    if ($Name -eq 'all') { $Packages += $Own; continue }
    $Match = $EditPackages | Where-Object { $_ -eq $Name } | Select-Object -First 1
    if (-not $Match) {
        Write-Host "no package named '$Name' in UT2004.ini's EditPackages or Tools\build-packages.txt" -ForegroundColor Red
        Write-Host ('packages: ' + ($Own -join ', '))
        exit 1
    }
    $Packages += $Match
}
$Packages = @($Packages | Select-Object -Unique)

if (Get-Process UT2004 -ErrorAction SilentlyContinue) {
    Write-Host 'UT2004 is running; close it first (its packages are loaded).' -ForegroundColor Red
    exit 1
}

# UT2004.ini with the extra packages after its last EditPackages entry
$Last = -1
for ($i = 0; $i -lt $IniLines.Length; $i++) {
    if ($IniLines[$i] -match '^\s*EditPackages\s*=') { $Last = $i }
}
if ($Last -lt 0) {
    Write-Host 'no EditPackages entries in System\UT2004.ini' -ForegroundColor Red
    exit 1
}
$Lines = [Collections.Generic.List[string]]::new($IniLines)
$Lines.InsertRange($Last + 1, [string[]]@($Extra | ForEach-Object { "EditPackages=$_" }))
[IO.File]::WriteAllLines($BuildIni, $Lines, $Enc)

$EditorOpen = [bool](Get-Process UnrealEd -ErrorAction SilentlyContinue)
foreach ($Pkg in $Packages) {
    $U = Join-Path $System "$Pkg.u"
    if (Test-Path $U) {
        try { Remove-Item $U -Force -ErrorAction Stop }
        catch {
            if ($EditorOpen) {
                Write-Host "can't delete $Pkg.u: UnrealEd has it loaded (in UT2004.ini's EditPackages, used by the open map, or opened in a browser). Close UnrealEd first." -ForegroundColor Red
            } else {
                Write-Host "can't delete $Pkg.u: $($_.Exception.Message)" -ForegroundColor Red
            }
            exit 1
        }
        Write-Host "deleted $Pkg.u" -ForegroundColor DarkGray
    }
}

Push-Location $System
try {
    # "ini=", not "-ini=": tested, ucc make silently ignores "-ini=Build.ini"
    # (falling back to Default.ini's packages) though "-ini=.\Build.ini" works
    & .\ucc.exe make ini=Build.ini | ForEach-Object {
        $Line = $_.TrimEnd()
        # blank lines and ucc's "---- Package - Release ----" banner for every package
        if ($Line -eq '' -or $Line -match '^-+.* - Release-+$') { return }
        if ($Line -match ': Error|^Error|Failure|error\(s\)' -and $Line -notmatch '\b0 error\(s\)') {
            Write-Host $Line -ForegroundColor Red
        } elseif ($Line -match ': Warning|[1-9]\d* warning\(s\)') {
            Write-Host $Line -ForegroundColor Yellow
        } elseif ($Line -match '^Success') {
            Write-Host $Line -ForegroundColor Green
        } else {
            Write-Host $Line
        }
    }
    $Code = $LASTEXITCODE
}
finally {
    Pop-Location
}

foreach ($Pkg in $Packages) {
    if (-not (Test-Path (Join-Path $System "$Pkg.u"))) {
        Write-Host "$Pkg.u wasn't built" -ForegroundColor Red
        $Code = 1
        continue
    }
    # a <Package>\System folder holds the released build: keep it current
    $Release = Join-Path $Root "$Pkg\System"
    if (Test-Path $Release) {
        foreach ($Ext in 'u', 'ucl') {
            $File = Join-Path $System "$Pkg.$Ext"
            if (Test-Path $File) { Copy-Item $File $Release -Force }
        }
        Write-Host "copied $Pkg.u to $Pkg\System" -ForegroundColor DarkGray
    }
}
exit $Code
