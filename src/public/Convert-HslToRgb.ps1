function Convert-HslToRgb{
    [CmdletBinding()]
    param(
        [int]$H,
        [byte]$S,
        [byte]$L
    )

    [double]$modifiedH, $modifiedS, $modifiedL, $q, $p;
    [double]$r = 1
    [double]$g = 1
    [double]$b = 1

    $modifiedH = $H / 360.0;
    $modifiedS = $S / 100.0;
    $modifiedL = $L / 100.0;

    $q = if($modifiedL -lt 0.5){$modifiedL * (1 + $modifiedS)}else{$modifiedL + $modifiedS - $modifiedL * $modifiedS};
    $p = 2 * $modifiedL - $q;

    if ($modifiedL -eq 0){  #if the lightness value is 0 it will always be black
        $r = 0;
        $g = 0;
        $b = 0;
    }
    elseif ($modifiedS -ne 0)
    {
        $r = Get-Hue -p $p -q $q -t $($modifiedH + 1.0 / 3)
        $g = Get-Hue -p $p -q $q -t $modifiedH
        $b = Get-Hue -p $p -q $q -t $($modifiedH - 1.0 / 3)
    }
    else #ensure greys are not converted to white
    {
        $r = $modifiedL;
        $g = $modifiedL;
        $b = $modifiedL;
    }

    Write-Output @{R = [byte][Math]::Round($r * 255); G = [byte][Math]::Round($g * 255); B = [byte][Math]::Round($b * 255)};
}