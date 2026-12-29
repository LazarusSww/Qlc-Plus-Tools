function Get-ProfileChannelId{
    param(
        [xml]$QlcProfileDocument,
        [string]$Name
    )

    #Get Default Step Full COlor Wash Collection
    $OrderedIds = $QlcProfileDocument.InputProfile.Channel | Sort-Object {[int]($_.Number -replace '(\d+).*', '$1')} -Descending
    $FilteredOrderedIds = $OrderedIds
    if(![string]::IsNullOrEmpty($Name)){
        $FilteredOrderedIds = $OrderedIds | Where-Object{$_.Name -like "$Name"}
    }

    Write-Output $FilteredOrderedIds
}