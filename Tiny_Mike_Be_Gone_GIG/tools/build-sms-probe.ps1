param([Parameter(Mandatory=$true)][string]$WolvenKitCli)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$cli = (Resolve-Path -LiteralPath $WolvenKitCli).Path
$work = Join-Path ([System.IO.Path]::GetTempPath()) ("m1-tmg-" + [guid]::NewGuid().ToString("N"))
$out = Join-Path $root 'dist'
try {
  $archiveRoot = Join-Path $work 'TinyMikeGigSMS'
  $install = Join-Path $work 'install'
  $modDir = Join-Path $install 'archive/pc/mod'
  New-Item -ItemType Directory -Force -Path $archiveRoot,$modDir | Out-Null
  $raw = Join-Path $root 'sms/source/raw'
  foreach ($f in Get-ChildItem -LiteralPath $raw -Recurse -File -Filter '*.json') {
    $relative = $f.FullName.Substring($raw.Length).TrimStart('\','/')
    $target = Join-Path $archiveRoot ($relative -replace '\.json$','')
    $parent = Split-Path -Parent $target
    New-Item -ItemType Directory -Force -Path $parent | Out-Null
    & $cli convert deserialize $f.FullName -o $parent
    if ($LASTEXITCODE -ne 0 -or !(Test-Path -LiteralPath $target -PathType Leaf) -or (Get-Item -LiteralPath $target).Length -eq 0) { throw "Conversion failed: $relative" }
  }
  & $cli pack $archiveRoot -o $modDir
  $archive = Join-Path $modDir 'TinyMikeGigSMS.archive'
  if ($LASTEXITCODE -ne 0 -or !(Test-Path -LiteralPath $archive -PathType Leaf) -or (Get-Item -LiteralPath $archive).Length -eq 0) { throw 'Archive packing failed' }
  Copy-Item (Join-Path $root 'sms/source/resources/TinyMikeGigSMS.archive.xl') $modDir
  Copy-Item (Join-Path $root 'sms/dev/bin') -Destination $install -Recurse
  New-Item -ItemType Directory -Force -Path $out | Out-Null
  $zip = Join-Path $out 'TinyMikeGigSMS-dev.zip'
  Compress-Archive -Path (Join-Path $install '*') -DestinationPath $zip -Force
  Write-Host "Development package: $zip"
} finally {
  if (Test-Path -LiteralPath $work) { Remove-Item -LiteralPath $work -Recurse -Force }
}
