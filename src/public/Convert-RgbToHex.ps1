function Convert-RgbToHex{
    [CmdletBinding()]
    param(
        [byte]$R,
        [byte]$G,
        [byte]$B
    )

    Write-Output "$($R.ToString("X2"))$($G.ToString("X2"))$($B.ToString("X2"))"
}