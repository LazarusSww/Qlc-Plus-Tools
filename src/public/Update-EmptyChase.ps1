function Update-EmptyChase{
    param(
        [hashtable]$QlcConfig
    )
    $QlcDocument = $QlcConfig.Document

    #Get Default Step Full COlor Wash Collection
    $fcw = $QlcDocument.Workspace.Engine.Function | Where-Object{$_.Name -eq 'Full Color Wash (Collection)'}
    #Create new Step
    $newStep = $QlcDocument.CreateElement("Step", $QlcConfig.Document.DocumentElement.NamespaceURI)
    $newStep.InnerText = "$($fcw.ID)"
    $newStep.SetAttribute("Number", "0")
    $newStep.SetAttribute("FadeIn", "0")
    $newStep.SetAttribute("FadeOut", "0")
    $newStep.SetAttribute("Hold", "4294967294")

    #Get Chasers without steps
    $emptyChase = $QlcDocument.Workspace.Engine.Function | Where-Object{$_.Type -eq 'Chaser' -and $null -eq $_.Step}
    foreach($c in $emptyChase){
        $c.AppendChild($newStep) | Out-Null
    }
}