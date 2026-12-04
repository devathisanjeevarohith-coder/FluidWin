# Build the native Windows ARM64 executable with the MSYS2 CLANGARM64 toolchain.
# Install: mingw-w64-clang-aarch64-clang mingw-w64-clang-aarch64-llvm-tools
# Usage: powershell -ExecutionPolicy Bypass -File compila-arm64.ps1 [-msys C:\msys64]
param([string]$msys = 'C:\msys64', [string]$output = 'FluidWin-arm64.exe')
$bin = Join-Path $msys 'clangarm64\bin'
if (-not (Test-Path "$bin\clang++.exe") -or -not (Test-Path "$bin\llvm-windres.exe")) {
    Write-Error "CLANGARM64 tools not found in ${bin}: install mingw-w64-clang-aarch64-clang and mingw-w64-clang-aarch64-llvm-tools"
    exit 1
}
$env:Path = "$bin;$env:Path"
Set-Location $PSScriptRoot
& "$bin\llvm-windres.exe" icona.rc -O coff -o icona-arm64.o
if ($LASTEXITCODE) { exit $LASTEXITCODE }
& "$bin\clang++.exe" -O2 -std=gnu++20 -Wall -DUNICODE -D_UNICODE -municode -mwindows fluidwin.cpp icona-arm64.o -o $output `
    -ld3d11 -ldxgi -ldcomp -ld3dcompiler -ld2d1 -ldwrite -ldwmapi -luser32 -lgdi32 -lshell32 -lole32 -loleaut32 -lversion `
    -lpropsys -luuid -liphlpapi -lwindowscodecs -lruntimeobject -lpowrprof -lshlwapi -lshcore -lsetupapi -lwinmm -ldxva2 -lwinhttp -lcomdlg32 -lbcrypt -static
if ($LASTEXITCODE) { exit $LASTEXITCODE }
"${output} pronto"
