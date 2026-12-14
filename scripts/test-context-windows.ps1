[CmdletBinding()]
param([switch]$Run)
$ErrorActionPreference='Stop'
$exe=Get-Command ollama -CommandType Application -ErrorAction Stop | Select-Object -First 1
$model='nemotron-3-nano:4b'
$os=Get-CimInstance Win32_OperatingSystem
$free=$os.FreePhysicalMemory/1MB
if(-not $Run){Write-Host 'Plan only. Close meetings and use -Run to test the existing local model.';return}
if($free -lt 7.64){throw 'Insufficient estimated free RAM (7.64 GiB required).'}
$root=$env:OLLAMA_MODELS
if(-not $root){throw 'OLLAMA_MODELS not set'}
if(-not (Test-Path (Join-Path $root 'manifests\registry.ollama.ai\library\nemotron-3-nano\4b'))){throw 'Existing model not found; no download attempted.'}
$port=11435
if(Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue){throw 'Test port already occupied; no existing process modified.'}
$old=$env:OLLAMA_HOST
$owned=$null
try{
    $env:OLLAMA_HOST="127.0.0.1:$port"
    $owned=Start-Process -FilePath $exe.Source -ArgumentList 'serve' -PassThru -WindowStyle Hidden
    $base="http://127.0.0.1:$port"
    $ready=$false
    for($i=0;$i -lt 20;$i++){
        if($owned.HasExited){throw 'Test server exited'}
        try{$null=Invoke-RestMethod "$base/api/version" -TimeoutSec 2;$ready=$true;break}catch{Start-Sleep -Seconds 1}
    }
    if(-not $ready){throw 'Local server not ready'}
    $tags=Invoke-RestMethod "$base/api/tags" -TimeoutSec 5
    if($model -notin @($tags.models.name)){throw 'Model not registered; no pull attempted'}
    $cases=@(
        @{source='Buenos dias. Buscamos cooperacion internacional para proyectos de emergencia.';target='English'},
        @{source='We are developing emergency response and telemedicine tools.';target='Spanish'}
    )
    foreach($c in $cases){
        $body=@{model=$model;prompt=("Translate into "+$c.target+". Return only the translation: "+$c.source);stream=$false;keep_alive=0;options=@{temperature=0;num_ctx=1024;num_predict=96;num_thread=2;num_gpu=0}} | ConvertTo-Json -Depth 5
        $sw=[Diagnostics.Stopwatch]::StartNew()
        $r=Invoke-RestMethod "$base/api/generate" -Method Post -ContentType 'application/json' -Body $body -TimeoutSec 120
        $sw.Stop()
        [pscustomobject]@{Source=$c.source;Target=$c.target;Translation=$r.response;Seconds=[math]::Round($sw.Elapsed.TotalSeconds,2);Done=$r.done;Tokens=$r.eval_count} | Format-List
    }
}finally{
    if($owned -and -not $owned.HasExited){Stop-Process -Id $owned.Id -ErrorAction SilentlyContinue}
    $env:OLLAMA_HOST=$old
}
Write-Host 'Text benchmark only. No model download or audio integration. Review translation quality manually.'
