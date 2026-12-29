BeforeAll {
    . $PSScriptRoot\Get-TestSetup.ps1 -ScriptRoot $PSScriptRoot -CommandPath $PSCommandPath

    # $rootPath = Split-Path -parent $PSScriptRoot
    # $srcPath = (Join-Path $rootPath 'src')
    # $resourceName = $PSCommandPath.Replace('.Tests.ps1','.ps1')
    # $resourceNameLeaf = Split-Path -Path $resourceName -Leaf
    # $sourceFile = Get-ChildItem -Path "$srcPath\" -Filter $resourceNameLeaf -Recurse
    # if(Test-Path $sourceFile.FullName){
    #     . $sourceFile.FullName
    # }
    # else{
    #     throw "Source file $sourceFile not found."
    # }
    
    #. $PSCommandPath.Replace('.Tests.ps1','.ps1')

    $testFile = Join-Path $PSScriptRoot 'Test QLC Light File.qxw'
}


Describe 'Import-Document' {
    It 'Given no parameters, it errors' {
        { $QlcConfig = Import-QlcDocument -FilePath "c:\nonexistentfile.qxw" } | Should -Throw
    }
    
    It 'Given a valid QLC file, it imports successfully' {
        $QlcConfig = Import-QlcDocument -FilePath $testFile
        $QlcConfig | Should -Not -Be $null
    }

    It 'Given <Name>, it errors with the reason' -ForEach @(
        @{ Name = 'an empty file'; Content = ''; Reason = 'The file is empty' }
        @{ Name = 'a file without a DOCTYPE'; Content = '<Workspace xmlns="http://www.qlcplus.org/Workspace"><Engine/><VirtualConsole/></Workspace>'; Reason = 'DOCTYPE' }
        @{ Name = 'a file without a namespace'; Content = '<!DOCTYPE Workspace><Workspace><Engine/><VirtualConsole/></Workspace>'; Reason = 'root element' }
        @{ Name = 'a file with a missing section'; Content = '<!DOCTYPE Workspace><Workspace xmlns="http://www.qlcplus.org/Workspace"><Engine/></Workspace>'; Reason = "Missing 'VirtualConsole'" }
    ) {
        $path = Join-Path $TestDrive 'invalid.qxw'
        Set-Content -Path $path -Value $Content -NoNewline
        { Import-QlcDocument -FilePath $path -NoProfiles } | Should -Throw "*not a valid QLC+ workspace*$Reason*"
    }
}