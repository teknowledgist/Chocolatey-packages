$ErrorActionPreference = 'Stop' 

$toolsDir = "$(Split-Path -Parent $MyInvocation.MyCommand.Definition)"
$FolderOfPackage = Split-Path -Parent $toolsDir

$packageArgs = @{
   packageName   = $env:chocolateyPackageName
   fileType      = 'exe'
   url           = 'https://oneclient.sfx.ms/Win/Installers/26.213.1101.0009/OneDriveSetup.exe'
   url64         = 'https://oneclient.sfx.ms/Win/Installers/26.213.1101.0009/amd64/OneDriveSetup.exe'
   checksum      = '9d174808c54d8121ecf5692fb8259e2ff6ecb80b74347de0007e10bac4eb42d4'
   checksum64    = '4e52168fb4795e968b9b588ef8e0610c86affa4d0f859887e1b868333eee8212'
   checksumType  = 'sha256'
   silentArgs    = '/allusers /silent'
   validExitCodes= @(0)
}

# Check for ARM64 processor
if ((Get-ProcessorFeatures).'ARM_V8_INSTRUCTIONS') {
   Write-Verbose 'ARM processor found.  Downloading ARM64 build.'
   # Chocolatey uses the x86 installer for ARM64 installs. See: https://github.com/chocolatey/choco/issues/1800
   $packageArgs.url = 'https://oneclient.sfx.ms/Win/Installers/26.213.1101.0009/arm64/OneDriveSetup.exe'
   $packageArgs.checksum = '1756d58b078ab887589d82d7cf043fb46d8e058df7e9ac6f1a41825d99b2785c'
}


$osInfo = Get-WmiObject Win32_OperatingSystem | Select-Object Version, ProductType, Caption, BuildNumber
Write-Verbose "Detected:  $($osInfo.Caption)"
If (([version]$osInfo.Version).Major -ne 10) {
   Write-Warning "OneDrive is not supported on $($osInfo.Caption)."
   Write-Host "To try installing OneDrive manually, use this URL to download the current version:`n" -ForegroundColor Cyan 
   Write-Host "   $($packageArgs.url)" -ForegroundColor Green
   Throw "This package cannot install OneDrive onto $($osInfo.Caption)."
}

Install-ChocolateyPackage @packageArgs 

<# This is a machine-wide install.  At least some versions of 
   the installer do not remove the per-user install command
   to run the Win10 "built-in" OneDrive installer.
   What follows should prevent that redundant action.
   Reference:  https://byteben.com/bb/installing-the-onedrive-sync-client-in-per-machine-mode-during-your-task-sequence-for-a-lightening-fast-first-logon-experience/
#> 
$RegPath = "$env:windir\system32\reg.exe"
$DefUReg = "$env:SystemDrive\Users\Default\NTUSER.DAT"
$TempKey = 'HKLM\ChocolateyOneDriveDefault'
$unlocked = $false

try { 
   [IO.File]::Open($DefUReg, 'Open', 'Write', 'None').close()
   $unlocked = $true
   Write-Debug 'Default user registry key is available.'
} catch {
   Write-Debug 'Default user registry key is in use.  Attempting to release.'
   try {
      # unsure if this will work.  Pulled from:  https://osd365.com/windows-10-sporadic-user-profile-corruption-default-ntuser-dat-locked-by-system/
      if (Test-Path -LiteralPath 'Registry::HKEY_USERS\DefaultUserTemplate') {
         $null = Start-ChocolateyProcessAsAdmin -ExeToRun $RegPath -Statements 'UNLOAD HKU\DefaultUserTemplate'
         [IO.File]::Open($DefUReg, 'Open', 'Write', 'None').close()
         $unlocked = $true
         Write-Debug 'Releasing the default user registry key was successful.'
      }
   } catch {
      Write-Debug "Releasing the default user registry key failed: $($_.Exception.Message)"
   }
}

$HiveLoaded = $false

if ($unlocked) {
   try {
      $null = Start-ChocolateyProcessAsAdmin -ExeToRun $RegPath -Statements "LOAD $TempKey `"$DefUReg`""
      $HiveLoaded = $true

      $KeyPath = ([regex]'\\').replace($TempKey,':\',1) + '\Software\Microsoft\Windows\CurrentVersion\Run'

      if (Test-Path -LiteralPath $KeyPath) {
         $ODrunValue = (Get-ItemProperty -Path $KeyPath).OneDriveSetup
         if ($ODrunValue) {
            Remove-ItemProperty -Path $KeyPath -Name 'OneDriveSetup' -Force
            $BackedUpKey = "The default user registry file was loaded and the value`r`n`r`n" +
                           "OneDriveSetup = $ODrunValue`r`n`r`n" +
                           "was removed from \Software\Microsoft\Windows\CurrentVersion\Run`r`n" +
                           "Do not alter this file or the key  will not be restored on`r`n" +
                           'uninstallation of this package.'
            $BackedUpKey | out-file -FilePath "$FolderOfPackage\RemovedKeyInfo.txt" -Force
            Write-Verbose 'Registry key information for default user install of OneDrive is backed up.'
         }
      }
   } catch {
      $Failed = $true
      Write-Debug $_.Exception.Message
   } finally {
      if ($HiveLoaded) {
         [gc]::collect()   # remove any memory handles to the file.
         $null = Start-ChocolateyProcessAsAdmin -ExeToRun $RegPath -Statements "UNLOAD $TempKey"
      }
   }
} else { $Failed = $true }

if ($Failed) {
   $note = "Removal of default per-user install of OneDrive was unsuccessful.`n" +
            "This should not affect OneDrive function but could slow`n" +
            'down the login of new users.'
   Write-Warning $note
}
