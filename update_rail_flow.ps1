<#
Rail Flow updater: brings this folder up to the latest GitHub release.
Double-click Update_Rail_Flow.bat (close Houdini first), or run:

    powershell -ExecutionPolicy Bypass -File update_rail_flow.ps1 [-Check] [-Force]

  -Check   only report the installed and latest versions, change nothing
  -Force   download and apply the latest release even if the version is the same

What it does: asks GitHub for the latest release of the repository, and when it is newer than the VERSION file
here, downloads the release zip, and copies it over this folder (new and changed files are written; nothing is
deleted, so the older HDA versions your shots use stay). The Houdini package written by Install_Rail_Flow.bat
points at this folder, so it needs no change: restart Houdini afterwards.
A folder cloned with git is updated with `git pull` instead.
#>
param([switch]$Check, [switch]$Force, [string]$Repo = "abdulkarimnoah01/Rail_Flow")

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$headers = @{ "User-Agent" = "rail-flow-updater" }

$versionFile = Join-Path $root "VERSION"
$local = "0.0.0"
if (Test-Path $versionFile) { $local = (Get-Content $versionFile -Raw).Trim().TrimStart("v") }
Write-Host "Installed: $local   ($root)"

try {
    $release = Invoke-RestMethod "https://api.github.com/repos/$Repo/releases/latest" -Headers $headers
} catch {
    Write-Host "Could not reach GitHub: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}
$latest = $release.tag_name.TrimStart("v")
Write-Host "Latest:    $latest   ($($release.html_url))"

$newer = $false
try { $newer = ([version]$latest) -gt ([version]$local) } catch { $newer = ($latest -ne $local) }
if (-not $newer -and -not $Force) { Write-Host "Already up to date." -ForegroundColor Green; exit 0 }
if ($Check) { Write-Host "An update is available. Run without -Check to install it." -ForegroundColor Yellow; exit 0 }

if (Test-Path (Join-Path $root ".git")) {
    Write-Host "This folder is a git clone: update it with 'git pull' instead." -ForegroundColor Yellow
    exit 0
}

$asset = $release.assets | Where-Object { $_.name -like "Rail_Flow-v*.zip" } | Select-Object -First 1
if (-not $asset) { Write-Host "The release has no Rail_Flow-v*.zip file." -ForegroundColor Red; exit 1 }

$work = Join-Path ([IO.Path]::GetTempPath()) ("rail_flow_update_" + [guid]::NewGuid().ToString("N").Substring(0, 8))
New-Item -ItemType Directory -Force $work | Out-Null
try {
    $zip = Join-Path $work $asset.name
    Write-Host "Downloading $($asset.name) ($([math]::Round($asset.size / 1MB, 1)) MB)..."
    Invoke-WebRequest $asset.browser_download_url -OutFile $zip -Headers $headers -UseBasicParsing
    Expand-Archive $zip -DestinationPath $work -Force
    $source = Join-Path $work "Rail_Flow"
    if (-not (Test-Path (Join-Path $source "otls"))) { throw "The downloaded zip has no Rail_Flow/otls folder." }
    $count = 0
    Get-ChildItem $source -Recurse -File | ForEach-Object {
        $relative = $_.FullName.Substring($source.Length).TrimStart("\")
        $target = Join-Path $root $relative
        New-Item -ItemType Directory -Force (Split-Path $target) | Out-Null
        Copy-Item $_.FullName $target -Force
        $count++
    }
    Write-Host "Updated $count files to $latest." -ForegroundColor Green
    if ($release.body) {
        Write-Host "`nWhat's new:"
        ($release.body -split "`n" | Select-Object -First 25) | ForEach-Object { Write-Host "  $_" }
    }
    Write-Host "`nRestart Houdini to load the new versions." -ForegroundColor Green
} finally {
    Remove-Item $work -Recurse -Force -ErrorAction SilentlyContinue
}
