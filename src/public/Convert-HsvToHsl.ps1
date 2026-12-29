function Convert-HsvToHsl{
    [CmdletBinding()]
    param(
        [int]$H,
        [byte]$S,
        [byte]$V
    )

    [double]$modifiedS, $modifiedV, $hslS, $hslL;

    $modifiedS = $S / 100.0;
    $modifiedV = $V / 100.0;

    $hslL = $modifiedV * (1 - $modifiedS / 2);
    $hslS = if($hslL -eq 0 || $hslL -eq 1){0}else{($modifiedV - $hslL) / [Math]::Min($hslL, 1 - $hslL)};

    Write-Output @{H=$H; S = [byte][Math]::Round($hslS * 100); L = [byte][Math]::Round($hslL * 100)};
}