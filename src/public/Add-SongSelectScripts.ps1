function Add-SongSelectScripts{
    param(
        [hashtable]$QlcConfig,
        [int]$SongNumber,
        [int]$FixtureId = 39,
        [int]$MaxFixtureChannel = 100
    )
    $QlcDocument = $QlcConfig.Document

    $PreFix = "Script - SS"

    $ScriptName = "$PreFix$SongNumber"

    $CurrentSongSelects = $QlcDocument.Workspace.Engine.Function | Where-Object{$_.Type -eq 'Script' -and $_.Name -like "$PreFix*"} | Sort-Object {[int]($_.Name.Replace($PreFix,"") -replace '(\d+).*', '$1')}

    $FirstSongSelect = $CurrentSongSelects[0]
    
    if($CurrentSongSelects.Name -contains $ScriptName){
        #Already exists, do we update?
        $editScript = $CurrentSongSelects | Where-Object {$_.Name -eq $ScriptName}
    }
    else{
        $NextId = Get-NextFunctionId -QlcConfig $QlcConfig
        $editScript = $FirstSongSelect.Clone()
        $editScript.SetAttribute("ID", "$NextId")
        $editScript.SetAttribute("Name", $ScriptName)
        $editScript = $QlcDocument.Workspace.Engine.AppendChild($editScript)
    }

    $cleanup= @()
    $editScript.GetElementsByTagName("Command") | ForEach-Object {$cleanup += $_}
    $cleanup | ForEach-Object {$editScript.RemoveChild($_)} | Out-Null

    for ($i = 0; $i -lt $MaxFixtureChannel; $i++) {
        $dimmerVal = 0
        if($i -eq $SongNumber -and $i -gt 0){
            $dimmerVal = 255
        }
        $commandText = "setfixture:$FixtureId ch:$i val:$dimmerVal // Song Select , Dimmer #$($i+1)"
        $encodedCommand = [System.Uri]::EscapeDataString($commandText)
        
        $newCommand = $QlcDocument.CreateElement("Command", $QlcConfig.Document.DocumentElement.NamespaceURI)
        $newCommand.InnerText = $encodedCommand
        $editScript.AppendChild($newCommand) | Out-Null
    }

    #Write-Output $QlcDocument
}