# Builds the team glow overlay textures (TeamGlowRed/Blue/White.tga) for
# TeamGlowInteraction from UDamage Reward v2's TealGlow.tga: its swirl pattern
# (the stock UDamage glow's), recoloured and dimmed to Strength of the stock
# glow's brightness: TeamStrength for red and blue, FreeStrength for white
# (outside team games). Overlays are drawn additively and can't be tinted at
# runtime, so colour and strength are baked in here. Rebuild UT2026 after.
#   powershell -File MakeTeamGlow.ps1 [-TeamStrength 0.6] [-FreeStrength 0.3]

param([double]$TeamStrength = 0.6, [double]$FreeStrength = 0.3)

$Src = Join-Path $PSScriptRoot '..\..\UDamageRewardV2\Textures\TealGlow.tga'
$b = [IO.File]::ReadAllBytes((Resolve-Path $Src))
$W = [BitConverter]::ToUInt16($b, 12)
$H = [BitConverter]::ToUInt16($b, 14)
$OW = $W / 2
$OH = $H / 2

# per output pixel (2x2 average): brightness (the teal's strongest channel) and alpha
$Lum = New-Object double[] ($OW * $OH)
$Alpha = New-Object double[] ($OW * $OH)
for ( $y = 0; $y -lt $H; $y++ )
{
    for ( $x = 0; $x -lt $W; $x++ )
    {
        $i = 18 + 4 * ($y * $W + $x)
        $v = [Math]::Max($b[$i], [Math]::Max($b[$i + 1], $b[$i + 2]))
        $o = [int][Math]::Floor($y / 2) * $OW + [int][Math]::Floor($x / 2)
        $Lum[$o] += $v / 4.0
        $Alpha[$o] += $b[$i + 3] / 4.0
    }
}

# colour multipliers per channel (R, G, B)
$Colors = @{
    'Red'   = @(1.0, 0.25, 0.2);
    'Blue'  = @(0.25, 0.45, 1.0);
    'White' = @(0.75, 0.75, 0.75)
}

foreach ( $Name in $Colors.Keys )
{
    $C = $Colors[$Name]
    if ( $Name -eq 'White' ) { $Strength = $FreeStrength } else { $Strength = $TeamStrength }
    $out = New-Object byte[] (18 + 4 * $OW * $OH)
    [Array]::Copy($b, 0, $out, 0, 18)
    $wb = [BitConverter]::GetBytes([uint16]$OW)
    $hb = [BitConverter]::GetBytes([uint16]$OH)
    $out[12] = $wb[0]; $out[13] = $wb[1]; $out[14] = $hb[0]; $out[15] = $hb[1]
    for ( $o = 0; $o -lt $OW * $OH; $o++ )
    {
        $L = $Lum[$o] * $Strength
        $i = 18 + 4 * $o
        # TGA is BGRA
        $out[$i]     = [byte][Math]::Min(255, [Math]::Round($L * $C[2]))
        $out[$i + 1] = [byte][Math]::Min(255, [Math]::Round($L * $C[1]))
        $out[$i + 2] = [byte][Math]::Min(255, [Math]::Round($L * $C[0]))
        $out[$i + 3] = [byte][Math]::Round($Alpha[$o])
    }
    $Path = Join-Path $PSScriptRoot "TeamGlow$Name.tga"
    [IO.File]::WriteAllBytes($Path, $out)
    "wrote $Path"
}
