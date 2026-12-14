# Builds the Windows zip of BioForgeSDL and smoke-tests it. Run it in the Visual Studio developer PowerShell (native/WINDOWS_CHECK.md),
# with SDL3 set up as there (native\ThirdParty\SDL3 or SDL3_DIR):
#   native\package-windows.ps1 -Data C:\path\to\Bioforge      # the folder with BIOFORGE.EXE, for the smoke run only
#   native\package-windows.ps1 -NoSmoke
# Output: native\dist\BioForge-<commit>-windows-x64.zip (native\dist is ignored by git), one folder with BioForge.exe (the BioForgeSDL product, renamed for players), SDL3.dll, the
# Swift runtime DLLs it needs (found by walking `dumpbin /dependents`), the Visual C++ runtime DLLs from the Build Tools' redist folder,
# README.txt, NOTICES.txt and licenses\. No game data. The program is built for the Windows subsystem, so no console window opens.
# Before zipping it checks the staged folder: the Windows GUI subsystem, the version information against native\VERSION, the icon, the files.
# High-Resolution Art (unless -NoArt): ONNX Runtime 1.24.4 with DirectML 1.15.4 (NuGet) and HDcube converted to ONNX, downloaded pinned and
# checked into native\dist\cache; the conversion needs -HdPython <a Python with torch, spandrel, onnx, onnxruntime> once (re/tools/convert_onnx.py).
# The smoke run then also builds a few textures on the graphics card from the unzipped folder (BIOFORGE_HD_SMOKE).
param([string]$Data = $env:BIOFORGE_DATA, [switch]$NoSmoke, [switch]$NoArt, [string]$HdPython = $env:BIOFORGE_ML_PYTHON)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$smokeLine = 'smoke: level TITLE tick 900 camera NONE frame 50e055142d28b295'
$native = $PSScriptRoot

foreach ($tool in 'swift', 'dumpbin', 'rc', 'git') {
    if (-not (Get-Command $tool -ErrorAction SilentlyContinue)) { throw "$tool not found: run this in the Visual Studio developer PowerShell (native/WINDOWS_CHECK.md)" }
}
if (-not $env:VCToolsRedistDir -or -not (Test-Path $env:VCToolsRedistDir)) {
    throw 'no Visual C++ redist folder (VCToolsRedistDir): run this in the Visual Studio developer PowerShell, and add the Build Tools component Microsoft.VisualStudio.Component.VC.Redist.14.Latest if it is missing (native/WINDOWS_CHECK.md)'
}
if (-not $NoSmoke -and -not (Test-Path (Join-Path $Data 'BIOFORGE.EXE'))) { throw "no BIOFORGE.EXE in '$Data': pass -Data <the folder with BIOFORGE.EXE>, or -NoSmoke" }
$sdlDir = if ($env:SDL3_DIR) { $env:SDL3_DIR } else { Join-Path $native 'ThirdParty\SDL3' }
$sdlBin = Join-Path $sdlDir 'lib\x64'
if (-not (Test-Path (Join-Path $sdlBin 'SDL3.dll'))) { throw "no SDL3.dll in $sdlBin (native/WINDOWS_CHECK.md, Setup step 2)" }

