
function Get-HueValue{
    [CmdletBinding()]
    param(
        [double]$p,
        [double]$q,
        [double]$t
    )
    
    [double]$value = $p;

    if ($t -lt 0){
        $t += 1
    }
    if ($t -gt 1){
        $t -= 1
    }

    if ($t -lt 1.0 / 6)
    {
        $value = $p + ($q - $p) * 6 * $t;
    }
    elseif ($t -lt 1.0 / 2)
    {
        $value = $q;
    }
    elseif ($t -lt 2.0 / 3)
    {
        $value = $p + ($q - $p) * (2.0 / 3 - $t) * 6;
    }

    Write-Output $value;
}