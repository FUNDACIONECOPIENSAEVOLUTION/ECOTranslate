[CmdletBinding()]
param([switch]$Run,[string]$Executable)
$ErrorActionPreference='Stop'
if(-not $Executable){$Executable=(Get-Command ollama -CommandType Application -ErrorAction Stop | Select-Object -First 1).Source}
if(-not $Run){Write-Host 'Use -Run to perform a local diagnostic.';return}
$free=(Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory/1MB
if($free -lt 7.64){throw 'Close unused applications: minimum estimated free RAM 7.64 GiB.'}
$dir=Join-Path $HOME ('ECOTranslate\reports\ollama-'+(Get-Date -Format 'yyyyMMdd-HHmmss'))
New-Item -ItemType Directory -Path $dir -Force | Out-Null
$stdout=Join-Path $dir 'stdout.log'
$stderr=Join-Path $dir 'stderr.log'
$port=11435
if(Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue){throw 'Test port occupied'}
$names=@('OLLAMA_HOST','OLLAMA_DEBUG','OLLAMA_NUM_PARALLEL','OLLAMA_MAX_LOADED_MODELS')
$old=@{}
foreach($n in $names){$old[$n]=[Environment]::GetEnvironmentVariable($n,'Process')}
$p=$null
$failed=$false
try{
    $env:OLLAMA_HOST="127.0.0.1:$port"
    $env:OLLAMA_DEBUG='1'
    $env:OLLAMA_NUM_PARALLEL='1'
    $env:OLLAMA_MAX_LOADED_MODELS='1'
    $p=Start-Process -FilePath $Executable -ArgumentList 'serve' -PassThru -WindowStyle Hidden -RedirectStandardOutput $stdout -RedirectStandardError $stderr
    $base="http://127.0.0.1:$port"
    $ready=$false
    for($i=0;$i -lt 20;$i++){
        if($p.HasExited){throw "Server exited: $($p.ExitCode)"}
        try{$v=Invoke-RestMethod "$base/api/version" -TimeoutSec 2 -DisableKeepAlive;$ready=$true;break}catch{Start-Sleep -Seconds 1}
    }
    if(-not $ready){throw 'Server not ready'}
    Write-Host "Server version: $($v.version)"
    $tags=Invoke-RestMethod "$base/api/tags" -TimeoutSec 5 -DisableKeepAlive
    $model='nemotron-3-nano:4b'
    if($model -notin @($tags.models.name)){throw 'Model not registered; no download'}
    $body=@{model=$model;prompt='Translate to English: Buenos dias.';stream=$false;keep_alive=0;options=@{num_ctx=512;num_predict=16;num_thread=2;num_gpu=0;temperature=0}} | ConvertTo-Json -Depth 5
    $sw=[Diagnostics.Stopwatch]::StartNew()
    $r=Invoke-RestMethod "$base/api/generate" -Method Post -ContentType 'application/json' -Body $body -TimeoutSec 120 -DisableKeepAlive
    $sw.Stop()
    Write-Host "Response: $($r.response)"
    Write-Host "Seconds: $($sw.Elapsed.TotalSeconds)"
}catch{
    $failed=$true
    Write-Warning $_.Exception.Message
    if($_.ErrorDetails.Message){Write-Host $_.ErrorDetails.Message}
    if($p){$p.Refresh();Write-Host "Server exited: $($p.HasExited)";if($p.HasExited){Write-Host "Exit code: $($p.ExitCode)"}}
}finally{
    if($p -and -not $p.HasExited){Stop-Process -Id $p.Id -ErrorAction SilentlyContinue; $null=$p.WaitForExit(5000)}
    foreach($n in $names){[Environment]::SetEnvironmentVariable($n,$old[$n],'Process')}
    Write-Host "Logs: $dir"
    if(Test-Path $stderr){Get-Content $stderr -Tail 65}
    if(Test-Path $stdout){Get-Content $stdout -Tail 15}
}
if($failed){exit 1}
