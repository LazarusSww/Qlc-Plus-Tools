BeforeAll {
    . $PSScriptRoot\Get-TestSetup.ps1 -ScriptRoot $PSScriptRoot -CommandPath $PSCommandPath

    $testFile = Join-Path $PSScriptRoot 'Test QLC Light File.qxw'
}


Describe 'Test-Document' {
    It 'Given the output of Import-Document for a valid QLC file, it returns true' {
        $QlcConfig = Import-QlcDocument -FilePath $testFile -NoProfiles
        InModuleScope QLCPlus.PowerShell.Tools -Parameters @{ Config = $QlcConfig } {
            $Config | Test-Document | Should -BeTrue
        }
    }

    It 'Given <Name>, it returns false' -ForEach @(
        @{ Name = 'no DOCTYPE'; Content = '<Workspace xmlns="http://www.qlcplus.org/Workspace"><Engine/><VirtualConsole/></Workspace>' }
        @{ Name = 'another QLC+ file type'; Content = '<!DOCTYPE InputProfile><InputProfile xmlns="http://www.qlcplus.org/InputProfile"/>' }
        @{ Name = 'a wrong namespace'; Content = '<!DOCTYPE Workspace><Workspace><Engine/><VirtualConsole/></Workspace>' }
        @{ Name = 'a missing section'; Content = '<!DOCTYPE Workspace><Workspace xmlns="http://www.qlcplus.org/Workspace"><Engine/></Workspace>' }
    ) {
        InModuleScope QLCPlus.PowerShell.Tools -Parameters @{ Content = $Content } {
            $xml = [xml]$Content
            $nsm = [System.Xml.XmlNamespaceManager]::new($xml.NameTable)
            $nsm.AddNamespace('qlc', 'http://www.qlcplus.org/Workspace')
            Test-Document -Document @{ Document = $xml; NamespaceManager = $nsm } | Should -BeFalse
        }
    }

    It 'Given a hashtable without a document, it returns false' {
        InModuleScope QLCPlus.PowerShell.Tools {
            Test-Document -Document @{} | Should -BeFalse
        }
    }
}
