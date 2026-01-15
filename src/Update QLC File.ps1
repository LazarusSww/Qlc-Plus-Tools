function Convert-RgbToHex{
    param(
        [byte]$R,
        [byte]$G,
        [byte]$B
    )

    Write-Output "$($R.ToString("X2"))$($G.ToString("X2"))$($B.ToString("X2"))"
}

function Get-Hue{
    param(
        [double]$p,
        [double]$q,
        [double]$t
    )
    [double]$value = $p;

    if ($t -lt 0){
        $t += 1
    }
    if ($t -gt 1){
        $t -= 1
    }

    if ($t -lt 1.0 / 6)
    {
        $value = $p + ($q - $p) * 6 * $t;
    }
    elseif ($t -lt 1.0 / 2)
    {
        $value = $q;
    }
    elseif ($t -lt 2.0 / 3)
    {
        $value = $p + ($q - $p) * (2.0 / 3 - $t) * 6;
    }

    Write-Output $value;
}

function Convert-HsvToHsl{
    param(
        [int]$H,
        [byte]$S,
        [byte]$V
    )

    [double]$modifiedS, $modifiedV, $hslS, $hslL;

    $modifiedS = $S / 100.0;
    $modifiedV = $V / 100.0;

    $hslL = $modifiedV * (1 - $modifiedS / 2);
    $hslS = if($hslL -eq 0 || $hslL -eq 1){0}else{($modifiedV - $hslL) / [Math]::Min($hslL, 1 - $hslL)};

    Write-Output @{H=$H; S = [byte][Math]::Round($hslS * 100); L = [byte][Math]::Round($hslL * 100)};
}

function Convert-HslToRgb{
    param(
        [int]$H,
        [byte]$S,
        [byte]$L
    )

            [double]$modifiedH, $modifiedS, $modifiedL, $q, $p;
            [double]$r = 1
            [double]$g = 1
            [double]$b = 1

            $modifiedH = $H / 360.0;
            $modifiedS = $S / 100.0;
            $modifiedL = $L / 100.0;

            $q = if($modifiedL -lt 0.5){$modifiedL * (1 + $modifiedS)}else{$modifiedL + $modifiedS - $modifiedL * $modifiedS};
            $p = 2 * $modifiedL - $q;

            if ($modifiedL -eq 0){  #if the lightness value is 0 it will always be black
                $r = 0;
                $g = 0;
                $b = 0;
            }
            elseif ($modifiedS -ne 0)
            {
                $r = Get-Hue -p $p -q $q -t $($modifiedH + 1.0 / 3)
                $g = Get-Hue -p $p -q $q -t $modifiedH
                $b = Get-Hue -p $p -q $q -t $($modifiedH - 1.0 / 3)
            }
            else #ensure greys are not converted to white
            {
                $r = $modifiedL;
                $g = $modifiedL;
                $b = $modifiedL;
            }

            Write-Output @{R = [byte][Math]::Round($r * 255); G = [byte][Math]::Round($g * 255); B = [byte][Math]::Round($b * 255)};
        }




function Import-Document{
    [CmdletBinding(DefaultParameterSetName='Name')]
    param(
        [Parameter(Mandatory=$true)]
        [string]$FilePath,
        [string]$ProfileRootPath = "$env:USERPROFILE\QLC+\InputProfiles",
        [switch]$NoProfiles
    )
    [xml]$QlcDocument = Get-Content $FilePath
    $namespace = $QlcDocument.DocumentElement.NamespaceURI
    $nsm = New-Object System.Xml.XmlNamespaceManager($QlcDocument.NameTable)
    $nsm.AddNamespace("qlc", $namespace)

    $Output = @{}
    $Output.Profiles = @{}
    $Output.Document = $QlcDocument
    $Output.NamespaceManager = $nsm

    if(!$NoProfiles){
        $ProfileFiles = Get-ChildItem -Path $ProfileRootPath -Filter "*.qxi" | ForEach-Object {
            $c = [xml](Get-Content $_); 
            $pNamespace = $c.DocumentElement.NamespaceURI; 
            $pNs = New-Object System.Xml.XmlNamespaceManager($c.NameTable); 
            $pNs.AddNamespace("qlc", $pNamespace); 
            $p = "$($c.InputProfile.Manufacturer) $($c.InputProfile.Model)"; 
            @{$p = @{File = $_.Name; Profile = $c; NamespaceManager = $pNs;}}
        }

        foreach($uni in $QlcDocument.Workspace.Engine.InputOutputMap.Universe){
            $Output.Profiles.Add("$($uni.ID)", $ProfileFiles."$($uni.Input.Profile)")
        }
    }

    Write-Output $Output
}

