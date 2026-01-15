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

function Add-ProfileInputChannel{
    param(
        [xml]$QlcProfileDocument,
        [int]$Number,
        [int]$StartChannel,
        [string]$NamePrefix,
        [string]$Type = "Button"
    )

    $NamePrefix = $NamePrefix.Trim()
    $ChannelName = "$($NamePrefix.Trim()) $Number"

    $CurrentChannels = $QlcProfileDocument.InputProfile.Channel | Where-Object{$_.Name -like "$NamePrefix*"} | Sort-Object {[int]($_.Name.Replace($NamePrefix,"").Trim() -replace '(\d+).*', '$1')}
    
    if($CurrentChannels.Name -contains $ChannelName){
        Write-Warning "Channel already exists, no update to apply"
    }
    else{
        $NextId = Get-ProfileNextChannelId -QlcProfileDocument $QlcProfileDocument -FilterNamePrefix $NamePrefix
        $RefNode = $CurrentChannels | Where-Object {$_.Number -eq ($NextId - 1)}
        if($NextId -ne -1){
            $newChannel = $QlcProfileDocument.CreateElement("Channel")
            $newChannel.SetAttribute("Number", "$NextId")
            $newName = $QlcProfileDocument.CreateElement("Name")
            $NewName.InnerText = $ChannelName
            $newChannel.AppendChild($NewName) | Out-Null
            $newType = $QlcProfileDocument.CreateElement("Type")
            $newType.InnerText = $Type
            $newChannel.AppendChild($newType) | Out-Null
            $newChannel.RemoveAttribute("xmlns")

            if($RefNode){
                $newChannel = $QlcProfileDocument.InputProfile.FirstChild.ParentNode.InsertAfter($newChannel, $RefNode)
            }
            else{
                $newChannel = $QlcProfileDocument.InputProfile.FirstChild.ParentNode.AppendChild($newChannel)
            }
            
        }
    }

    #Write-Output $QlcProfileDocument
}


$profileFilePath = 'C:\Users\sam\QLC+\InputProfiles\Rain-ShowControlLoopback.qxi'

[xml]$profileDocument = Get-Content $profileFilePath

Get-ProfileChannelId -QlcProfileDocument $profileDocument -Name 'Song Select 3'

#Update-EmptyChase -QlcProfileDocument $QlcProfileDocument

#@(25..100) | ForEach-Object{Add-InputChannel -QlcProfileDocument $profileDocument -NamePrefix "Song Select" -Number $_}


#$profileDocument.Save($profileFilePath)