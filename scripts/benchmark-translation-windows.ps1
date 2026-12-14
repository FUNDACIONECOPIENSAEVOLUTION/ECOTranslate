[CmdletBinding()]
param([switch]$Run,[string]$Executable='D:\iaslocales\ollama\actualizado\ollama.exe')
$ErrorActionPreference='Stop'
if(-not $Run){Write-Host 'Use -Run to benchmark existing local model';return}
if((Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory/1MB -lt 7.64){throw 'Insufficient free RAM'}
if(-not (Test-Path -LiteralPath $Executable -PathType Leaf)){throw 'Runtime missing'}
$port=11435
if(Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue){throw 'Test port occupied'}
$names=@('OLLAMA_HOST','OLLAMA_NOPRUNE','OLLAMA_NUM_PARALLEL','OLLAMA_MAX_LOADED_MODELS')
$old=@{}
foreach($n in $names){$old[$n]=[Environment]::GetEnvironmentVariable($n,'Process')}
$p=$null
$base="http://127.0.0.1:$port"
$model='nemotron-3-nano:4b'
try{
    $env:OLLAMA_HOST="127.0.0.1:$port"
    $env:OLLAMA_NOPRUNE='true'
    $env:OLLAMA_NUM_PARALLEL='1'
    $env:OLLAMA_MAX_LOADED_MODELS='1'
    $p=Start-Process -FilePath $Executable -ArgumentList 'serve' -PassThru -WindowStyle Hidden
    $ready=$false
    for($i=0;$i -lt 30;$i++){
        if($p.HasExited){throw 'Server exited'}
        try{$v=Invoke-RestMethod "$base/api/version" -TimeoutSec 2;$ready=$true;break}catch{Start-Sleep -Seconds 1}
    }
    if(-not $ready){throw 'Server not ready'}
    Write-Host "Server: $($v.version)"
    $tags=Invoke-RestMethod "$base/api/tags" -TimeoutSec 10
    if($model -notin @($tags.models.name)){throw 'Model missing; no download'}
    $cases=@(@{text='Buenos dias. Necesitamos apoyo internacional.';lang='English'},@{text='We develop emergency response tools.';lang='Spanish'})
    foreach($c in $cases){
        $body=@{model=$model;prompt=("Translate into "+$c.lang+". Output only the translation: "+$c.text);think=$false;stream=$false;keep_alive='2m';options=@{num_ctx=512;num_predict=96;num_thread=2;num_gpu=0;temperature=0}} | ConvertTo-Json -Depth 5
        $sw=[Diagnostics.Stopwatch]::StartNew()
        $r=Invoke-RestMethod "$base/api/generate" -Method Post -ContentType 'application/json' -Body $body -TimeoutSec 120 -DisableKeepAlive
        $sw.Stop()
        [pscustomobject]@{Source=$c.text;Target=$c.lang;Translation=$r.response;Seconds=[math]::Round($sw.Elapsed.TotalSeconds,2);LoadSeconds=[math]::Round($r.load_duration/1e9,2);DoneReason=$r.done_reason;ThinkingChars=([string]$r.thinking).Length;Tokens=$r.eval_count} | Format-List
        if(-not $r.done -or [string]::IsNullOrWhiteSpace($r.response) -or $r.done_reason -eq 'length'){throw 'Translation empty, incomplete or truncated'}
    }
    Write-Host 'Nonempty text returned in both directions; manual quality review required.'
}finally{
    if($p -and -not $p.HasExited){
        try{$null=Invoke-RestMethod "$base/api/generate" -Method Post -ContentType 'application/json' -Body (@{model=$model;keep_alive=0}|ConvertTo-Json) -TimeoutSec 10}catch{}
        Stop-Process -Id $p.Id -ErrorAction SilentlyContinue
    }
    foreach($n in $names){[Environment]::SetEnvironmentVariable($n,$old[$n],'Process')}
}
