function Update-SongPages{
    param(
        [hashtable]$QlcConfig,
        [string]$Song,
        [int]$SongNumber,
        [int]$Universe,
        [int]$FrameId = 22
    )
    #$QlcDocument = $QlcConfig.Document
    $page = $SongNumber - 1

    $Frame = Get-VirtualConsoleElement -QlcConfig $QlcConfig -Id $FrameId -ElementType Frame
    $SongShortcut = $frame.SelectNodes(".//qlc:Shortcut[@Page=$page]", $QlcConfig.NamespaceManager)

    if($SongShortcut.Name -ne $Song){
        $SongShortcut.SetAttribute("Name", "$Song")
    }

    if($null -eq $SongShortcut.Input){
        #Lookup input channel
        $uni = $QlcConfig.Profiles."$Universe".Profile
        $nsm = $QlcConfig.Profiles."$Universe".NamespaceManager
        $Channel = $uni.SelectNodes("//qlc:Channel[qlc:Name='Song Select $SongNumber']", $nsm)
        
        $newInput = $QlcConfig.Document.CreateElement("Input", $QlcConfig.Document.DocumentElement.NamespaceURI)
        $newInput.SetAttribute("Universe", "$Universe")
        $newInput.SetAttribute("Channel", "$($Channel.Number)")
        $SongShortcut.AppendChild($newInput) | Out-Null
    }
    
    $existingCuelist = $frame.SelectSingleNode(".//qlc:CueList[@Caption='$song']", $QlcConfig.NamespaceManager)
    if($existingCuelist.Count -eq 0 -and $SongNumber -ne 1){
        $existingCuelist = $frame.SelectSingleNode(".//qlc:CueList[@Page='$($SongNumber - 1)']", $QlcConfig.NamespaceManager)
    }

    if($existingCuelist.Count -ne 0){
        
    }
    else{
        $templateCueList = $frame.SelectSingleNode(".//qlc:CueList[@ID='0']", $QlcConfig.NamespaceManager)
        $existingCuelist = $templateCueList.Clone()
        $NextId = Get-VirtualConsoleNextId -QlcConfig $QlcConfig

        $existingCuelist.SetAttribute("ID", "$NextId")
        $existingCuelist.SetAttribute("Caption", "$Song")
        $existingCuelist.SetAttribute("Page", "$($SongNumber - 1)")
        $existingCuelist = $frame.AppendChild($existingCuelist)
    }

    $funcId = Get-Function -QlcConfig $QlcConfig -Name "$SongNumber. $song (Chaser)" -FunctionType Chaser
    if(!$funcId){
        $funcId = @{ID="4294967295"}
    }

    $existingCuelist.Chaser = $funcId.ID
}