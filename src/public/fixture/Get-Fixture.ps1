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