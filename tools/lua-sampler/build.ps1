# Builds out\lua-sampler.jar from src\ against the game's own jar.
param(
    [string]$Jdk = "C:\Program Files\Eclipse Adoptium\jdk-25.0.5.8-hotspot",
    [string]$Game = "C:\Program Files (x86)\Steam\steamapps\common\ProjectZomboid"
)
$ErrorActionPreference = "Stop"
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$out = Join-Path $here "out"
$classes = Join-Path $out "classes"
if (Test-Path $classes) { Remove-Item -Recurse -Force $classes }
New-Item -ItemType Directory -Force $classes | Out-Null

$sources = Get-ChildItem (Join-Path $here "src") -Recurse -Filter *.java | ForEach-Object { $_.FullName }
& "$Jdk\bin\javac.exe" -nowarn -d $classes -cp (Join-Path $Game "projectzomboid.jar") $sources
if ($LASTEXITCODE -ne 0) { throw "javac failed" }

$manifest = Join-Path $out "MANIFEST.MF"
Set-Content -Path $manifest -Encoding ascii -Value "Agent-Class: pzprof.Sampler`r`nPremain-Class: pzprof.Sampler`r`n"
& "$Jdk\bin\jar.exe" --create --file (Join-Path $out "lua-sampler.jar") --manifest $manifest -C $classes .
if ($LASTEXITCODE -ne 0) { throw "jar failed" }
Write-Output "built $(Join-Path $out 'lua-sampler.jar')"
