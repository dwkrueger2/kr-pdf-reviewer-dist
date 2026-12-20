#Requires -Version 5.1
[CmdletBinding()]
param(
  [string]$SourceRoot = 'C:\Repos2\kr-pdf-reviewer',
  [string]$ReleaseFolder = ''
)
$ErrorActionPreference = 'Stop'
$catalogRoot = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..')).Path
$sourceDist = (Resolve-Path -LiteralPath (Join-Path $SourceRoot 'dist')).Path
$manifestPath = Join-Path $sourceDist 'release.json'
$manifest = Get-Content -LiteralPath $manifestPath -Raw | ConvertFrom-Json
if ([string]::IsNullOrWhiteSpace($ReleaseFolder)) { $ReleaseFolder = [string]$manifest.releaseFolder }
if ($ReleaseFolder -notmatch '^[0-9]+\.[0-9]+\.[0-9]+-patch-[0-9]+$') { throw "Invalid release folder: $ReleaseFolder" }
$sourceFolder = (Resolve-Path -LiteralPath (Join-Path $sourceDist $ReleaseFolder)).Path
$targetFolder = Join-Path $catalogRoot "docs/releases/downloads/$ReleaseFolder"
New-Item -ItemType Directory -Force -Path $targetFolder | Out-Null

$items = @($manifest.artifacts | ForEach-Object { $_.file }) + @(
  'release.json', 'SHA256SUMS.txt', 'README.md', 'Installer-Guide.md', 'Review-Guide.md',
  '15_Intune_Deployment.md', '14_Licensing_And_Notices.md', 'LICENSE-KR.txt',
  'THIRD-PARTY-NOTICES.txt', 'distribution-verification.json'
) | Sort-Object -Unique
foreach ($name in $items) {
  $source = Join-Path $sourceFolder $name
  if (-not (Test-Path -LiteralPath $source -PathType Leaf)) { if ($name -eq 'distribution-verification.json') { continue }; throw "Release file is missing: $source" }
  Copy-Item -LiteralPath $source -Destination (Join-Path $targetFolder $name) -Force
}

$releaseManifest = Get-Content -LiteralPath (Join-Path $targetFolder 'release.json') -Raw | ConvertFrom-Json
foreach ($artifact in @($releaseManifest.artifacts)) {
  $path = Join-Path $targetFolder $artifact.file
  $actual = (Get-FileHash -Algorithm SHA256 -LiteralPath $path).Hash.ToLowerInvariant()
  if ($actual -ne $artifact.sha256) { throw "Copied artifact hash mismatch: $($artifact.file)" }
}
Write-Host "Synchronized $ReleaseFolder from $sourceFolder to $targetFolder."
Write-Host "The copied files are ready for review and GitHub Release attachment; no publication was performed."
