[CmdletBinding()]
param([string]$AiRoot = 'D:\iaslocales',[switch]$ProbeOllama)
$ErrorActionPreference = 'Stop'
Write-Host '=== LOCAL AI FILES ==='
if(Test-Path -LiteralPath $AiRoot -PathType Container){
    Get-ChildItem -LiteralPath $AiRoot -Recurse -File -ErrorAction SilentlyContinue |
        Where-Object { $_.Extension -in @('.gguf','.safetensors','.onnx') -or $_.Name -in @('LM Studio.exe','lms.exe','ollama.exe','ffmpeg.exe','whisper-cli.exe','piper.exe') } |
        Select-Object Name, @{N='GiB';E={[math]::Round($_.Length/1GB,3)}}, FullName |
        Format-Table -AutoSize -Wrap
}
Write-Host '=== OLLAMA LOCAL SERVICE ==='
if($ProbeOllama){
    try {
        $v=Invoke-RestMethod -Uri 'http://127.0.0.1:11434/api/version' -TimeoutSec 3
        $v | ConvertTo-Json
        $tags=Invoke-RestMethod -Uri 'http://127.0.0.1:11434/api/tags' -TimeoutSec 5
        $tags.models | Select-Object name,digest,size | Format-Table -AutoSize
    } catch { Write-Warning 'Local Ollama API unavailable. No server was started.' }
}
Write-Host '=== DUPLICATE MANIFEST CHECK ==='
$a=Join-Path $env:OLLAMA_MODELS 'manifests\registry.ollama.ai\library\mistral\latest' -ErrorAction SilentlyContinue
$b=Join-Path $AiRoot 'ollama\models\manifests\registry.ollama.ai\library\mistral\latest'
if($a -and (Test-Path -LiteralPath $a -PathType Leaf) -and (Test-Path -LiteralPath $b -PathType Leaf)){
    $ha=(Get-FileHash -LiteralPath $a -Algorithm SHA256).Hash
    $hb=(Get-FileHash -LiteralPath $b -Algorithm SHA256).Hash
    Write-Host "Manifest SHA256 match: $($ha -eq $hb)"
    Write-Host 'Matching manifests do not prove blob integrity. No files removed.'
}
Write-Host 'Read-only inventory complete. No model inference or installation performed.'
