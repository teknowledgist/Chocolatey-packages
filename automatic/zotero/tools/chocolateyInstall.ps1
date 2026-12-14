$ErrorActionPreference = 'Stop'

$URL_x86 = 'https://download.zotero.org/client/release/10.0.10/Zotero-10.0.10_win32_setup.exe'
$SHA_x86 = '442DB7A350ACCCC6EFBC8714343008E7D2841F9F3B0A7013FB37A0F0CEF8CFB5'
$URL_x64 = 'https://download.zotero.org/client/release/10.0.10/Zotero-10.0.10_x64_setup.exe'
$SHA_x64 = 'E26F719ABF1D6A2EECD37CD9DAD65E42430773C28A76EBE33A1B4CA0B789471E'
$URL_ARM64 = 'https://download.zotero.org/client/release/10.0.10/Zotero-10.0.10_arm64_setup.exe'
$SHA_ARM64 = '3CC94BC6C19F520EC942AB15DCFB37DE1AE2686E04192FC9DB972C7301BA58FE'

$packageArgs = @{
   packageName    = $env:chocolateyPackageName
   softwareName   = "Zotero*"
   fileType       = 'exe'
   url            = $URL_x86
   url64          = $URL_x64
   checksum       = $SHA_x86
   checksum64     = $SHA_x64
   checksumType   = 'sha256'
   silentArgs     = '/S'
   validExitCodes = @(0)
}

# Check for ARM64 processor. 
if ((Get-ProcessorFeatures).'ARM_V8_INSTRUCTIONS') {
   Write-Verbose 'ARM processor found.  Installing ARM64 build.'
   # Chocolatey uses the x86 installer for ARM64 installs. See: https://github.com/chocolatey/choco/issues/1800
   $PackageArgs.url = $URL_ARM64
   $PackageArgs.Checksum = $SHA_ARM64
}

Install-ChocolateyPackage @packageArgs
