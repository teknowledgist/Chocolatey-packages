$ErrorActionPreference = 'Stop'

$URL_x86 = 'https://download.zotero.org/client/release/11.0/Zotero-11.0_win32_setup.exe'
$SHA_x86 = 'F28722C026390D98A7AD0AEC604D11A003D8D419BD24B9DD1419AA8F582194CC'
$URL_x64 = 'https://download.zotero.org/client/release/11.0/Zotero-11.0_x64_setup.exe'
$SHA_x64 = '76D3FFFA1F9442A8919B0075504F78D3E53D355E2A9CD090ABF472A533EDBA0B'
$URL_ARM64 = 'https://download.zotero.org/client/release/11.0/Zotero-11.0_arm64_setup.exe'
$SHA_ARM64 = 'A2C0A2019C5DDD9C01BE3B96527E27EE806522EB773C8BA0DD852BA5C6B53827'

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
