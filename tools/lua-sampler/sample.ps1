# Samples the running game for a while and prints who the main thread was working for.
# Play normally while it runs: a game sitting behind another window has nothing to measure.
#
#   powershell -ExecutionPolicy Bypass -File tools\lua-sampler\sample.ps1 -Seconds 180
param(
    [int]$Seconds = 180,
    [int]$SlowMs = 28,
    [int]$BadMs = 50,
    [switch]$NoWait,
    [string]$Jdk = "C:\Program Files\Eclipse Adoptium\jdk-25.0.5.8-hotspot",
    [string]$Game = "C:\Program Files (x86)\Steam\steamapps\common\ProjectZomboid"
)
$ErrorActionPreference = "Stop"
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$out = Join-Path $here "out"

$proc = Get-Process ProjectZomboid64 -ErrorAction SilentlyContinue | Select-Object -First 1
if (-not $proc) { throw "The game is not running." }

$jar = Join-Path $out "lua-sampler.jar"
if (-not (Test-Path $jar)) { & (Join-Path $here "build.ps1") -Jdk $Jdk -Game $Game | Out-Null }

# The game keeps the jar it loaded open until it exits, so it gets its own copy and a rebuild still works.
# A rebuilt sampler only takes effect in a game started after the rebuild: the class is already loaded.
$attached = Join-Path $out ("attached-" + $proc.Id + "-" + (Get-Item $jar).LastWriteTime.ToString("HHmmss") + ".jar")
if (-not (Test-Path $attached)) { Copy-Item $jar $attached }

$tsv = Join-Path $out ("luasample-" + (Get-Date -Format "yyyyMMdd-HHmmss") + ".tsv")
# key*value, not key=value: jcmd cuts a positional argument at its first '='.
& "$Jdk\bin\jcmd.exe" $proc.Id JVMTI.agent_load $attached "out*$tsv,seconds*$Seconds,slow*$SlowMs,bad*$BadMs"
if ($LASTEXITCODE -ne 0) { throw "could not attach to the game" }
Write-Output "sampling for $Seconds s -> $tsv"
if ($NoWait) { return }

$deadline = (Get-Date).AddSeconds($Seconds + 30)
while (-not (Test-Path $tsv) -and (Get-Date) -lt $deadline) { Start-Sleep -Seconds 2 }
if (-not (Test-Path $tsv)) { throw "no sample file was written" }
$report = [System.IO.Path]::ChangeExtension($tsv, ".txt")
python (Join-Path $here "report.py") $tsv | Tee-Object -FilePath $report