function Get-VirtualConsoleElement{
    [CmdletBinding(DefaultParameterSetName='Name')]
    param(
        [Parameter(Mandatory=$true)]
        [hashtable]$QlcConfig,
        [Parameter(ParameterSetName='Name', Mandatory=$true)]
        [string]$Name,
        [Parameter(ParameterSetName='Id', Mandatory=$true)]
        [string]$Id,
        [Parameter(Mandatory=$false)]
        [string]$ElementType
        #[switch]$ReturnFullElement
    )

    $QlcDocument = $QlcConfig.Document
    $nsm = $QlcConfig.NamespaceManager
    # $namespace = $QlcDocument.DocumentElement.NamespaceURI
    # $nsm = New-Object System.Xml.XmlNamespaceManager($QlcDocument.NameTable)
    # $nsm.AddNamespace("qlc", $namespace)
    if([string]::IsNullOrEmpty($ElementType)){
        $ElementType = '*'
    }
    else{
        $ElementType = "qlc:$ElementType"
    }

    $Nodes = $null
    switch ($PSCmdlet.ParameterSetName) {
        'Name' {
            if($Name.IndexOf('*', [StringComparison]::OrdinalIgnoreCase) -ne -1){
                $Name = $Name.Replace('*', '')
                #$Nodes = Select-Xml -Xml $QlcDocument -XPath "//$ElementType[contains(@Caption, '$Name')]"
                $Nodes = $QlcDocument.SelectNodes("//$ElementType[contains(@Caption, '$Name')]", $nsm)
            }
            else{
                #$Nodes = Select-Xml -Xml $QlcDocument -XPath "//$ElementType[@Caption='$Name']" #-Namespace $ns
                $Nodes = $QlcDocument.SelectNodes("//$ElementType[@Caption='$Name']", $nsm)
            }
        }
        'Id' {
            #$Nodes = Select-Xml -Xml $QlcDocument -XPath "//$ElementType[@ID='$Id']" -Namespace $nsm
            $Nodes = $QlcDocument.SelectNodes("//$ElementType[@ID='$Id']", $nsm)
        }
    }
    
    Write-Output $Nodes
}

