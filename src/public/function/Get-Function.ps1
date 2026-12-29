function Get-Function{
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
        [Parameter(ParameterSetName='SceneId', Mandatory=$true)]
        [string]$SceneId,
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

    $FunctionTypeVar = Get-Variable "FunctionType"

    $queryTypes = $FunctionTypeVar.Attributes.ValidValues | Where-Object {$_ -ne 'All'}
    if($FunctionType -ne 'All'){
        $queryTypes = @($FunctionType)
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
            foreach($queryType in $queryTypes){
                if($FunctionType -eq 'All'){
                    $functionTypeQuery = "//qlc:Function[@Type='$queryType']"
                }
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
                        #Command text() contains setfixture%3Aid
                        $Nodes += $QlcDocument.SelectNodes("$functionTypeQuery[descendant::qlc:Command[contains(text(), 'setfixture%3A$FixtureId')]]", $nsm)

                    }
                    "Sequence"{
                        #@BoundScene
                        $scenes = Get-Function -QlcConfig $QlcConfig -FixtureId $FixtureId -FunctionType Scene
                        $tNodes = $null
                        foreach($scene in $scenes){
                            $tNodes += $QlcDocument.SelectNodes("$functionTypeQuery[@BoundScene='$($scene.ID)']", $nsm)
                        }
                        $Nodes += $tNodes
                    }
                }
            }
        }
        "SceneId"{
            #"All", "Scene", "Collection", "Chaser", "RGBMatrix", "Sequence", "EFX", "Script", "Audio", "Show"
            foreach($queryType in $queryTypes){
                if($FunctionType -eq 'All'){
                    $functionTypeQuery = "//qlc:Function[@Type='$queryType']"
                }
                switch ($queryType) {
                    "Script"{
                        #Command text() contains startfunction%3A{SceneId}
                        $Nodes += $QlcDocument.SelectNodes("$functionTypeQuery[descendant::qlc:Command[contains(text(), 'startfunction%3A$SceneId')]]", $nsm)
                    }
                    "Sequence"{
                        #@BoundScene
                        $Nodes += $QlcDocument.SelectNodes("$functionTypeQuery[@BoundScene='$SceneId']", $nsm)
                    }
                    "Chaser"{
                        #Step text()='$SceneId'
                        $Nodes += $QlcDocument.SelectNodes("$functionTypeQuery[descendant::qlc:Step[text()='$SceneId']]", $nsm)
                    }
                    "Collection"{
                        #Step text()='$SceneId'
                        $Nodes += $QlcDocument.SelectNodes("$functionTypeQuery[descendant::qlc:Step[text()='$SceneId']]", $nsm)
                    }
                    "Show"{
                        #ShowFunction @ID='$SceneId'
                        $Nodes += $QlcDocument.SelectNodes("$functionTypeQuery[descendant::qlc:Track[descendant::qlc:ShowFunction[@ID='$SceneId']]]", $nsm)
                    }
                }
            }
        }
    }
    
    Write-Output $Nodes
}