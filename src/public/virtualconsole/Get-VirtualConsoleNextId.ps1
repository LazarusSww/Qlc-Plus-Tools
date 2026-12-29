function Get-VirtualConsoleNextId{
    param(
        [hashtable]$QlcConfig,
        [switch]$DontFill
    )
    
    $allNodes = $QlcConfig.Document.Workspace.VirtualConsole.SelectNodes(".//*[@ID]")

    $nodes = $allNodes | Where-Object{$_.LocalName -notin @("Function", "Fixture", "Axis", "Preset")} | Sort-Object {[int]($_.ID -replace '(\d+).*', '$1')} -Descending

    [int]$max = $nodes.id | Select-Object -First 1
    $nextId = $max + 1

    if(!$DontFill){
        if($nodes.count -eq $max){

        }
        else{

            for ($i = 0; $i -lt $max; $i++) {
                if($nodes.ID -notcontains $i){
                    $nextId = $i
                    break
                }
            }
        }
    }

    Write-Output $nextId
}