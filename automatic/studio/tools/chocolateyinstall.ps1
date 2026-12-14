$ErrorActionPreference = 'Stop'

$packageArgs = @{
   packageName   = $env:ChocolateyPackageName
   softwareName  = 'Studio 2.0*' 
   fileType      = 'EXE'
#   url           = 'https://studio.download.bricklink.info/Studio2.0/Archive/2.26.6_1/Studio+2.0_32.exe'
   url64bit      = 'https://studio.download.bricklink.info/Studio2.0/Archive/2.26.11_1/Studio+2.0.exe'
#   checksum      = 'b6149a20dce0a482fd513da0dc23e71e1384a61050c9611dedd647ee471e4858'
   checksum64    = '5ad454a6a1149a9546bf0a19b7bfae60f9b2a872753ce078f771dd93a54596ee'
   checksumType  = 'sha256'
   silentArgs    = "/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP- /LOG=`"$($env:TEMP)\$($env:ChocolateyPackageName).$($env:chocolateyPackageVersion).Install.log`""
   validExitCodes= @(0)
}

Install-ChocolateyPackage @packageArgs

