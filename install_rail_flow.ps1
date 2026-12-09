<#
Rail Flow installer: makes Houdini load every Rail Flow HDA (Rail Flow, Rail Dust, Shadow Layer, ...) from the
folder this script sits in. Run it from the shared copy (L:\3D\RankLibray\Houdini\Rail_Flow) by double-clicking
Install_Rail_Flow.bat; restart Houdini afterwards.

What it does: writes <Documents>\houdiniXX.X\packages\rail_flow.json (RAIL_FLOW = this folder) for every Houdini
preferences folder it finds (or only the ones named in -Versions), keeping a .bak of an older file.
  -Versions 20.5 21.0   only these Houdini versions (default: all found)
  -Uninstall            removes the package again
  -Check                only reports, writes nothing
#>
param([string[]]$Versions, [switch]$Uninstall, [switch]$Check)

$root = (Split-Path -Parent $MyInvocation.MyCommand.Path).Replace("\", "/")
if (-not (Test-Path "$root/otls")) { Write-Host "No otls folder next to this script ($root): run it from the Rail_Flow folder." -ForegroundColor Red; exit 1 }

$prefs = @()
$docs = [Environment]::GetFolderPath("MyDocuments")
$prefs += Get-ChildItem $docs -Directory -Filter "houdini*" -ErrorAction SilentlyContinue | Where-Object { $_.Name -match '^houdini\d+\.\d+$' }
if ($Versions) { $prefs = $prefs | Where-Object { $v = $_.Name.Substring(7); $Versions -contains $v } }
if (-not $prefs) { Write-Host "No Houdini preferences folder found in $docs (start Houdini once, or pass -Versions)." -ForegroundColor Red; exit 1 }

$package = @"
{
    "//": "Rail Flow: written by install_rail_flow.ps1. RAIL_FLOW is the shared folder with otls/, scripts/ and assets/.",
    "env": [
        { "RAIL_FLOW": "$root" }
    ],
    "path": "`$RAIL_FLOW"
}
"@

$hdas = (Get-ChildItem "$root/otls" -Filter "*.hda").Count
Write-Host "Rail Flow folder: $root ($hdas HDA files)"
foreach ($p in $prefs) {
    $dir = Join-Path $p.FullName "packages"
    $file = Join-Path $dir "rail_flow.json"
    if ($Check) { Write-Host ("{0}: {1}" -f $p.Name, $(if (Test-Path $file) { "installed" } else { "not installed" })); continue }
    if ($Uninstall) {
        if (Test-Path $file) { [IO.File]::Delete($file); Write-Host "$($p.Name): removed" } else { Write-Host "$($p.Name): not installed" }
        continue
    }
    New-Item -ItemType Directory -Force $dir | Out-Null
    if (Test-Path $file) { Copy-Item $file "$file.bak" -Force }
    [IO.File]::WriteAllText($file, $package, (New-Object Text.UTF8Encoding($false)))
    Write-Host "$($p.Name): installed -> $file"
}
if (-not $Check -and -not $Uninstall) { Write-Host "`nDone. Restart Houdini (packages are read at start-up)." -ForegroundColor Green }