function Get-EngineFunction{
    [CmdletBinding(DefaultParameterSetName='Name')]
    param(
        [Parameter(Mandatory=$true)]
        [hashtable]$QlcConfig,
        [Parameter(ParameterSetName='Name', Mandatory=$true)]
        [string]$Name,
        [Parameter(ParameterSetName='Id', Mandatory=$true)]
        [string]$Id,
        [Parameter(ParameterSetName='FixtureId', Mandatory=$true)]
        [string]$FixtureId,
        [Parameter(Mandatory=$false)]
        [ValidateSet("All", "Scene", "Collection", "Chaser", "RGBMatrix", "Sequence", "EFX", "Script", "Audio", "Show")]
        [string]$FunctionType
        #[switch]$ReturnFullElement
    )

    $QlcDocument = $QlcConfig.Document
    $nsm = $QlcConfig.NamespaceManager
    # $namespace = $QlcDocument.DocumentElement.NamespaceURI
    # $nsm = New-Object System.Xml.XmlNamespaceManager($QlcDocument.NameTable)
    # $nsm.AddNamespace("qlc", $namespace)
    if([string]::IsNullOrEmpty($FunctionType)){
        $FunctionType = 'All'
    }

    $functionTypeQuery = "//qlc:Function"
    if($FunctionType -ne 'All'){
        $functionTypeQuery = "//qlc:Function[@Type='$FunctionType']"
    }

    $Nodes = $null
    switch ($PSCmdlet.ParameterSetName) {
        'Name' {
            if($Name.IndexOf('*', [StringComparison]::OrdinalIgnoreCase) -ne -1){
                $Name = $Name.Replace('*', '')
                #$Nodes = Select-Xml -Xml $QlcDocument -XPath "//$ElementType[contains(@Caption, '$Name')]"
                $Nodes = $QlcDocument.SelectNodes("$functionTypeQuery[contains(@Name, '$Name')]", $nsm)
            }
            else{
                #$Nodes = Select-Xml -Xml $QlcDocument -XPath "//$ElementType[@Caption='$Name']" #-Namespace $ns
                $Nodes = $QlcDocument.SelectNodes("$functionTypeQuery[@Name='$Name']", $nsm)
            }
        }
        'Id' {
            #$Nodes = Select-Xml -Xml $QlcDocument -XPath "//$ElementType[@ID='$Id']" -Namespace $nsm
            $Nodes = $QlcDocument.SelectNodes("$functionTypeQuery[@ID='$Id']", $nsm)
        }
        'FixtureId'{
            $ParameterList = (Get-Command -Name $MyInvocation.MyCommand).Parameters

            $queryTypes = $ParameterList["FunctionType"].Attributes.ValidValues
            if($FunctionType -ne 'All'){
                $queryTypes = @($FunctionType)
            }

            foreach($queryType in $queryTypes){
                switch ($queryType) {
                    "EFX" {
                        $Nodes += $QlcDocument.SelectNodes("$functionTypeQuery[descendant::qlc:Fixture[descendant::qlc:ID[text()='$FixtureId']]]", $nsm)
                    }
                    "RGBMatrix"{
                        $fixtureGroups = Get-FixtureGroup -QlcConfig $QlcConfig -FixtureId $FixtureId
                        $tNodes = $null
                        foreach($fixtureGroup in $fixtureGroups){
                            $tNodes += $QlcDocument.SelectNodes("$functionTypeQuery[descendant::qlc:FixtureGroup[text()='$($fixtureGroup.ID)']]", $nsm)
                        }
                        $Nodes += $tNodes
                    }
                    "Scene" {
                        $Nodes += $QlcDocument.SelectNodes("$functionTypeQuery[descendant::qlc:FixtureVal[@ID='$FixtureId']]", $nsm)
                    }
                    "Script"{

                    }
                    "Sequence"{
                        
                    }
                }
            }
                
        }
    }
    
    Write-Output $Nodes
}

function Get-Fixture{
    [CmdletBinding(DefaultParameterSetName='Name')]
    param(
        [Parameter(Mandatory=$true)]
        [hashtable]$QlcConfig,
        [Parameter(ParameterSetName='Name', Mandatory=$true)]
        [string]$Name,
        [Parameter(ParameterSetName='Id', Mandatory=$true)]
        [string]$Id
    )

    $QlcDocument = $QlcConfig.Document
    $nsm = $QlcConfig.NamespaceManager

    $ElementType = "qlc:Fixture"

    $Nodes = $null
    switch ($PSCmdlet.ParameterSetName) {
        'Name' {
            if($Name.IndexOf('*', [StringComparison]::OrdinalIgnoreCase) -ne -1){
                $Name = $Name.Replace('*', '')
                #$Nodes = Select-Xml -Xml $QlcDocument -XPath "//$ElementType[contains(@Caption, '$Name')]"
                
                #$Nodes = $QlcDocument.SelectNodes("//$ElementType/[contains(@Caption, '$Name')]", $nsm)
                $Nodes = $QlcDocument.SelectNodes("//$ElementType[descendant::qlc:Name[contains(text(), '$Name')]]", $nsm)
                
            }
            else{
                #$Nodes = Select-Xml -Xml $QlcDocument -XPath "//$ElementType[@Caption='$Name']" #-Namespace $ns
                $Nodes = $QlcDocument.SelectNodes("//$ElementType[descendant::qlc:Name[text()='$Name']]", $nsm)
                
            }
        }
        'Id' {
            #$Nodes = Select-Xml -Xml $QlcDocument -XPath "//$ElementType[@ID='$Id']" -Namespace $nsm
            $Nodes = $QlcDocument.SelectNodes("//$ElementType[descendant::qlc:ID[text()='$Id']]", $nsm)
        }
    }
    
    Write-Output $Nodes
}

