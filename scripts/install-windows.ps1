# Plan-first Windows bootstrap. Installs ONLY an official verified Sokuji installer, and only when requested.
[CmdletBinding(SupportsShouldProcess=$true)]
param(
    [switch]$InstallMissing,
    [string]$SokujiTag = "v0.57.1",
    [string]$DownloadDir = (Join-Path $env:USERPROFILE "Downloads\ECOTranslate")
)
$ErrorActionPreference = "Stop"
if ($SokujiTag -notmatch '^v[0-9]+\.[0-9]+\.[0-9]+$') { throw "Etiqueta Sokuji inválida" }
$root = Join-Path $env:LOCALAPPDATA "Sokuji"
$present = Test-Path $root
if ($present) {
    $existing = @(Get-ChildItem $root -Directory -Filter "app-*" -ErrorAction SilentlyContinue |
        Where-Object { Test-Path (Join-Path $_.FullName "sokuji.exe") })
    $present = $existing.Count -gt 0
}
Write-Host "=== ECOTranslate dependencias Windows ===" -ForegroundColor Cyan
Write-Host ("Sokuji: {0}" -f $(if ($present) {"YA INSTALADO"} else {"FALTA"}))
foreach ($name in @("rustc","cargo","git","node","npm","cmake","python","winget")) {
    $cmd = Get-Command $name -ErrorAction SilentlyContinue
    Write-Host ("{0}: {1}" -f $name, $(if ($cmd) {"DETECTADO"} else {"NO DETECTADO (no requerido para ejecutar Sokuji)"}))
}
if ($present) {
    Write-Host "No se reinstala ni actualiza un Sokuji existente."
    return
}
if (-not $InstallMissing) {
    Write-Host "Modo plan: ejecuta de nuevo con -InstallMissing para descargar Sokuji, verificar su firma e instalar."
    Write-Host "Descarga oficial: https://github.com/kizuna-ai-lab/sokuji/releases"
    return
}
if (-not $PSCmdlet.ShouldProcess("Sokuji $SokujiTag", "Descargar y ejecutar instalador firmado")) { return }
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$headers = @{"User-Agent" = "ECOTranslate-Foundation-Installer"; "Accept" = "application/vnd.github+json"}
$releaseApi = "https://api.github.com/repos/kizuna-ai-lab/sokuji/releases/tags/$SokujiTag"
$release = Invoke-RestMethod -Uri $releaseApi -Headers $headers
if ($release.draft -or $release.prerelease) { throw "Release no estable: cancelado" }
$expectedName = "Sokuji-$($SokujiTag.Substring(1)).Setup.exe"
$asset = @($release.assets | Where-Object { $_.name -ceq $expectedName }) | Select-Object -First 1
if (-not $asset) { throw "No se encontró exactamente el instalador esperado ($expectedName)" }
if ($asset.browser_download_url -notmatch '^https://github\.com/kizuna-ai-lab/sokuji/releases/download/') {
    throw "URL de origen no permitida"
}
if ($asset.digest -notmatch '^sha256:[a-fA-F0-9]{64}$') {
    throw "Release sin SHA256 en API: cancelado"
}
New-Item -ItemType Directory -Force -Path $DownloadDir | Out-Null
$dest = Join-Path $DownloadDir $expectedName
Invoke-WebRequest -Uri $asset.browser_download_url -OutFile $dest -UseBasicParsing
$actual = (Get-FileHash $dest -Algorithm SHA256).Hash.ToUpperInvariant()
$wanted = ($asset.digest -replace '^sha256:','').ToUpperInvariant()
if ($actual -ne $wanted) { throw "SHA256 no coincide, cancelado. Archivo: $dest" }
$sig = Get-AuthenticodeSignature $dest
if ($sig.Status -ne "Valid" -or -not $sig.SignerCertificate) {
    throw "Firma Authenticode no validada; cancelado. Archivo: $dest"
}
Write-Host "SHA256 y firma válidos. Firmante: $($sig.SignerCertificate.Subject)" -ForegroundColor Green
$p = Start-Process -FilePath $dest -Wait -PassThru
if ($p.ExitCode -ne 0) { throw "Instalador terminó con código $($p.ExitCode)" }
Write-Host "Instalador finalizado. Seleccionar modelos dentro de Sokuji; no se instalan drivers ni modelos automáticamente."

