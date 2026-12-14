# todos [-Full]
# Lists the workspace's non-empty todo.md files (blank or whitespace-only
# ones are skipped), as paths VS Code's terminal can open with Ctrl+Click:
# relative from inside the workspace, absolute from elsewhere. Each shows its
# line count and how many unchecked "- [ ]" items it has.
#   -Full   also print each file's contents under its path

param(
    [Alias('f', 'c', 'Contents')]
    [switch]$Full
)

$Root = Split-Path -Parent $PSScriptRoot
$Here = (Get-Location).Path

function Get-ShownPath([string]$Path)
{
    if ( $Path.StartsWith($Here.TrimEnd('\') + '\', [StringComparison]::OrdinalIgnoreCase) )
    {
        return $Path.Substring($Here.TrimEnd('\').Length + 1)
    }
    return $Path
}

$Files = Get-ChildItem $Root -Recurse -Filter 'todo.md' -File -ErrorAction SilentlyContinue |
    Sort-Object FullName |
    Where-Object { ([IO.File]::ReadAllText($_.FullName)).Trim() -ne '' }

if ( -not $Files )
{
    Write-Host 'No non-empty todo.md files.'
    exit 0
}

foreach ( $F in $Files )
{
    $Lines = [IO.File]::ReadAllLines($F.FullName)
    $Open = @($Lines | Where-Object { $_ -match '^\s*[-*]\s+\[ \]' }).Count
    $Info = "$($Lines.Count) line" + $(if ( $Lines.Count -ne 1 ) { 's' })
    if ( $Open -gt 0 )
    {
        $Info += ", $Open open"
    }

    Write-Host (Get-ShownPath $F.FullName) -ForegroundColor Cyan -NoNewline
    Write-Host "  ($Info)" -ForegroundColor DarkGray
    if ( $Full )
    {
        $Lines | ForEach-Object { Write-Host "    $_" }
        Write-Host ''
    }
}