function Get-FixtureGroup{
    [CmdletBinding(DefaultParameterSetName='Name')]
    param(
        [Parameter(Mandatory=$true)]
        [hashtable]$QlcConfig,
        [Parameter(ParameterSetName='Name', Mandatory=$true)]
        [string]$Name,
        [Parameter(ParameterSetName='Id', Mandatory=$true)]
        [string]$Id,
        [Parameter(ParameterSetName='FixtureId', Mandatory=$true)]
        [string]$FixtureId
    )

    $QlcDocument = $QlcConfig.Document
    $nsm = $QlcConfig.NamespaceManager

    $ElementType = "qlc:FixtureGroup"

    $Nodes = $null
    switch ($PSCmdlet.ParameterSetName) {
        'Name' {
            if($Name.IndexOf('*', [StringComparison]::OrdinalIgnoreCase) -ne -1){
                $Name = $Name.Replace('*', '')
                #$Nodes = Select-Xml -Xml $QlcDocument -XPath "//$ElementType[contains(@Caption, '$Name')]"
                
                #$Nodes = $QlcDocument.SelectNodes("//$ElementType/[contains(@Caption, '$Name')]", $nsm)
                $Nodes = $QlcDocument.SelectNodes("//$ElementType[descendant::qlc:Name[contains(text(), '$Name')]]", $nsm)
                
            }
            else{
                #$Nodes = Select-Xml -Xml $QlcDocument -XPath "//$ElementType[@Caption='$Name']" #-Namespace $ns
                $Nodes = $QlcDocument.SelectNodes("//$ElementType[descendant::qlc:Name[text()='$Name']]", $nsm)
                
            }
        }
        'Id' {
            #$Nodes = Select-Xml -Xml $QlcDocument -XPath "//$ElementType[@ID='$Id']" -Namespace $nsm
            $Nodes = $QlcDocument.SelectNodes("//$ElementType[@ID='$Id']", $nsm)
        }
        'FixtureId'{
            $Nodes = $QlcDocument.SelectNodes("//$ElementType[descendant::qlc:Head[@Fixture='$FixtureId']]", $nsm)
        }
    }
    
    Write-Output $Nodes
}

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

    $funcId = Get-EngineFunction -QlcConfig $QlcConfig -Name "$SongNumber. $song (Chaser)" -FunctionType Chaser
    if(!$funcId){
        $funcId = @{ID="4294967295"}
    }

    $existingCuelist.Chaser = $funcId.ID
}

