<#
.SYNOPSIS
  One-step build for Thrasher: Skate and Destroy (PSXRecomp).

.EXAMPLE
  .\scripts\build.ps1 -Disc "C:\Games\Thrasher - Skate and Destroy (USA).cue"

.NOTES
  Needs Git (with Git Bash), Python 3, and the retcomm toolchain
  (https://github.com/RetroPortingToolKit/RetroPorting-Toolchains/releases/latest)
  unzipped to C:\retcomm-toolchain, or pass -Toolchain.
  Your disc is only read to generate code on your own PC. Nothing is uploaded.
#>
param(
    [Parameter(Mandatory = $true)]
    [string]$Disc,
    [string]$Toolchain = "C:\retcomm-toolchain",
    [string]$BuildDir = "build-release",
    [switch]$SkipEmitters,
    [switch]$SkipGenerate
)

$ErrorActionPreference = "Stop"
$root = Split-Path $PSScriptRoot -Parent
Set-Location $root

function Step($msg) { Write-Host ""; Write-Host "==> $msg" -ForegroundColor Cyan }
function Fail($msg) { Write-Host ""; Write-Host "ERROR: $msg" -ForegroundColor Red; exit 1 }
function Run($label) {
    if ($LASTEXITCODE -ne 0) { Fail "$label failed (exit code $LASTEXITCODE). See the output above." }
}

# ---- 1. Check inputs -------------------------------------------------------
Step "Checking prerequisites"

if (-not (Test-Path -LiteralPath $Disc)) { Fail "Disc image not found: $Disc" }
$Disc = (Resolve-Path -LiteralPath $Disc).Path
if ($Disc -notmatch '\.cue$') {
    Write-Warning "The disc should be a .cue file (with its .bin). Do not convert it to a 2048-byte .iso: the game's FMVs and audio need the raw sectors."
}

if (-not (Get-Command git -ErrorAction SilentlyContinue))    { Fail "Git not found. Install it: winget install Git.Git" }
if (-not (Get-Command python -ErrorAction SilentlyContinue)) { Fail "Python not found. Install it: winget install Python.Python.3.12" }

if (-not (Test-Path -LiteralPath (Join-Path $Toolchain "bin"))) {
    Fail "Toolchain not found at '$Toolchain'. Download cmake-clang-v1-windows-x64.zip from https://github.com/RetroPortingToolKit/RetroPorting-Toolchains/releases/latest , unzip it there, or pass -Toolchain <folder>."
}
$env:PSXRECOMP_TOOLCHAIN_DIR = $Toolchain
$env:Path = (Join-Path $Toolchain "bin") + ";" + $env:Path

# bash is needed for the emitter script. Use Git Bash explicitly: plain "bash"
# can resolve to WSL's bash.exe in System32, which fails without a Linux distro.
$gitBashExe = $null
$gitCmd = Get-Command git -ErrorAction SilentlyContinue
if ($gitCmd) {
    $gitRoot = Split-Path (Split-Path $gitCmd.Source -Parent) -Parent
    foreach ($c in @((Join-Path $gitRoot "bin\bash.exe"), "C:\Program Files\Git\bin\bash.exe", "C:\Program Files (x86)\Git\bin\bash.exe")) {
        if (Test-Path $c) { $gitBashExe = $c; break }
    }
}
if (-not $gitBashExe) { Fail "Git Bash not found. Install Git for Windows: winget install Git.Git" }
$env:Path = (Split-Path $gitBashExe -Parent) + ";" + $env:Path

# ---- 2. Submodules ---------------------------------------------------------
Step "Making sure submodules are present"
if (-not (Test-Path "psxrecomp\psxrecomp_cli.py")) {
    git submodule update --init --recursive
    Run "git submodule update"
}
if (-not (Test-Path "psxrecomp\psxrecomp_cli.py")) { Fail "psxrecomp submodule is missing. Clone with: git clone --recurse-submodules <repo-url>" }

# ---- 3. Config sanity ------------------------------------------------------
if ((Get-Content game.toml -Raw) -match '(?m)^\s*overlay_cache\s*=\s*true') {
    Write-Warning "game.toml has overlay_cache = true. This breaks FMVs on later runs. Set it to false."
}

# ---- 4. Emitters, generate, build -----------------------------------------
if (-not $SkipEmitters) {
    Step "Building emitters"
    & $gitBashExe psxrecomp/tools/ci/build_emitters.sh
    Run "build_emitters"
}

if (-not $SkipGenerate) {
    Step "Generating C from your disc (this takes a while)"
    python psxrecomp\psxrecomp_cli.py generate --config game.toml --project-root . --disc $Disc
    Run "generate"
}

Step "Building the game (the first build takes a long time)"
python psxrecomp\psxrecomp_cli.py rebuild --config game.toml --project-root . --build-dir $BuildDir --no-pgo
Run "rebuild"

# ---- 5. Done ---------------------------------------------------------------
$exe = Join-Path $root "$BuildDir\Thrasher.exe"
Write-Host ""
if (Test-Path $exe) {
    Write-Host "Build complete: $exe" -ForegroundColor Green
    Write-Host "Run it, and on first launch pick your .cue file in the launcher."
} else {
    Write-Warning "Build finished but $exe was not found. Check $BuildDir for the executable."
}
