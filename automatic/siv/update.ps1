import-module chocolatey-au

function global:au_GetLatest {
   $SIVmain = 'http://rh-software.com'
   $HistPage = Invoke-WebRequest -Uri "$SIVmain/index_arc.html" -UseBasicParsing

   $HTML = New-Object -Com "HTMLFile"
   try {
      $html.IHTMLDocument2_write($HistPage.rawcontent)    # if MS Office installed
   } catch {
      $html.write([Text.Encoding]::Unicode.GetBytes($HistPage))   # No MS Office
   }

   $txt = $HTML.getElementsByTagName('b') | Where-Object {$_.innertext -match '^version'} |
               Select-Object -First 1 -ExpandProperty innertext
   $Version = $txt.tostring().split()[-1]

   $URLstub = $HTML.links | Where-Object {$_.href -match '\.zip'} | Select-Object -ExpandProperty pathname -First 1

   if ($URLstub -match $Version) {
      $URL = "$SIVmain/$URLstub"
   } else {
      #$mirror = 'https://www.filecroco.com/download-system-information-viewer/download/'
      #$downpage = Invoke-WebRequest $mirror -UseBasicParsing
      #$URL = $downpage.links | Where-Object {$_.OuterHTML -match 'start_download'} | Select-Object -ExpandProperty href
      $URL = 'https://www.oldergeeks.com/downloads/download.php?id=440'
   }

   return @{ 
         Version  = $version
         URL32    = $URL
         FileType = 'zip'
   }
}


function global:au_SearchReplace {
   @{
      "legal\VERIFICATION.md" = @{
         "(^- Version\s+:).*"  = "`${1} $($Latest.Version)"
         "(^- URL\s+:).*"      = "`${1} $($Latest.URL32)"
         "(^- Checksum\s+:).*" = "`${1} $($Latest.Checksum32)"
      }
   }
}
function global:au_BeforeUpdate() { 
   Write-host "Downloading SIV $($Latest.Version) zip file."
   Get-RemoteFiles -Purge -NoSuffix -FileNameBase "siv_v$($Latest.Version)"
}

Update-Package -ChecksumFor none