$cache = Join-Path $native 'dist\cache'
$art = $null
if (-not $NoArt) {
    Write-Host '== High-Resolution Art: ONNX Runtime, DirectML, HDcube'
    New-Item -ItemType Directory -Force $cache | Out-Null
    function Get-Pinned([string]$url, [string]$file, [string]$sha) {
        $path = Join-Path $cache $file
        if (-not (Test-Path $path) -or (Get-FileHash $path -Algorithm SHA256).Hash -ne $sha) {
            Write-Host "  downloading $file"
            Invoke-WebRequest -UseBasicParsing $url -OutFile $path
            if ((Get-FileHash $path -Algorithm SHA256).Hash -ne $sha) { Remove-Item $path; throw "$file doesn't match its pinned SHA-256" }
        }
        $path
    }
    function Expand-Package([string]$nupkg) {
        $dir = $nupkg -replace '\.nupkg$', ''
        if (-not (Test-Path (Join-Path $dir '[Content_Types].xml') -PathType Leaf)) {
            Remove-Item -Recurse -Force $dir -ErrorAction SilentlyContinue
            Add-Type -AssemblyName System.IO.Compression.FileSystem
            [IO.Compression.ZipFile]::ExtractToDirectory($nupkg, $dir)
        }
        $dir
    }
    $nuget = 'https://api.nuget.org/v3-flatcontainer'
    $ort = Expand-Package (Get-Pinned "$nuget/microsoft.ml.onnxruntime.directml/1.24.4/microsoft.ml.onnxruntime.directml.1.24.4.nupkg" 'microsoft.ml.onnxruntime.directml.1.24.4.nupkg' '57E9F11B73437BEF7A309496135D4C1F96B1A8E9DDBA60013FA27BFC1D788681')
    $dml = Expand-Package (Get-Pinned "$nuget/microsoft.ai.directml/1.15.4/microsoft.ai.directml.1.15.4.nupkg" 'microsoft.ai.directml.1.15.4.nupkg' '4E7CB7DDCE8CF837A7A75DC029209B520CA0101470FCDF275C1F49736A3615B9')
    $modelCommit = '3c54c279db572a22c80f341aeedf6639c39ad238'          # as build-app.sh
    $pth = Get-Pinned "https://raw.githubusercontent.com/Venomalia/HDcube/$modelCommit/v4Digital/4xHDcubeDigital-A.pth" '4xHDcubeDigital-A.pth' 'F3A0279812FFCA9995BBCE77A994231DC0144963E59B1E324B84F569E246142E'
    $license = Get-Pinned "https://raw.githubusercontent.com/Venomalia/HDcube/$modelCommit/LICENSE" 'HDcube-LICENSE.txt' 'C04EF6A59C90D51A1FFA66BC8711BA455130E4E3ACE7E68FFA4E1865C21D6136'
    $onnx = Join-Path $cache 'onnx4a\HDCube.onnx'
    if (-not (Test-Path $onnx)) {
        if (-not $HdPython) { throw 'no dist\cache\onnx4a\HDCube.onnx yet: pass -HdPython <a Python with torch, spandrel, onnx and onnxruntime> to convert the model (native/WINDOWS_CHECK.md), or -NoArt' }
        & $HdPython -I (Join-Path $native '..\re\tools\convert_onnx.py') $pth (Join-Path $cache 'onnx4a')
        if ($LASTEXITCODE -ne 0) { throw 'convert_onnx.py failed' }
    }
    $art = [ordered]@{
        'onnxruntime.dll' = Join-Path $ort 'runtimes\win-x64\native\onnxruntime.dll'
        'DirectML.dll' = Join-Path $dml 'bin\x64-win\DirectML.dll'
        'HDCube.onnx' = $onnx
        'HDcube-LICENSE.txt' = $license
    }
    foreach ($f in $art.Values) { if (-not (Test-Path $f)) { throw "missing $f" } }
}

$commit = (git -C $native rev-parse --short HEAD).Trim()
git -C $native diff --quiet HEAD -- .
if ($LASTEXITCODE -ne 0) { $commit += '-dirty' }
$name = "BioForge-$commit-windows-x64"
$dist = Join-Path $native 'dist'
$work = Join-Path $dist 'windows-work'
New-Item -ItemType Directory -Force $work | Out-Null

Write-Host '== icon and version resource'
Push-Location (Join-Path $native 'package\windows')
try { rc /nologo /fo (Join-Path $work 'BioForge.res') BioForge.rc; if ($LASTEXITCODE -ne 0) { throw 'rc failed' } }
finally { Pop-Location }

