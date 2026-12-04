$ErrorActionPreference = 'Stop'

$toolsDir = "$(Split-Path -Parent $MyInvocation.MyCommand.Definition)"
$FolderOfPackage = Split-Path -Parent $toolsDir
$BitLevel = Get-ProcessorBits

# Remove old versions
$null = Get-ChildItem $FolderOfPackage -Filter *.exe | Remove-Item -Force

$ARM64url = 'https://github.com/praat/praat.github.io/releases/download/v7.0.03/praat7003_win-arm64.zip'
$ARM64sha = 'ad1be120271aa5235e067d82dac582a253593e1b28a5a7664645ec9186cbfb75'
$X64v1url = 'https://github.com/praat/praat.github.io/releases/download/v7.0.03/praat7003_win-x64v1.zip'
$X64v1sha = 'a8795db140d7544bbf43ee9e9f538311c0de33ad4135f69a3d8560fb78504fae'

# Check for ARM64 processor
$Features = Get-ProcessorFeatures
if ($Features.'ARM_V8_INSTRUCTIONS') {
   Write-Verbose 'ARM processor found.  Downloading ARM64 build.'
   # Chocolatey uses the x86 installer for ARM64 installs. See: https://github.com/chocolatey/choco/issues/1800
   $DLArgs = @{
      packageName         = $env:ChocolateyPackageName
      URL                 = $ARM64url
      FileFullPath        = "$toolsDir\Praat_ARM64.zip"
      Checksum            = $ARM64sha
      ChecksumType        = 'SHA256'
      GetOriginalFileName = $true
   }
   $null = Get-ChocolateyWebFile @DLArgs

   $LookFor = 'arm64'
} 
elseif ($BitLevel -eq '32') {$LookFor = 'intel32'}
elseif (-not $Features.'PF_AVX2_INSTRUCTIONS_AVAILABLE') {
   # Based on https://en.wikipedia.org/wiki/X86-64#Microarchitecture_levels
   #   missing AVX2 is a reasonable substitute for being a x86-64-v1 processor.
   Write-Verbose 'x64_v1 processor found.  Downloading X64_v1 build.'
   $DLArgs = @{
      packageName         = $env:ChocolateyPackageName
      URL64bit            = $X64v1url
      FileFullPath        = "$toolsDir\Praat_x64v1.zip"
      Checksum64          = $X64v1sha
      ChecksumType        = 'SHA256'
      GetOriginalFileName = $true
   }
   $null = Get-ChocolateyWebFile @DLArgs

   $LookFor = 'x64v1'
}
else { 
   # Almost all semi-modern systems will benefit from the v3 architecture build 
   #    See: https://en.wikipedia.org/wiki/X86-64#Microarchitecture_levels
   $LookFor = 'x64v3' 
}

$ZipFile = Get-ChildItem $toolsDir -filter "*.zip" |
               Where-Object {$_.basename -match "$LookFor`$"} | 
               Sort-Object LastWriteTime | 
               Select-Object -ExpandProperty FullName -Last 1

Get-ChocolateyUnzip -FileFullPath $ZipFile -Destination $FolderOfPackage

$Linkname = (Get-Culture).textinfo.totitlecase($env:ChocolateyPackageName) + '.lnk'
$StartPrograms = Join-Path $env:ProgramData '\Microsoft\Windows\Start Menu\Programs'
$shortcutFilePath = Join-Path $StartPrograms $Linkname
$targetPath = (Get-ChildItem $FolderOfPackage -filter "*.exe").fullname

Install-ChocolateyShortcut -shortcutFilePath $shortcutFilePath -targetPath $targetPath

$exes = Get-ChildItem $FolderOfPackage -filter *.exe |Select-Object -ExpandProperty fullname
foreach ($exe in $exes) {
   $null = New-Item "$exe.gui" -Type file -Force
}

Get-ChildItem $toolsDir -filter '*.zip' | ForEach-Object {Remove-Item $_.fullname -force}
