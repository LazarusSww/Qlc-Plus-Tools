#function Get-TestSetup{
param(
    [Parameter(Mandatory=$true)]
    [string]$ScriptRoot,
    [Parameter(Mandatory=$true)]
    [string]$CommandPath
)

$rootPath = Split-Path -parent $ScriptRoot
$srcPath = (Join-Path $rootPath 'src')

Import-Module "$srcPath\QLCPlus.PowerShell.Tools.psd1" #-Verbose

# $resourceName = $CommandPath.Replace('.Tests.ps1','.ps1')
# $resourceNameLeaf = Split-Path -Path $resourceName -Leaf
# $sourceFile = Get-ChildItem -Path "$srcPath\" -Filter $resourceNameLeaf -Recurse
# if(Test-Path $sourceFile.FullName){
#     . $sourceFile.FullName
# }
# else{
#     throw "Source file $sourceFile not found."
# }
#}