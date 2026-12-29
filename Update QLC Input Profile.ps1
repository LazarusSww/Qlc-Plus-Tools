
$profileFilePath = 'C:\Users\sam\QLC+\InputProfiles\Rain-ShowControlLoopback.qxi'

[xml]$profileDocument = Get-Content $profileFilePath

Get-ProfileChannelId -QlcProfileDocument $profileDocument -Name 'Song Select 3'

#Update-EmptyChase -QlcProfileDocument $QlcProfileDocument

#@(25..100) | ForEach-Object{Add-InputChannel -QlcProfileDocument $profileDocument -NamePrefix "Song Select" -Number $_}


#$profileDocument.Save($profileFilePath)