# ECOTranslate Windows inventory. Read-only; never uploads or changes computer settings.
[CmdletBinding()]
param(
    [string]$OutputDir = (Join-Path $env:USERPROFILE "ECOTranslate\reports")
)
$ErrorActionPreference = "Stop"
$tools = @("rustc", "cargo", "git", "node", "npm", "python", "cmake", "clang", "winget", "ollama", "ffmpeg")
$found = @{}
foreach ($name in $tools) {
    $cmd = Get-Command $name -ErrorAction SilentlyContinue | Select-Object -First 1
    $found[$name] = if ($cmd) { $cmd.Source } else { $null }
}
$sokujiRoot = Join-Path $env:LOCALAPPDATA "Sokuji"
$installed = @()
if (Test-Path $sokujiRoot) {
    $installed = @(Get-ChildItem $sokujiRoot -Directory -Filter "app-*" -ErrorAction SilentlyContinue | ForEach-Object {
        [PSCustomObject]@{ version = $_.Name; executable = (Test-Path (Join-Path $_.FullName "sokuji.exe")) }
    })
}
$audio = @(Get-PnpDevice -Class AudioEndpoint -ErrorAction SilentlyContinue | Where-Object {
    $_.FriendlyName -match "Realtek|VB-Audio|CABLE"
} | Select-Object Status, FriendlyName)
$driver = @(Get-PnpDevice -Class MEDIA -ErrorAction SilentlyContinue | Where-Object {
    $_.FriendlyName -match "VB-Audio"
} | Select-Object Status,FriendlyName,InstanceId)
$os = Get-CimInstance Win32_OperatingSystem
$cpu = Get-CimInstance Win32_Processor | Select-Object -First 1
$gpu = @(Get-CimInstance Win32_VideoController | Select-Object Name,DriverVersion)
$candidates = @(
    (Join-Path $env:USERPROFILE ".ollama\models"),
    (Join-Path $env:USERPROFILE ".cache\huggingface"),
    (Join-Path $env:APPDATA "sokuji"),
    (Join-Path $env:LOCALAPPDATA "Sokuji")
)
$inventory = [ordered]@{
    generated_at = (Get-Date).ToString("o")
    computer = $env:COMPUTERNAME
    cpu = $cpu.Name
    physical_cores = $cpu.NumberOfCores
    logical_processors = $cpu.NumberOfLogicalProcessors
    ram_total_gb = [math]::Round($os.TotalVisibleMemorySize / 1MB,2)
    ram_free_gb = [math]::Round($os.FreePhysicalMemory / 1MB,2)
    gpu = $gpu
    executables = $found
    sokuji = $installed
    audio_endpoints = $audio
    vb_audio_drivers = $driver
    known_model_directories = @($candidates | ForEach-Object { [PSCustomObject]@{ path=$_; exists=(Test-Path $_) } })
}
New-Item -ItemType Directory -Path $OutputDir -Force | Out-Null
$report = Join-Path $OutputDir ("doctor-windows-{0}.json" -f (Get-Date -Format "yyyyMMdd-HHmmss"))
$inventory | ConvertTo-Json -Depth 8 | Set-Content -Path $report -Encoding UTF8
Write-Host "ECOTranslate: inventario guardado localmente en $report" -ForegroundColor Green
Write-Host "Sokuji detectado: $($installed.Count -gt 0). Herramientas detectadas:"
foreach ($name in $tools) {
    Write-Host ("  {0}: {1}" -f $name, $(if($found[$name]){"SI"}else{"NO"}))
}
Write-Host "Este informe contiene datos del equipo: no subirlo a GitHub sin revisarlo."

