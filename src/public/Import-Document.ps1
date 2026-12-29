function Import-Document{
    [CmdletBinding(DefaultParameterSetName='Name')]
    param(
        [Parameter(Mandatory=$true)]
        [ValidateScript({Test-Path $_})]
        [string]$FilePath,
        [string]$ProfileRootPath = "$env:USERPROFILE\QLC+\InputProfiles",
        [switch]$NoProfiles
    )



    [xml]$QlcDocument = Get-Content $FilePath
    if($null -eq $QlcDocument){
        throw "'$FilePath' is not a valid QLC+ workspace. The file is empty."
    }
    $namespace = $QlcDocument.DocumentElement.NamespaceURI
    $nsm = New-Object System.Xml.XmlNamespaceManager($QlcDocument.NameTable)
    $nsm.AddNamespace("qlc", $namespace)

    $Output = @{}
    $Output.Profiles = @{}
    $Output.Document = $QlcDocument
    $Output.NamespaceManager = $nsm

    try{
        $null = Test-Document -Document $Output -ThrowOnFailure
    }
    catch{
        throw "'$FilePath' is not a valid QLC+ workspace. $($_.Exception.Message)"
    }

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