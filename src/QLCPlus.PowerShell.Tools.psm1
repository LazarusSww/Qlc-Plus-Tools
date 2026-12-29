#Get public and private function definition files.
$Public  = @( Get-ChildItem -Path "$PSScriptRoot\Public\" -Filter '*.ps1' -Recurse )#-ErrorAction SilentlyContinue )
$Private = @( Get-ChildItem -Path "$PSScriptRoot\Private\" -Filter '*.ps1' -Recurse )#-ErrorAction SilentlyContinue )

$ClassFile = "$PSScriptRoot\Classes\Classes.ps1"
if($PSVersionTable.PSVersion -lt 7.3){
    $ClassFile = "$PSScriptRoot\Classes\Classes72.ps1"
}
if(Test-Path $ClassFile){
    $ClassFileObject = @( Get-ChildItem -Path $ClassFile )
    Write-Verbose "Importing class file $($ClassFileObject.fullname)"
    . $ClassFileObject.Fullname
}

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

Export-ModuleMember -Function $Public.Basename

# # Export Classes
# # Define the types to export with type accelerators.
# $ExportableTypes =@(
#     [RcnSyncDirectoryTypes],
#     [RcnSyncDirectoryTargetTypes],
#     [RcnSyncMissingUserActions],
#     [RcnSyncMissingGroupActions],
#     [RcnSyncNestedGroupActions],
#     [RcnSyncUpdateTypes],
#     [RcnSyncDirectorySyncCredentialTypes],
#     [RcnSyncNotificationType],
#     [RcnSyncEventNotificationType],
#     [RcnSyncNotificationSetting],
#     [RcnSyncDirectoryCredential],
#     [RcnSyncLogging],
#     [RcnSyncDirectoryExclude],
#     [RcnSyncDirectory],
#     [RcnSyncObjectConfig],
#     [RcnSyncUserSync],
#     [RcnSyncGroupsSync],
#     [RcnSyncSetting],
#     [RcnSyncConfig]
# )
# # Get the internal TypeAccelerators class to use its static methods.
# $TypeAcceleratorsClass = [psobject].Assembly.GetType(
#     'System.Management.Automation.TypeAccelerators'
# )
# # Ensure none of the types would clobber an existing type accelerator.
# # If a type accelerator with the same name exists, throw an exception.
# $ExistingTypeAccelerators = $TypeAcceleratorsClass::Get
# foreach ($Type in $ExportableTypes) {
#     if ($Type.FullName -in $ExistingTypeAccelerators.Keys) {
#         $Message = @(
#             "Unable to register type accelerator '$($Type.FullName)'"
#             'Accelerator already exists.'
#         ) -join ' - '

#         throw [System.Management.Automation.ErrorRecord]::new(
#             [System.InvalidOperationException]::new($Message),
#             'TypeAcceleratorAlreadyExists',
#             [System.Management.Automation.ErrorCategory]::InvalidOperation,
#             $Type.FullName
#         )
#     }
# }
# # Add type accelerators for every exportable type.
# foreach ($Type in $ExportableTypes) {
#     $TypeAcceleratorsClass::Add($Type.FullName, $Type)
# }
# # Remove type accelerators when the module is removed.
# $MyInvocation.MyCommand.ScriptBlock.Module.OnRemove = {
#     foreach($Type in $ExportableTypes) {
#         $TypeAcceleratorsClass::Remove($Type.FullName) | Out-Null
#     }
# }.GetNewClosure()

# #Default Config
# $Script:DefaultConfig = @{
#     MisTenantId = '849ace28-3951-4fbf-b420-bd63bc528ce9';
#     DefaultLocalSecretStore = 'AdaxesSecretStore'
#     DefaultSecretNames = @{
#         MisApplicationId = 'MisAppId'
#         MisApplicationSecret = 'MisAppSecret'
#         MisAzureTenant = 'MisTenant'
#     }
# }
