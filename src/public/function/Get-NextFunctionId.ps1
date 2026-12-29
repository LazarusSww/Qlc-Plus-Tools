function Get-NextFunctionId{
    param(
        [hashtable]$QlcConfig
    )
    $QlcDocument = $QlcConfig.Document

    #Get Default Step Full COlor Wash Collection
    $OrderedIds = $QlcDocument.Workspace.Engine.Function | Sort-Object {[int]($_.ID -replace '(\d+).*', '$1')} -Descending

    [int]$maxId = $OrderedIds[0].ID -replace '(\d+).*', '$1'
    [int]$nextId = -1
    if($maxId -gt 0){
        $nextId = $maxId + 1
    }

    Write-Output $nextId

}