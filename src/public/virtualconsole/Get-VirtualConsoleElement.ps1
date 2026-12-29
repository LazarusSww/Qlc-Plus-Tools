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