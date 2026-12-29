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
    $funcId = Get-Function -QlcConfig $QlcConfig -Name "Coll - SS$SongNumber -*" -FunctionType Collection
    if(!$funcId){
        $funcId = @{ID="4294967295"}
        # Create Song Select Collections
        $NextId = Get-NextFunctionId -QlcConfig $QlcConfig
        $templateSsFunction = Get-Function -QlcConfig $QlcConfig -Name "Coll - SS1 - Riot" -FunctionType Collection
        $newSsFunction = $templateSsFunction.Clone()
        $newSsFunction.SetAttribute("ID", "$NextId")
        $newSsFunction.SetAttribute("Name", "Coll - SS$SongNumber - $Song")
        $newSsFunction = $QlcConfig.Document.Workspace.Engine.AppendChild($newSsFunction)
        $funcId = $newSsFunction
    }
    $chaserFuncId = Get-Function -QlcConfig $QlcConfig -Name "$SongNumber. $song (Chaser)" -FunctionType Chaser
    $scriptSongSelect = Get-Function -QlcConfig $QlcConfig -Name "Script - SS$SongNumber" -FunctionType Script

    if($null -eq $chaserFuncId -and $chaserFuncId.Count -eq 0){
        #$funcId.RemoveChild($funcId.SelectSingleNode("./qlc:Step[@Number=0]", $QlcConfig.NamespaceManager))
        $templateChaser = Get-Function -QlcConfig $QlcConfig -Name "1. Riot (Chaser)" -FunctionType Chaser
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