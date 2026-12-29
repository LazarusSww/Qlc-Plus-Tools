Remove-Module 'QLCPlus.PowerShell.Tools' -ErrorAction SilentlyContinue -Verbose

$modulePath = (Join-Path $PSScriptRoot 'src')
$testPath = (Join-Path $PSScriptRoot 'tests')
Import-Module "$modulePath\QLCPlus.PowerShell.Tools.psd1" #-Verbose

#. "$PSScriptRoot\Song List.ps1"

$qlcFilePath = 'C:\Users\sam\OneDrive\Documents\Rain\Lighting Setup\Lighting Version 1.0 (pacer) - test 2.qxw'

$QlcConfig = Import-QlcDocument -FilePath $qlcFilePath

#C:\Users\sam\source\repos\Qlc-Plus-Tools\src\QLCPlus.PowerShell.Tools\QLCPlus.PowerShell.Tools.psd1

Get-QlcFixture -QlcConfig $QlcConfig -Name 'Back Right 3'
#Get-Fixture -QlcConfig $QlcConfig -Name 'Back*'
#Get-Fixture -QlcConfig $QlcConfig -Id 24
Get-QlcFixtureGroup -QlcConfig $QlcConfig -Name 'Front*'
# Get-QlcFixtureGroup -QlcConfig $QlcConfig -Name 'Front Moving Head'
# Get-QlcFixtureGroup -QlcConfig $QlcConfig -Id 3

# Get-QlcFixtureGroup -QlcConfig $QlcConfig -FixtureId 24

Get-QlcFunction -QlcConfig $QlcConfig -FixtureId 20 -FunctionType EFX
Get-QlcFunction -QlcConfig $QlcConfig -FixtureId 20 -FunctionType RGBMatrix
Get-QlcFunction -QlcConfig $QlcConfig -FixtureId 20 -FunctionType Scene
Get-QlcFunction -QlcConfig $QlcConfig -FixtureId 39 -FunctionType Script

Get-QlcFunction -QlcConfig $QlcConfig -Name 'Loopback - Light Control - Bass Drum C1 (Scene)' -FunctionType Scene

Get-QlcFunction -QlcConfig $QlcConfig -Name 'Loopback - Light Control - Bass Drum C2 (Scene)' -FunctionType Scene

Get-QlcFunction -QlcConfig $QlcConfig -Id 256


#$songs.GetEnumerator() | ForEach-Object { Update-SongButton -QlcConfig $QlcConfig -Song $($_.Value) -SongNumber $($_.Key) }
#$songs.GetEnumerator() | ForEach-Object { Update-SongPages -QlcConfig $QlcConfig -Song $($_.Value) -SongNumber $($_.Key) -Universe 1 -FrameId 22 }
#Update-EmptyChase -QlcDocument $QlcDocument
#@(1..100) | ForEach-Object{Add-SongSelectScripts -QlcDocument $QlcDocument -SongNumber $_}
#Get-VirtualConsoleElementID -QlcDocument $QlcDocument -Name 'Muse' -ReturnFullElement

#$QlcConfig.Document.Save($qlcFilePath)

<# Get Fixture References
Function Type = EFX
    Fixture\ID

Function Type = RGBMatrix
    FixtureGroup text()

Function Type = Scene
    FixtureVal @ID

Function Type = Script
    Command text() contains setfixture

Function Type = Sequence
    @BoundScene

FixtureGroup
    Head @Fixture
#>

