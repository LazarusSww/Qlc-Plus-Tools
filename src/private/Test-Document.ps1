function Test-Document{
    <#
    .SYNOPSIS
    Performs a high level check that a document loaded by Import-Document is a QLC+ workspace (qxw).

    .DESCRIPTION
    Returns $true or $false. Use -Verbose to see why a document was rejected.
    This is not a schema validation: the contents of the workspace sections are not checked.

    .PARAMETER Document
    The hashtable built by Import-Document.

    .PARAMETER ThrowOnFailure
    Throw the reason for rejection instead of returning $false.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory=$true, ValueFromPipeline=$true)]
        [hashtable]$Document,

        [switch]$ThrowOnFailure
    )

    process{
        $xml = $Document.Document
        $nsm = $Document.NamespaceManager
        $namespace = 'http://www.qlcplus.org/Workspace'

        $reason =
            if($xml -isnot [System.Xml.XmlDocument] -or $nsm -isnot [System.Xml.XmlNamespaceManager]){
                "The hashtable must contain an XmlDocument 'Document' and an XmlNamespaceManager 'NamespaceManager'."
            }
            # QLC+ refuses to open a file without this DOCTYPE
            elseif($xml.DocumentType.Name -cne 'Workspace'){
                "Missing <!DOCTYPE Workspace> declaration."
            }
            elseif($xml.DocumentElement.LocalName -cne 'Workspace' -or $xml.DocumentElement.NamespaceURI -cne $namespace){
                "The root element must be 'Workspace' in the namespace '$namespace'."
            }
            elseif($nsm.LookupNamespace('qlc') -cne $namespace){
                "The namespace manager must map the 'qlc' prefix to '$namespace'."
            }
            else{
                foreach($section in 'Engine', 'VirtualConsole'){
                    if($null -eq $xml.SelectSingleNode("/qlc:Workspace/qlc:$section", $nsm)){
                        "Missing '$section' element."
                        break
                    }
                }
            }

        if(-not $reason){
            return $true
        }
        if($ThrowOnFailure){
            throw $reason
        }
        Write-Verbose $reason
        return $false
    }
}
