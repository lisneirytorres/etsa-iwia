# Verificación local: formato, lint, análisis de scripts de Godot y pruebas GdUnit4.
# Uso: powershell -ExecutionPolicy Bypass -File tools/check.ps1 [-SkipTests]
# Godot: variable de entorno GODOT (ruta al *_console.exe) o la ruta por defecto de abajo.
param([switch]$SkipTests)
$ErrorActionPreference = 'Continue'
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

function Find-Tool([string]$name) {
    $cmd = Get-Command $name -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    $found = Get-ChildItem "$env:APPDATA\Python\Python3*\Scripts\$name.exe" -ErrorAction SilentlyContinue |
        Select-Object -First 1
    if ($found) { return $found.FullName }
    throw "No se encontró $name. Instala gdtoolkit: py -m pip install --user `"gdtoolkit==4.*`""
}

$godot = $env:GODOT
if (-not $godot) {
    $godot = "$env:USERPROFILE\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe"
}
if (-not (Test-Path $godot)) { throw "No se encontró Godot en '$godot'. Define la variable GODOT." }

$dirs = @('src', 'debug', 'test') | Where-Object { Test-Path $_ }
$failed = @()

Write-Host '== gdformat --check' -ForegroundColor Cyan
& (Find-Tool 'gdformat') --check @dirs
if ($LASTEXITCODE -ne 0) { $failed += 'gdformat' }

Write-Host '== gdlint' -ForegroundColor Cyan
& (Find-Tool 'gdlint') @dirs
if ($LASTEXITCODE -ne 0) { $failed += 'gdlint' }

Write-Host '== Godot: importación y análisis de scripts' -ForegroundColor Cyan
$importLog = & $godot --headless --path . --import 2>&1 | Out-String
if ($importLog -match 'SCRIPT ERROR|Parse Error|Failed to load script') {
    Write-Host $importLog; $failed += 'godot-import'
}
$scripts = Get-ChildItem -Recurse -Filter *.gd -Path @('src', 'debug') -ErrorAction SilentlyContinue
foreach ($s in $scripts) {
    $res = 'res://' + $s.FullName.Substring($root.Length + 1).Replace([char]92, [char]47)
    $out = & $godot --headless --path . --check-only --script $res 2>&1 | Out-String
    if ($LASTEXITCODE -ne 0 -or $out -match 'SCRIPT ERROR|Parse Error|ERROR:') {
        Write-Host "[check-only] $res`n$out"; $failed += "check-only:$res"
    }
}

if (-not $SkipTests) {
    Write-Host '== Pruebas GdUnit4' -ForegroundColor Cyan
    & $godot --headless --path . -s res://addons/gdUnit4/bin/GdUnitCmdTool.gd `
        -a res://test --ignoreHeadlessMode -c
    if ($LASTEXITCODE -ne 0) { $failed += 'gdunit4' }
}

if ($failed.Count -gt 0) {
    Write-Host ("FALLÓ: " + ($failed -join ', ')) -ForegroundColor Red
    exit 1
}
if ($SkipTests) { Write-Host 'OK: formato, lint y scripts (pruebas omitidas).' -ForegroundColor Green }
else { Write-Host 'OK: formato, lint, scripts y pruebas en verde.' -ForegroundColor Green }
exit 0
