$ErrorActionPreference = 'Stop'

if ((Get-ProcessorBits) -ne '64') {
   Throw 'This package requires a 64-bit processor!'
}

$x64URL = 'https://www.tenable.com/downloads/api/v1/public/pages/nessus-agents/downloads/30483/download?i_agree_to_tenable_license_agreement=true'
$x64Checksum = '4d557ac2046a8cfe3191d256744fa19da5517a16c19f42d0524ba1b8b3058c78'
$ARM64URL = 'https://www.tenable.com/downloads/api/v1/public/pages/nessus-agents/downloads/30484/download?i_agree_to_tenable_license_agreement=true'
$ARM64Checksum = '4d557ac2046a8cfe3191d256744fa19da5517a16c19f42d0524ba1b8b3058c78'

# Check for ARM64 processor
if ((Get-ProcessorFeatures).'ARM_V8_INSTRUCTIONS') {
   Write-Verbose 'ARM processor found.  Downloading ARM64 build.'
   # Chocolatey uses the x86 installer for ARM64 installs. See: https://github.com/chocolatey/choco/issues/1800
   $URL = $ARM64URL
   $Checksum = $ARM64Checksum
}
else {
   $URL = $x64URL
   $Checksum = $x64Checksum
}


$packageArgs = @{
   packageName   = $env:ChocolateyPackageName
   fileType      = 'MSI'
   url64bit      = $URL
   softwareName  = 'Nessus Agent*'
   checksum64    = $Checksum
   checksumType  = 'sha256' 
   silentArgs    = "/qn /norestart /l*v `"$($env:TEMP)\$($Env:chocolateyPackageName).$($env:chocolateyPackageVersion).MsiInstall.log`" "
   validExitCodes= @(0, 3010, 1641)
}

Install-ChocolateyPackage @packageArgs