Write-Host '== swift build -c release'
Push-Location $native
try {
    swift build -c release --product BioForgeSDL -Xlinker /SUBSYSTEM:WINDOWS -Xlinker /ENTRY:mainCRTStartup -Xlinker (Join-Path $work 'BioForge.res')
    if ($LASTEXITCODE -ne 0) { throw 'swift build failed' }
    $bin = (swift build -c release --show-bin-path).Trim()
} finally { Pop-Location }
$exe = Join-Path $bin 'BioForgeSDL.exe'

Write-Host '== DLLs'
# The Visual C++ runtime comes from the redist folder (app-local), even when System32 has a copy, since a player's PC may not.
$crtDir = Get-ChildItem (Join-Path $env:VCToolsRedistDir 'x64') -Directory -Filter 'Microsoft.VC14*.CRT' | Select-Object -First 1
if (-not $crtDir) { throw "no Microsoft.VC14*.CRT folder in $env:VCToolsRedistDir\x64" }
# SDL's folder, then the Swift runtime (Swift\Runtimes\<version>\usr\bin), then the rest of PATH.
$pathDirs = @($env:Path -split ';' | Where-Object { $_ -and (Test-Path $_) })
$searchDirs = @($sdlBin) + @($pathDirs | Where-Object { $_ -match '\\Swift\\Runtimes\\' }) + @($pathDirs | Where-Object { $_ -notmatch '\\Swift\\Runtimes\\' })
function Get-Dependents([string]$file) {
    foreach ($line in (dumpbin /nologo /dependents $file)) { if ($line -match '^\s+(\S+\.dll)\s*$') { $Matches[1] } }
}
function Find-Dll([string]$dll) {
    if ($dll -match '^(vcruntime|msvcp|concrt|vccorlib)\d') {
        $p = Join-Path $crtDir.FullName $dll
        if (Test-Path $p) { return $p }
    }
    foreach ($d in $searchDirs) { $p = Join-Path $d $dll; if (Test-Path $p) { return $p } }
    return $null
}
$bundle = [ordered]@{}            # file name -> path
$missing = @()
$queue = [System.Collections.Generic.Queue[string]]::new()
$queue.Enqueue($exe)
if ($art) { $queue.Enqueue($art['onnxruntime.dll']); $queue.Enqueue($art['DirectML.dll']) }     # loaded at run time, so not among the exe's imports
while ($queue.Count -gt 0) {
    foreach ($dll in (Get-Dependents $queue.Dequeue())) {
        $key = $dll.ToLowerInvariant()
        if ($bundle.Contains($key) -or $key -match '^(api|ext)-ms-') { continue }
        $path = Find-Dll $dll
        if (-not $path) { $missing += $dll; continue }
        if ($path.StartsWith($env:SystemRoot, [StringComparison]::OrdinalIgnoreCase)) { continue }      # part of Windows (ucrtbase, kernel32, ...)
        $bundle[$key] = $path
        $queue.Enqueue($path)
    }
}
if ($missing) { throw "DLLs not found: $($missing | Sort-Object -Unique)" }
$bundle.Values | ForEach-Object { Write-Host "  $_" }

Write-Host "== $name.zip"
$stage = Join-Path $dist $name
if (Test-Path $stage) { Remove-Item -Recurse -Force $stage }
New-Item -ItemType Directory $stage | Out-Null
Copy-Item $exe (Join-Path $stage 'BioForge.exe')         # the name players look for among the DLLs
$bundle.Values | ForEach-Object { Copy-Item $_ $stage }
Copy-Item (Join-Path $native 'package\README.txt'), (Join-Path $native 'package\NOTICES.txt') $stage
Copy-Item -Recurse (Join-Path $native 'package\licenses') (Join-Path $stage 'licenses')
if ($art) {
    foreach ($f in $art.Keys) { Copy-Item $art[$f] (Join-Path $stage $f) }
    Copy-Item (Join-Path $native 'package\windows\licenses\*') (Join-Path $stage 'licenses')
}
Set-Content (Join-Path $stage 'VERSION') $commit

