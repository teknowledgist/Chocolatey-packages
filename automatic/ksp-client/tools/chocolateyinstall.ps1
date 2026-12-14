$ErrorActionPreference = 'Stop'

$BitLevel = Get-ProcessorBits

$pp = Get-PackageParameters

if (!$pp['Host']) {
   Write-Warning 'The KSP client is useless without a host!  You will have to run KeyAccess to add it later.'
} else {
   Write-Host "You have requested to use KeyServer: $($pp['Host'])" -ForegroundColor Cyan
   $HostSwitch = "-v PROP_HOSTNAME=$($pp['Host'])" 
}

$DLBase = 'https://download.sassafras.com'
$KSPdata = Invoke-RestMethod "$($DLBase)/software/release/img-manifest.json"

if (!$pp['Source']) {
   $URL = "$DLBase$($KSPdata.'ksp-client-i386.exe'.url)"
   $URL64 = "$DLBase$($KSPdata.'ksp-client-x64.exe'.url)"
   $ARM64URL = "$DLBase$($KSPdata.'ksp-client-arm64.exe'.url)"
} else {
   $DownloadServer = "https://$($pp['Source'])"
   $CondensedVersion = $env:ChocolateyPackageVersion.replace('.','')
   $URL = "$DownloadServer/ksp-client-i386-$CondensedVersion.exe"
   $URL64 = "$DownloadServer/ksp-client-x64-$CondensedVersion.exe"
   $ARM64URL = "$DownloadServer/ksp-client-arm64-$CondensedVersion.exe"
}

$InstallArgs = @{
   packageName   = $env:ChocolateyPackageName
   softwareName  = 'Sassafras Keyserver Platform Client*'
   fileType      = 'EXE'
   url           = $URL
   url64bit      = $URL64
   checksum      = $KSPdata.'ksp-client-i386.exe'.digest
   checksum64    = $KSPdata.'ksp-client-x64.exe'.digest
   checksumType  = 'sha256'
   silentArgs    = "-q -platform $BitLevel -upg $HostSwitch -v PROP_REBOOT=0 -v PROP_SHORTCUTS=0"
   validExitCodes= @(0)
}

# Check for ARM64 processor. 
if ((Get-ProcessorFeatures).'ARM_V8_INSTRUCTIONS') {
   Write-Verbose 'ARM processor found.  Installing ARM64 build.'
   # Chocolatey uses the x86 installer for ARM64 installs. See: https://github.com/chocolatey/choco/issues/1800
   $PackageArgs.url = $ARM64URL
   $PackageArgs.Checksum = $KSPdata.'ksp-client-arm64.exe'.digest
}

Install-ChocolateyPackage @InstallArgsInstall-ChocolateyPackage @InstallArgsInstall-ChocolateyPackage @InstallArgsInstall-ChocolateyPackage @InstallArgsInstall-ChocolateyPackage @InstallArgs
Install-ChocolateyPackage @InstallArgs