function Update-SongButton{
    [CmdletBinding(DefaultParameterSetName='Name')]
    param(
        [Parameter(Mandatory=$true)]
        [hashtable]$QlcConfig,
        [Parameter(ParameterSetName='Name', Mandatory=$true)]
        [string]$Song,
        [Parameter(ParameterSetName='Name', Mandatory=$true)]
        [int]$SongNumber
    )
    $nsm = $QlcConfig.NamespaceManager

    $steps = 360 / 100

    $cStep = [Math]::Round($steps * ($SongNumber - 1))

    $hsl = Convert-HsvToHsl -h $cStep -s 100 -v 100
    $rgb = Convert-HslToRgb -H $hsl.H -S $hsl.S -L $hsl.L
    $hex = Convert-RgbToHex -R $rgb.R -G $rgb.G -B $rgb.B
    $colDec = [System.Convert]::ToInt32($hex, 16)

    #Colour
    $black = 4278190080
    $buttonColor = $black + $colDec

    $FrameId = 9
    $maxPerColumn = 22

    $ParentFrame = Get-VirtualConsoleElement -QlcConfig $QlcConfig -Id $FrameId -ElementType SoloFrame
    $templateButton = $ParentFrame.SelectNodes(".//qlc:Button[contains(@Caption, '1: Riot')]", $nsm)
    #Calculte Song Position
    #<WindowState Visible="True" X="5" Y="40" Width="205" Height="35"/>
    #Column (X)
    $colCalc = [math]::Ceiling($SongNumber / $maxPerColumn) - 1
    $colX = [int]::Parse($templateButton.WindowState.X) + ([int]::Parse($templateButton.WindowState.Width) * $colCalc)
    $positionCalc = ($SongNumber - ($colCalc * $maxPerColumn) - 1)
    $rowY = [int]::Parse($templateButton.WindowState.Y) + ([int]::Parse($templateButton.WindowState.Height) * $positionCalc)

    #Get input
    #<Input Universe="3" Channel="802"/>
    $Universe = 3
    $uni = $QlcConfig.Profiles."$Universe".Profile
    $pNsm = $QlcConfig.Profiles."$Universe".NamespaceManager
    $Channel = $uni.SelectNodes("//qlc:Channel[qlc:Name='/lights/song/$SongNumber']", $pNsm)

    #Get Function
    $funcId = Get-EngineFunction -QlcConfig $QlcConfig -Name "Coll - SS$SongNumber -*" -FunctionType Collection
    if(!$funcId){
        $funcId = @{ID="4294967295"}
        # Create Song Select Collections
        $NextId = Get-NextFunctionId -QlcConfig $QlcConfig
        $templateSsFunction = Get-EngineFunction -QlcConfig $QlcConfig -Name "Coll - SS1 - Riot" -FunctionType Collection
        $newSsFunction = $templateSsFunction.Clone()
        $newSsFunction.SetAttribute("ID", "$NextId")
        $newSsFunction.SetAttribute("Name", "Coll - SS$SongNumber - $Song")
        $newSsFunction = $QlcConfig.Document.Workspace.Engine.AppendChild($newSsFunction)
        $funcId = $newSsFunction
    }
    $chaserFuncId = Get-EngineFunction -QlcConfig $QlcConfig -Name "$SongNumber. $song (Chaser)" -FunctionType Chaser
    $scriptSongSelect = Get-EngineFunction -QlcConfig $QlcConfig -Name "Script - SS$SongNumber" -FunctionType Script

    if($null -eq $chaserFuncId -and $chaserFuncId.Count -eq 0){
        #$funcId.RemoveChild($funcId.SelectSingleNode("./qlc:Step[@Number=0]", $QlcConfig.NamespaceManager))
        $templateChaser = Get-EngineFunction -QlcConfig $QlcConfig -Name "1. Riot (Chaser)" -FunctionType Chaser
        $newChaserFunction = $templateChaser.Clone()
        if($NextId){
            $newId = $NextId + 1
        }
        else{
            $newId = Get-NextFunctionId -QlcConfig $QlcConfig
        }
        
        $newChaserFunction.SetAttribute("ID", "$newId")
        $newChaserFunction.SetAttribute("Name", "$SongNumber. $song (Chaser)")
        $newChaserFunction.SelectNodes("./qlc:Step[@Number > 0]", $QlcConfig.NamespaceManager) | ForEach-Object { $newChaserFunction.RemoveChild($_) | Out-Null }

        $newChaserFunction.SelectSingleNode("./qlc:Step[@Number=0]", $QlcConfig.NamespaceManager).InnerText = "89"
        $newChaserFunction = $QlcConfig.Document.Workspace.Engine.AppendChild($newChaserFunction)
    #     <Function ID="509" Type="Chaser" Name="23. Get Lucky (Chaser)" Path="Songs">
    #     <Speed FadeIn="0" FadeOut="0" Duration="4294967294" />
    #     <Direction>Forward</Direction>
    #     <RunOrder>Loop</RunOrder>
    #     <SpeedModes FadeIn="Default" FadeOut="Default" Duration="Common" />
    #     <Step Number="0" FadeIn="0" Hold="4294967294" FadeOut="0">89</Step>
    #   </Function>
        $funcId.SelectSingleNode("./qlc:Step[@Number=0]", $QlcConfig.NamespaceManager).InnerText = $newChaserFunction.ID
    }
    else{
        $funcId.SelectSingleNode("./qlc:Step[@Number=0]", $QlcConfig.NamespaceManager).InnerText = $chaserFuncId.ID
    }
    if($null -eq $scriptSongSelect -and $scriptSongSelect.Count -eq 0){
        $funcId.RemoveChild($funcId.SelectSingleNode("./qlc:Step[@Number=1]", $QlcConfig.NamespaceManager))
    }
    else{
        try{
            $funcId.SelectSingleNode("./qlc:Step[@Number=1]", $QlcConfig.NamespaceManager).InnerText = $scriptSongSelect.ID
        }
        catch{
            $newStep = $QlcConfig.Document.CreateElement("Step")
            $newStep.SetAttribute("Number", "1")
            $newStep.InnerText = $scriptSongSelect.ID
            $newStep = $funcId.AppendChild($newStep)
        }
    }

    try{
        $existingButton = $ParentFrame.SelectNodes(".//qlc:Button[contains(@Caption, '$($SongNumber): $Song')]", $nsm)
        if($existingButton.Count -eq 1){
            $existingButton.SetAttribute("Caption", "$($SongNumber): $Song")
        }
        elseif($existingButton.Count -gt 1){
            throw
        }
        else{
            $NextId = Get-VirtualConsoleNextId -QlcConfig $QlcConfig

            $existingButton = $templateButton.Clone()
            $existingButton.SetAttribute("ID", "$NextId")
            $existingButton.SetAttribute("Caption", "$($SongNumber): $Song")
            $existingButton = $ParentFrame.AppendChild($existingButton)
        }

        $existingButton.Appearance.BackgroundColor = "$buttonColor"
        $existingButton.WindowState.X = $colX
        $existingButton.WindowState.Y = $rowY
        $existingButton.Function.ID = $funcId.ID

        if(!$Channel){
            $cleanup= @()
            $existingButton.GetElementsByTagName("Input") | ForEach-Object {$cleanup += $_}
            $cleanup | ForEach-Object {$existingButton.RemoveChild($_)} | Out-Null
        }
        else{
            if(!$existingButton.Input){
                $newInput = $templateButton.Input.Clone()
                $newInput = $existingButton.AppendChild($newInput)
            }
            $existingButton.Input.Universe = $Universe
            $existingButton.Input.Channel = $Channel.Number
        }
    }
    catch{
        $_
    }

}





