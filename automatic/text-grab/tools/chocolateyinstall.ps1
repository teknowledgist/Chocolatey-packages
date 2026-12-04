$ErrorActionPreference = 'Stop'

# This application has no 32-bit option. It does have ARM64, so with Chocolatey 
#    assigning the x86 installer for ARM64 installs (see: https://github.com/chocolatey/choco/issues/1800),
#    we have to check both.
$Features = Get-ProcessorFeatures
if ($Features.'ARM_V8_INSTRUCTIONS' -and (Get-ProcessorBits) -ne '64') {
   Throw "This application is for 64-bit processors only!"
}

$toolsDir = "$(Split-Path -parent $MyInvocation.MyCommand.Definition)"
$FolderOfPackage = Split-Path -Parent $toolsDir

# Remove previous versions
$Previous = Get-ChildItem $FolderOfPackage -filter "$env:ChocolateyPackageName*" | Where-Object { $_.PSIsContainer }
if ($Previous) {
   $Previous | ForEach-Object { Remove-Item $_.FullName -Recurse -Force }
}

$ZipFile = 'Text-Grab-x64-Self-Contained.zip'
$DownloadedZipFile = Join-Path $toolsDir $ZipFile

$DestinationFolder = Join-Path $FolderOfPackage "$($env:ChocolateyPackageName)_v$env:ChocolateyPackageVersion"

if ($Features.'ARM_V8_INSTRUCTIONS') {
   Write-Verbose 'ARM processor found.  Downloading ARM64 build.'
   $downloadArgs = @{
      packageName   = $env:ChocolateyPackageName
      URL           = 'https://github.com/TheJoeFin/Text-Grab/releases/download/v4.16.0/Text-Grab-arm64-Self-Contained.zip'
      Checksum      = 'e1f5c82135030bfe4c2e4eedfbf2747d1d45b36ea97a35bd30e53e75b6bb75f7'
      ChecksumType  = 'SHA256'
      FileFullPath  = $toolsDir
      GetOriginalFileName = $True
   }
   $DownloadedZipFile = Get-ChocolateyWebFile @downloadArgs
}

$UnZipArgs = @{
   packageName    = $env:ChocolateyPackageName
   FileFullPath   = $DownloadedZipFile
   Destination    = $DestinationFolder
}
Get-ChocolateyUnzip @UnZipArgs

Remove-Item (Join-Path $toolsDir $ZipFile) -Force 

$ShortcutArgs = @{
   ShortcutFilePath = Join-Path $env:ProgramData '\Microsoft\Windows\Start Menu\Programs\Text-Grab.lnk'
   TargetPath       = (Get-ChildItem $DestinationFolder -filter *.exe -Recurse).fullname
}
Install-ChocolateyShortcut @ShortcutArgs
