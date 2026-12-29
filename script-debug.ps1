#Get public and private function definition files.
$Public  = @( Get-ChildItem -Path $PSScriptRoot\Csg.PowerShell.Ad.Automation\Public\*.ps1 )#-ErrorAction SilentlyContinue )
$Private = @( Get-ChildItem -Path $PSScriptRoot\Csg.PowerShell.Ad.Automation\Private\*.ps1 )#-ErrorAction SilentlyContinue )

#Dot source the files
#Private first as we reference these in other modules
Foreach($import in $Private)
{
    Try
    {
		Write-Verbose "Importing file $($import.fullname)"
        . $import.fullname
    }
    Catch
    {
        Write-Error -Message "Failed to import function $($import.fullname): $_"
    }
}

Foreach($import in $Public)
{
    Try
    {
		Write-Verbose "Importing file $($import.fullname)"
        . $import.fullname
    }
    Catch
    {
        Write-Error -Message "Failed to import function $($import.fullname): $_"
    }
}

#Redcentric CSG Automation App Registration
#. 'C:\Users\sam.webster.CENTRIC\source\repos\CSG Security Automation\AD Automation\Modules\Csg.PowerShell.Ad.Automation\Csg.PowerShell.Ad.Automation\private\Classes.ps1'

$t = Sync-Directory -Path 'C:\Users\sam.webster.CENTRIC\source\repos\CSG Security Automation\AD Automation\Modules\Csg.PowerShell.Ad.Automation\automated-groups-test.json' -Verbose


# $Json = Get-Content -Path 'C:\Users\sam.webster.CENTRIC\source\repos\CSG Security Automation\AD Automation\Modules\Csg.PowerShell.Ad.Automation\automated-groups-test.json'
# $DsData = $Json | ConvertFrom-Json -AsHashtable

# $Properties = $DsData.Directories[0]

# $d = New-Object -TypeName RcnDirectory

# foreach ($Property in $Properties.Keys) {
#     if($Properties.$Property -is [hashtable]){
#         $typeName = ($d.GetType().DeclaredProperties | Where-Object{$_.Name -eq $Property}).PropertyType.Name
#         Write-Verbose $typeName
#         $d.$Property = New-Object -TypeName $typeName -ArgumentList $Properties.$Property
#     }
#     else{
#         $d.$Property = $Properties.$Property
#     }
# }