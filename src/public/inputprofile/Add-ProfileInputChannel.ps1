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