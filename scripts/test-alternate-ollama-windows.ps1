[CmdletBinding()]
param([switch]$Run,[string]$Executable='D:\iaslocales\ollama\actualizado\ollama.exe')
$ErrorActionPreference='Stop'
if(-not (Test-Path -LiteralPath $Executable -PathType Leaf)){throw 'Alternate executable not found'}
$repo=Split-Path $PSScriptRoot -Parent
$diagnostic=Join-Path $PSScriptRoot 'diagnose-ollama-windows.ps1'
Write-Host '=== ALTERNATE OLLAMA RUNTIME ==='
Write-Host $Executable
Get-FileHash -LiteralPath $Executable -Algorithm SHA256 | Format-List
& $Executable --version
Write-Host 'Client version may differ from a running server; diagnostic reports actual server version.'
if(-not $Run){return}
$old=$env:OLLAMA_NOPRUNE
try{
    $env:OLLAMA_NOPRUNE='true'
    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $diagnostic -Executable $Executable -Run
    $code=$LASTEXITCODE
}finally{$env:OLLAMA_NOPRUNE=$old}
if($code -ne 0){Write-Warning 'Alternate runtime failed. Keep optional context engine disabled.'}
exit $code
