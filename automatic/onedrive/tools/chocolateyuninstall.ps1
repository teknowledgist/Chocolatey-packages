$ErrorActionPreference = 'Stop'

$toolsDir = "$(Split-Path -Parent $MyInvocation.MyCommand.Definition)"
$FolderOfPackage = Split-Path -Parent $toolsDir

# Restore the per-user install of the built-in OneDrive (if it was there)
if (Test-Path "$FolderOfPackage\RemovedKeyInfo.txt") {
   $RegPath = "$env:windir\system32\reg.exe"
   $DefUReg = "$env:SystemDrive\Users\Default\NTUSER.DAT"
   $TempKey = 'HKLM\ChocolateyOneDriveDefault'
   $KeyPath = 'HKLM:\ChocolateyOneDriveDefault\Software\Microsoft\Windows\CurrentVersion\Run'
   $RegKey = (Get-Content "$FolderOfPackage\RemovedKeyInfo.txt" | 
                  Where-Object {$_ -match '='}).split('=').trim()

   if (-not $RegKey) {
      throw 'RemovedKeyInfo.txt does not contain a valid OneDriveSetup entry.'
   }

   if (-not $RegKey[1]) {
      throw 'RemovedKeyInfo.txt contains an empty OneDriveSetup value.'
   }

   $null = Start-ChocolateyProcessAsAdmin -ExeToRun $RegPath -Statements "LOAD $TempKey `"$DefUReg`""

   try {
      Set-ItemProperty -Path $KeyPath -Name $RegKey[0] -Value $RegKey[1] -Force
   } finally {
      [gc]::collect()    # remove any memory handles to the file.
      $null = Start-ChocolateyProcessAsAdmin -ExeToRun $RegPath -Statements "UNLOAD $TempKey"
   }
   Write-Verbose 'Previous registry key restored.'
}

$packageArgs = @{
  packageName   = $env:ChocolateyPackageName
  softwareName  = 'Microsoft OneDrive*'
  fileType      = 'EXE'
  silentArgs    = '/uninstall /allusers'
  validExitCodes= @(0)
}

[array]$key = Get-UninstallRegistryKey -SoftwareName $packageArgs['softwareName']

if ($key.Count -eq 1) {
  $key | ForEach-Object { 
    $packageArgs['file'] = "$($_.UninstallString.split('/')[0])"
    Uninstall-ChocolateyPackage @packageArgs
  }
} elseif ($key.Count -eq 0) {
  Write-Warning "$env:ChocolateyPackageName has already been uninstalled by other means."
} elseif ($key.Count -gt 1) {
  Write-Warning "$($key.Count) matches found!"
  Write-Warning 'To prevent accidental data loss, no programs will be uninstalled.'
  Write-Warning 'Please alert package maintainer the following keys were matched:'
  $key | ForEach-Object {Write-Warning "- $($_.DisplayName)"}
}