#. "$PSScriptRoot\Song List.ps1"

$qlcFilePath = 'C:\Users\sam\OneDrive\Documents\Rain\Lighting Setup\Lighting Version 1.0 (pacer) - test 2.qxw'

$QlcConfig = Import-Document -FilePath $qlcFilePath

#Get-Fixture -QlcConfig $QlcConfig -Name 'Back Right 3'
#Get-Fixture -QlcConfig $QlcConfig -Name 'Back*'
#Get-Fixture -QlcConfig $QlcConfig -Id 24
# Get-FixtureGroup -QlcConfig $QlcConfig -Name 'Front*'
# Get-FixtureGroup -QlcConfig $QlcConfig -Name 'Front Moving Head'
# Get-FixtureGroup -QlcConfig $QlcConfig -Id 3
#Get-FixtureGroup -QlcConfig $QlcConfig -FixtureId 5

Get-EngineFunction -QlcConfig $QlcConfig -FixtureId 20 -FunctionType EFX
Get-EngineFunction -QlcConfig $QlcConfig -FixtureId 12 -FunctionType RGBMatrix
Get-EngineFunction -QlcConfig $QlcConfig -FixtureId 37 -FunctionType Scene



#$songs.GetEnumerator() | ForEach-Object { Update-SongButton -QlcConfig $QlcConfig -Song $($_.Value) -SongNumber $($_.Key) }
#$songs.GetEnumerator() | ForEach-Object { Update-SongPages -QlcConfig $QlcConfig -Song $($_.Value) -SongNumber $($_.Key) -Universe 1 -FrameId 22 }
#Update-EmptyChase -QlcDocument $QlcDocument
#@(1..100) | ForEach-Object{Add-SongSelectScripts -QlcDocument $QlcDocument -SongNumber $_}
#Get-VirtualConsoleElementID -QlcDocument $QlcDocument -Name 'Muse' -ReturnFullElement

#$QlcConfig.Document.Save($qlcFilePath)

<# Get Fixture References
Function Type = EFX
    Fixture\ID

Function Type = RGBMatrix
    FixtureGroup text()

Function Type = Scene
    FixtureVal @ID

Function Type = Script
    Command text() contains setfixture

Function Type = Sequence
    @BoundScene

FixtureGroup
    Head @Fixture
#>

