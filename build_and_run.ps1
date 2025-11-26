param(
    [string]$QtDir = "C:/Qt/6.10.0/msvc2022_64",
    [ValidateSet("Debug", "Release")]
    [string]$Config = "Debug",
    [switch]$Reconfigure,
    [switch]$SkipRun,
    [switch]$VerboseQt,
    [switch]$UseNinja          # Ninja 사용 시 더 빠른 증분 빌드
)

$ErrorActionPreference = "Stop"

$root = $PSScriptRoot
$buildDir = if ($UseNinja) { Join-Path $root "build-ninja" } else { Join-Path $root "build" }
$generator = if ($UseNinja) { "Ninja Multi-Config" } else { "Visual Studio 17 2022" }
$qtBin = Join-Path $QtDir "bin"
$windeployqt = Join-Path $qtBin "windeployqt.exe"
function Get-CMakePrefixArg {
    param([string]$Path)
    "-DCMAKE_PREFIX_PATH=$($Path.Replace('\\', '/'))"
}

function Ensure-VsInstall {
    if ($env:VCINSTALLDIR) {
        return
    }
    $vswhere = Join-Path ${env:ProgramFiles(x86)} "Microsoft Visual Studio/Installer/vswhere.exe"
    if (-not (Test-Path $vswhere)) {
        Write-Warning "VCINSTALLDIR is not set and vswhere.exe was not found. Install Visual Studio Build Tools or run from VS Developer Prompt to include MSVC runtime DLLs."
        return
    }
    $vsPath = & $vswhere -latest -products * -requires Microsoft.Component.MSBuild -property installationPath
    if ([string]::IsNullOrWhiteSpace($vsPath)) {
        Write-Warning "vswhere.exe did not return an installation path."
        return
    }
    $vcDir = Join-Path $vsPath "VC/"
    if (Test-Path $vcDir) {
        $env:VCINSTALLDIR = $vcDir
    } else {
        Write-Warning "Computed VC directory '$vcDir' does not exist."
    }
}

function Invoke-Step {
    param(
        [string]$Message,
        [scriptblock]$Action
    )
    Write-Host $Message -ForegroundColor Cyan
    & $Action
    if ($LASTEXITCODE -ne 0) {
        throw "Step failed: $Message (exit code $LASTEXITCODE)"
    }
}

if (-not (Test-Path $QtDir)) {
    throw "Qt directory '$QtDir' not found. Pass -QtDir to override."
}
if (-not (Test-Path $windeployqt)) {
    throw "windeployqt.exe was not found under '$qtBin'. Make sure Desktop Qt is installed."
}

# Ninja 사용 시 VS 개발자 환경 설정 필요
if ($UseNinja) {
    $vswhere = Join-Path ${env:ProgramFiles(x86)} "Microsoft Visual Studio/Installer/vswhere.exe"
    if (Test-Path $vswhere) {
        $vsPath = & $vswhere -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath
        if ($vsPath) {
            $vcvars = Join-Path $vsPath "VC/Auxiliary/Build/vcvars64.bat"
            if ((Test-Path $vcvars) -and -not $env:VSCMD_VER) {
                Write-Host "Setting up MSVC environment for Ninja..." -ForegroundColor Yellow
                cmd /c "`"$vcvars`" && set" | ForEach-Object {
                    if ($_ -match "^([^=]+)=(.*)$") {
                        [System.Environment]::SetEnvironmentVariable($matches[1], $matches[2], "Process")
                    }
                }
            }
        }
    }
}

if ($Reconfigure -or -not (Test-Path (Join-Path $buildDir "CMakeCache.txt"))) {
    if ($UseNinja) {
        Invoke-Step "[1/4] Configuring CMake (Ninja)..." { cmake -S $root -B $buildDir -G $generator (Get-CMakePrefixArg -Path $QtDir) }
    } else {
        Invoke-Step "[1/4] Configuring CMake..." { cmake -S $root -B $buildDir -G $generator -A x64 (Get-CMakePrefixArg -Path $QtDir) }
    }
}

Invoke-Step "[2/4] Building ($Config)..." { cmake --build $buildDir --config $Config }

# Ninja는 build 폴더 바로 아래, VS는 Config 서브폴더에 exe 생성
$exePath = if ($UseNinja) { 
    Join-Path $buildDir (Join-Path $Config "qml-study.exe") 
} else { 
    Join-Path $buildDir (Join-Path $Config "qml-study.exe") 
}
if (-not (Test-Path $exePath)) {
    throw "Executable not found at $exePath. Did the build succeed?"
}

$deployDir = Join-Path $root (Join-Path "dist" $Config)
New-Item -Path $deployDir -ItemType Directory -Force | Out-Null
$deployExe = Join-Path $deployDir "qml-study.exe"
Copy-Item $exePath $deployExe -Force

Write-Host "[3/4] Running windeployqt..." -ForegroundColor Cyan
Ensure-VsInstall
& $windeployqt --qmldir (Join-Path $root "qml") --no-translations --no-svg --compiler-runtime --force $deployExe | Out-Host
if ($LASTEXITCODE -ne 0) {
    throw "windeployqt failed with exit code $LASTEXITCODE"
}
if ($SkipRun) {
    Write-Host "SkipRun flag set. App binaries are in dist/$Config" -ForegroundColor Yellow
    return
}

Write-Host "[4/4] Launching app from dist/$Config..." -ForegroundColor Cyan
$oldQtDebug = $env:QT_DEBUG_PLUGINS
if ($VerboseQt) {
    $env:QT_DEBUG_PLUGINS = "1"
}

$process = Start-Process -FilePath $deployExe -WorkingDirectory $deployDir -WindowStyle Normal -PassThru
Start-Sleep -Seconds 1
if ($process.HasExited) {
    $exit = $process.ExitCode
    $env:QT_DEBUG_PLUGINS = $oldQtDebug
    throw "qml-study exited immediately with code $exit. Run with -VerboseQt for plugin logs."
}

try {
    if ($env:CI -eq "true") {
        Start-Sleep -Seconds 5
        if (-not $process.HasExited) {
            Stop-Process -Id $process.Id -Force
        }
    } else {
        Write-Host "App is running (PID $($process.Id)). Close the window to exit." -ForegroundColor Green
        $process.WaitForExit()
    }
} finally {
    $env:QT_DEBUG_PLUGINS = $oldQtDebug
}
