<#
    Installs Kurt on Windows:

      irm https://raw.githubusercontent.com/iyikurt/kurt/main/install.ps1 | iex

    It checks what building needs, installs iyi with iyi's own installer when
    it is missing, clones the latest release of Kurt into
    %LOCALAPPDATA%\Programs\kurt, builds kurt.exe there and puts its bin\ on
    your user PATH. No administrator.

      KURT_VERSION  a tag to install, such as v0.5.0 (default: the latest)
      KURT_DIR      where the checkout goes
      KURT_REPO     where to clone from (default: github.com/iyikurt/kurt)
#>
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
try {
    [Net.ServicePointManager]::SecurityProtocol =
        [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
} catch {}

$Repo = if ($env:KURT_REPO) { $env:KURT_REPO } else { 'https://github.com/iyikurt/kurt.git' }
$Dir = if ($env:KURT_DIR) { $env:KURT_DIR } else { Join-Path $env:LOCALAPPDATA 'Programs\kurt' }

function Say([string] $Line) { Write-Host $Line }
function Die([string] $Line) {
    Write-Host "install.ps1: $Line" -ForegroundColor Red
    if (-not [Console]::IsInputRedirected) {
        Read-Host 'Press Enter to continue' | Out-Null
    }
    throw "install.ps1: $Line"
}
function Has([string] $Name) { [bool] (Get-Command $Name -CommandType Application -ErrorAction SilentlyContinue) }

if (-not (Has 'git')) { Die 'git is missing: install it from https://git-scm.com/download/win, open a new terminal and run this again' }

# iyi links programs with the Visual C++ build tools, Kurt's too.
$vswhere = Join-Path ${env:ProgramFiles(x86)} 'Microsoft Visual Studio\Installer\vswhere.exe'
$tools = (Test-Path -LiteralPath $vswhere -PathType Leaf) -and
    (@(& $vswhere -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath 2>$null).Count -gt 0)
if (-not $tools -and -not (Has 'cl.exe')) {
    Die ("the Visual C++ build tools are missing, which iyi links with. Install the Visual Studio Build Tools " +
         "(https://aka.ms/vs/17/release/vs_BuildTools.exe) with the workload 'Desktop development with C++', then run this again")
}

if (-not (Has 'iyi')) {
    $iyiBin = Join-Path $env:LOCALAPPDATA 'Programs\iyi\bin'
    if (Test-Path -LiteralPath (Join-Path $iyiBin 'iyi.exe') -PathType Leaf) {
        $env:Path += ";$iyiBin"
    } else {
        Say 'iyi is not installed; installing it with its own installer (https://iyi.dev/install/)'
        # In a process of its own: an installer that calls `exit` must not end this one.
        & powershell -NoProfile -ExecutionPolicy Bypass -Command "irm https://raw.githubusercontent.com/iyilang/iyi/master/install.ps1 | iex"
        if ($LASTEXITCODE -ne 0) { Die "iyi's installer failed (see above)" }
        $env:Path += ";$iyiBin"
    }
    if (-not (Has 'iyi')) { Die 'iyi was installed, but is not found: open a new terminal and run this again' }
}

$Version = $env:KURT_VERSION
if (-not $Version) {
    $tags = @(& git ls-remote --tags --refs $Repo 'v*' | ForEach-Object { ($_ -split 'refs/tags/')[1] })
    if ($LASTEXITCODE -ne 0 -or $tags.Count -eq 0) { Die "no release tag found in $Repo" }
    $Version = $tags | Sort-Object { [version] $_.TrimStart('v') } | Select-Object -Last 1
}

if (Test-Path -LiteralPath (Join-Path $Dir '.git')) {
    & git -C $Dir fetch -q --tags
} else {
    Say "cloning $Repo into $Dir"
    & git clone -q $Repo $Dir
}
if ($LASTEXITCODE -ne 0) { Die "git could not get $Repo into $Dir" }
& git -C $Dir checkout -q $Version
if ($LASTEXITCODE -ne 0) { Die "could not check out $Version in $Dir" }

Say "building Kurt $Version"
$windows = Join-Path $Dir 'script\windows.ps1'
& powershell -NoProfile -ExecutionPolicy Bypass -File $windows build iyi
if ($LASTEXITCODE -ne 0) { Die 'preparing SQLite failed (see above)' }
Push-Location $Dir
try {
    & iyi build cmd/kurt.iyi -o bin/kurt
    if ($LASTEXITCODE -ne 0) { Die 'iyi could not build kurt (see above)' }
} finally {
    Pop-Location
}
& powershell -NoProfile -ExecutionPolicy Bypass -File $windows install iyi
if ($LASTEXITCODE -ne 0) { Die 'putting kurt on your PATH failed (see above)' }

$kurtExe = Join-Path $Dir 'bin\kurt.exe'
& $kurtExe version
Set-Alias -Name kurt -Value $kurtExe -Scope Global -Force
Say 'kurt is ready in this terminal through the kurt alias'
Write-Host 'tip: start with "kurt new projectname"' -ForegroundColor Cyan
if (-not [Console]::IsInputRedirected) {
    Read-Host 'Press Enter to finish' | Out-Null
}
