[CmdletBinding()]
param([switch]$NativeCpu)
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$manifest = Join-Path $root "ecotranslate-core\Cargo.toml"
if (-not (Get-Command cargo -ErrorAction SilentlyContinue)) { throw "Rust Cargo no detectado: https://rustup.rs/" }
$oldFlags = $env:RUSTFLAGS
try {
    if ($NativeCpu) { $env:RUSTFLAGS = "-C target-cpu=native" }
    & cargo test --manifest-path $manifest --release
    if ($LASTEXITCODE -ne 0) { throw "Rust tests fallaron" }
    & cargo build --manifest-path $manifest --release
    if ($LASTEXITCODE -ne 0) { throw "Rust build falló" }
} finally {
    $env:RUSTFLAGS = $oldFlags
}
Write-Host "Núcleo Rust compilado. NO conectado a la aplicación Sokuji instalada." -ForegroundColor Green

