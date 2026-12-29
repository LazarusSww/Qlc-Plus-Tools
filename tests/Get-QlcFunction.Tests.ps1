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
    $QlcConfig = Import-QlcDocument -FilePath $testFile
}


Describe 'Get-Function' {
    It 'Given no parameters, it errors' {
        { Get-QlcFunction } | Should -Throw
    }
    
    It 'Given a valid QLC file, it retrieves all EFX functions with wildcard name' {
        $t = Get-QlcFunction -QlcConfig $QlcConfig -FunctionType EFX -Name '*'
        $t | Should -Not -Be $null
        foreach($function in $t){
            $function.ID | Should -Not -BeNullOrEmpty
            $function.Name | Should -Not -BeNullOrEmpty
        }
        $t.Count | Should -Be 22
    }

    It 'Given a valid QLC file, it retrieves EFX functions' {
        $t = Get-QlcFunction -QlcConfig $QlcConfig -FixtureId 20 -FunctionType EFX
        $t | Should -Not -Be $null
    }
    It 'Given a valid QLC file, it retrieves RGBMatrix functions' {
        $t = Get-QlcFunction -QlcConfig $QlcConfig -FixtureId 20 -FunctionType RGBMatrix
        $t | Should -Not -Be $null
    }  
    It 'Given a valid QLC file, it retrieves Scene functions' {
        $t = Get-QlcFunction -QlcConfig $QlcConfig -FixtureId 20 -FunctionType Scene
        $t | Should -Not -Be $null
    }
    It 'Given a valid QLC file, it retrieves Script functions' {
        $t = Get-QlcFunction -QlcConfig $QlcConfig -FixtureId 39 -FunctionType Script
        $t | Should -Not -Be $null
    }

    It 'Given a valid QLC file, it retrieves functions by Id (direct call)' {
        $t = Get-QlcFunction -QlcConfig $QlcConfig -Id 256
        $t | Should -Not -Be $null
    }

    
# Get-QlcFunction -QlcConfig $QlcConfig -FixtureId 24 -FunctionType RGBMatrix
# Get-QlcFunction -QlcConfig $QlcConfig -FixtureId 24 -FunctionType Scene
# Get-QlcFunction -QlcConfig $QlcConfig -FixtureId 39 -FunctionType Script

# Get-QlcFunction -QlcConfig $QlcConfig -Name 'Loopback - Light Control - Bass Drum C1 (Scene)' -FunctionType Scene

# Get-QlcFunction -QlcConfig $QlcConfig -Name 'Loopback - Light Control - Bass Drum C2 (Scene)' -FunctionType Scene

# Get-QlcFunction -QlcConfig $QlcConfig -Id 256
}