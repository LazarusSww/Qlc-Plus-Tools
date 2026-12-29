function Get-ProfileNextChannelId{
    param(
        [xml]$QlcProfileDocument,
        [string]$FilterNamePrefix
    )

    #Get Default Step Full COlor Wash Collection
    $OrderedIds = $QlcProfileDocument.InputProfile.Channel | Sort-Object {[int]($_.Number -replace '(\d+).*', '$1')} -Descending
    $FilteredOrderedIds = $OrderedIds
    if(![string]::IsNullOrEmpty($FilterNamePrefix)){
        $FilteredOrderedIds = $OrderedIds | Where-Object{$_.Name -like "$FilterNamePrefix*"}
    }

    [int]$maxId = $FilteredOrderedIds[0].Number -replace '(\d+).*', '$1'
    [int]$nextId = -1
    if($maxId -gt 0){
        $nextId = $maxId + 1
    }

    if($OrderedIds.Number -contains $nextId){
        Write-Error "Channel Number already in use"
        $nextId = -1
    }

    Write-Output $nextId
}