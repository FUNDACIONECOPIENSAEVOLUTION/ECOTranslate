# Examina motores locales de IA y ofrece una estimación prudente, sin instalaciones.
[CmdletBinding()]
param([double]$ModelSizeGB = 0)
$ErrorActionPreference = "Stop"
$os=Get-CimInstance Win32_OperatingSystem
$cpu=Get-CimInstance Win32_Processor | Select-Object -First 1
$gpus=@(Get-CimInstance Win32_VideoController | Select-Object Name,DriverVersion)
$freeGB=[math]::Round($os.FreePhysicalMemory/1MB,2)
$engines=@(
    @{Name="Sokuji";Command="sokuji";LocalPath=(Join-Path $env:LOCALAPPDATA "Sokuji");Usage="ASR / traduccion / voz"},
    @{Name="Ollama";Command="ollama";LocalPath=(Join-Path $env:USERPROFILE ".ollama");Usage="LLM local; no sustituye ASR/voz"},
    @{Name="Whisper";Command="whisper";LocalPath="";Usage="Reconocimiento ASR"},
    @{Name="whisper.cpp";Command="whisper-cli";LocalPath="";Usage="ASR C++"},
    @{Name="Piper";Command="piper";LocalPath="";Usage="Sintesis de voz"},
    @{Name="llama.cpp";Command="llama-server";LocalPath="";Usage="LLM local"},
    @{Name="FFmpeg";Command="ffmpeg";LocalPath="";Usage="Audio multimedia"}
)
Write-Host "=== ECOTranslate: diagnostico de IA instaladas ===" -ForegroundColor Cyan
Write-Host ("CPU: {0}; RAM libre: {1} GB" -f $cpu.Name,$freeGB)
$gpus | Format-Table -AutoSize
$results=@()
foreach($e in $engines) {
    $cmd=Get-Command $e.Command -ErrorAction SilentlyContinue | Select-Object -First 1
    $folder=($e.LocalPath -and (Test-Path $e.LocalPath))
    $state=if($cmd){"Ejecutable detectado"}elseif($folder){"Carpeta detectada; verificar instalacion"}else{"No detectado"}
    $results+=[PSCustomObject]@{
        Motor=$e.Name
        Estado=$state
        Ubicacion=$(if($cmd){$cmd.Source}elseif($folder){$e.LocalPath}else{""})
        Uso=$e.Usage
    }
}
$results | Format-Table -AutoSize -Wrap
if(Get-Command ollama -ErrorAction SilentlyContinue){
    Write-Host "=== Ollama: modelos registrados (si el servicio responde) ==="
    try {
        & ollama list
        if($LASTEXITCODE -ne 0){Write-Host "Ollama no respondio; no se asume modelo disponible."}
    }catch {Write-Host "No se pudo leer ollama list: $($_.Exception.Message)"}
}
Write-Host "=== Compatibilidad estimada ==="
Write-Host "Un motor detectado NO significa que este funcionando ni que su licencia permita cualquier uso."
Write-Host "El Dell i7-7500U con 2 nucleos fisicos no garantiza baja latencia con modelos grandes."
if($ModelSizeGB -gt 0){
    # Heuristica orientativa, no benchmark: reserva al menos 2.5 GB y overhead de 2 GB.
    $budget=[math]::Max(0,$freeGB-2.5)
    $need=$ModelSizeGB+2
    $result=if($need -le $budget){"Candidato para prueba de RAM"}else{"RAM libre posiblemente insuficiente"}
    Write-Host ("Tamano modelo: {0} GB; memoria estimada con overhead: {1} GB; presupuesto restante: {2} GB. {3}" -f $ModelSizeGB,$need,$budget,$result)
    Write-Host "La necesidad real depende de arquitectura, KV cache, contextos, GPU, cuantizacion y otras aplicaciones."
}else{
    Write-Host "Usa -ModelSizeGB 1.0 para valorar un modelo concreto de ~1 GB (solo estimacion)."
}
Write-Host "No se ejecutaron descargas, modelos, drivers ni cambios en el sistema."