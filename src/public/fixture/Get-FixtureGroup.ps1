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