[CmdletBinding()]
param([switch]$Launch)
$ErrorActionPreference='Stop'
$root=Join-Path $env:LOCALAPPDATA 'Sokuji'
$candidates=@()
if(Test-Path $root){
    $candidates=@(Get-ChildItem -LiteralPath $root -Recurse -File -Filter 'Sokuji.exe' -ErrorAction SilentlyContinue | Where-Object {$_.FullName -notmatch '\\(packages|Update|temp)\\'} | Sort-Object LastWriteTime -Descending)
}
$running=@(Get-Process Sokuji -ErrorAction SilentlyContinue)
if($running){Write-Host 'Sokuji already running; reuse existing window.'}
elseif($candidates.Count -gt 0){
    $exe=$candidates[0].FullName
    Write-Host "Primary speech engine: $exe"
    if($Launch){Start-Process -FilePath $exe}
}else{throw 'Sokuji executable not detected; run doctor-windows.ps1. No download attempted.'}
Write-Host '=== AUDIO ACCEPTANCE CHECKLIST ==='
Write-Host '1. Select local/offline speech provider and verify models are ready.'
Write-Host '2. Select physical microphone and headphones; keep virtual routing disabled for first test.'
Write-Host '3. Speak Spanish; verify English transcript and synthesized voice.'
Write-Host '4. Switch direction; speak English; verify Spanish transcript and synthesized voice.'
Write-Host '5. Record elapsed time and any errors. Do not enable meeting routing until both tests pass.'
Write-Host 'Optional Ollama engine remains stopped; no competing model loaded.'
Write-Host 'Launcher only: speech inference and meeting routing require manual verification.'
