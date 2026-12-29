$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot

$OutDir = [IO.Path]::GetFullPath([IO.Path]::Combine($PSScriptRoot, '..'))
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null

$exe = Join-Path $OutDir 'winlib32sc.exe'

dart compile exe bin/screenshot.dart -o $exe

if ($LASTEXITCODE -ne 0) { 
    throw 'Erro ao compilar'
}

# GUI sem janela
$bytes = [IO.File]::ReadAllBytes($exe)
$pe = [BitConverter]::ToInt32($bytes, 0x3C)
$bytes[$pe + 0x5C] = 2
$bytes[$pe + 0x5D] = 0
[IO.File]::WriteAllBytes($exe, $bytes)

Write-Host "Generated: $exe"