Write-Host '== package checks'
# What the hand check of the zip looked for and a script can see: no console window, the version information, the icon, the files.
$staged = Join-Path $stage 'BioForge.exe'
$problems = @()
if (-not ((dumpbin /nologo /headers $staged) -match 'subsystem \(Windows GUI\)')) { $problems += 'the exe is not built for the Windows subsystem (a console window would open)' }
$info = [Diagnostics.FileVersionInfo]::GetVersionInfo($staged)
$version = (Get-Content (Join-Path $native 'VERSION')).Trim() -split '\.'
if ($info.FileDescription -ne 'BioForge') { $problems += "FileDescription is '$($info.FileDescription)', not 'BioForge'" }
if ($info.ProductMajorPart -ne [int]$version[0] -or $info.ProductMinorPart -ne [int]$version[1]) { $problems += "product version $($info.ProductMajorPart).$($info.ProductMinorPart) is not native\VERSION's $($version[0]).$($version[1])" }
Add-Type -Namespace BioForgePackage -Name Res -MemberDefinition @'
[DllImport("kernel32.dll", SetLastError = true, CharSet = CharSet.Unicode)] public static extern IntPtr LoadLibraryEx(string name, IntPtr file, uint flags);
[DllImport("kernel32.dll")] public static extern IntPtr FindResource(IntPtr module, IntPtr name, IntPtr type);
[DllImport("kernel32.dll")] public static extern bool FreeLibrary(IntPtr module);
'@
$module = [BioForgePackage.Res]::LoadLibraryEx($staged, [IntPtr]::Zero, 2)        # LOAD_LIBRARY_AS_DATAFILE
if ($module -eq [IntPtr]::Zero) { $problems += 'the exe could not be opened to read its resources' }
else {
    if ([BioForgePackage.Res]::FindResource($module, [IntPtr]1, [IntPtr]14) -eq [IntPtr]::Zero) { $problems += 'no icon in the exe (RT_GROUP_ICON 1)' }
    [void][BioForgePackage.Res]::FreeLibrary($module)
}
foreach ($f in 'README.txt', 'NOTICES.txt', 'VERSION') { if (-not (Test-Path (Join-Path $stage $f))) { $problems += "$f is missing" } }
$licenses = @(Get-ChildItem (Join-Path $stage 'licenses') -Filter *.txt -ErrorAction SilentlyContinue | Where-Object Length -gt 0)
$wantLicenses = @(Get-ChildItem (Join-Path $native 'package\licenses') -Filter *.txt) + $(if ($art) { @(Get-ChildItem (Join-Path $native 'package\windows\licenses') -Filter *.txt) } else { @() })
foreach ($l in $wantLicenses) { if (-not ($licenses | Where-Object Name -eq $l.Name)) { $problems += "licenses\$($l.Name) is missing" } }
if ($art) {
    foreach ($f in $art.Keys) { if (-not (Test-Path (Join-Path $stage $f))) { $problems += "$f is missing (High-Resolution Art)" } }
    if ((Get-Item (Join-Path $stage 'HDCube.onnx')).Length -lt 60MB) { $problems += 'HDCube.onnx is too small to be the model' }
}
if ($problems) { throw "package checks failed:`n  $($problems -join "`n  ")" }
Write-Host "  Windows GUI subsystem; $($info.FileDescription) $($info.ProductVersion); icon; README.txt, NOTICES.txt, VERSION, $($licenses.Count) licenses$(if ($art) { '; ONNX Runtime, DirectML, HDCube.onnx' })"

$zip = "$stage.zip"
Compress-Archive -Path $stage -DestinationPath $zip -Force
Get-Item $zip | ForEach-Object { Write-Host "  $($_.FullName) ($([math]::Round($_.Length / 1MB, 1)) MB)" }

if ($NoSmoke) { return }
Write-Host '== smoke run of the unzipped package'
# A fresh folder, PATH cut down to Windows' own folders (so a DLL missing from the zip fails here) and a throwaway %APPDATA%.
$tmp = Join-Path ([IO.Path]::GetTempPath()) "bioforge-smoke-$([guid]::NewGuid())"
Expand-Archive $zip $tmp
New-Item -ItemType Directory (Join-Path $tmp 'AppData') | Out-Null
# The unzipped program with `$settings` set, PATH cut down to Windows' own folders and a throwaway %APPDATA%; its output and exit code.
function Invoke-Unzipped([hashtable]$settings) {
    $vars = @('Path', 'APPDATA', 'BIOFORGE_DATA', 'BIOFORGE_SDL_SMOKE', 'BIOFORGE_SDL_SHOT', 'BIOFORGE_HD_SMOKE', 'BIOFORGE_HD_MODEL', 'BIOFORGE_ORT_DIR', 'SDL_VIDEO_DRIVER', 'SDL_AUDIO_DRIVER')
    $saved = @{}; foreach ($v in $vars) { $saved[$v] = [Environment]::GetEnvironmentVariable($v); [Environment]::SetEnvironmentVariable($v, $null) }
    try {
        $env:Path = "$env:SystemRoot\System32;$env:SystemRoot"
        $env:APPDATA = Join-Path $tmp 'AppData'
        $env:BIOFORGE_DATA = $Data
        foreach ($k in $settings.Keys) { [Environment]::SetEnvironmentVariable($k, $settings[$k]) }
        # .NET's Process, not Start-Process: it waits for a Windows-subsystem program and reports its exit code reliably with redirection.
        $psi = [System.Diagnostics.ProcessStartInfo]::new((Join-Path $tmp "$name\BioForge.exe"))
        $psi.UseShellExecute = $false; $psi.RedirectStandardOutput = $true; $psi.RedirectStandardError = $true
        $psi.WorkingDirectory = $tmp
        $proc = [System.Diagnostics.Process]::Start($psi)
        $outTask = $proc.StandardOutput.ReadToEndAsync(); $errTask = $proc.StandardError.ReadToEndAsync()
        $proc.WaitForExit()
        return @{ Out = $outTask.Result.Trim(); Err = $errTask.Result; Code = $proc.ExitCode }
    } finally { foreach ($v in $vars) { [Environment]::SetEnvironmentVariable($v, $saved[$v]) } }
}
$r = Invoke-Unzipped @{ SDL_VIDEO_DRIVER = 'offscreen'; SDL_AUDIO_DRIVER = 'dummy'; BIOFORGE_SDL_SMOKE = '900'; BIOFORGE_SDL_SHOT = (Join-Path $tmp 'shot.bmp') }
Write-Host "  $($r.Out) (exit code $($r.Code))"
if ($r.Code -ne 0 -or $r.Out -ne $smokeLine) {
    if ($r.Err) { Write-Host $r.Err }
    throw "smoke run failed: expected '$smokeLine' and exit code 0 (files in $tmp)"
}
Write-Host "  shot: $tmp\shot.bmp"
if ($art) {
    # The packaged ONNX Runtime and DirectML (not System32's older copies) and the model, on this PC's graphics card.
    $hdLine = 'hd smoke: provider DirectML frames 8'
    $r = Invoke-Unzipped @{ BIOFORGE_HD_SMOKE = '8' }
    Write-Host "  $($r.Out) (exit code $($r.Code))"
    if ($r.Code -ne 0 -or $r.Out -ne $hdLine) {
        if ($r.Err) { Write-Host $r.Err }
        throw "High-Resolution Art smoke run failed: expected '$hdLine' and exit code 0 (files in $tmp)"
    }
}
Write-Host "== done: $zip"
