[CmdletBinding()]
param([string]$AiRoot='D:\iaslocales')
$ErrorActionPreference='Stop'
$os=Get-CimInstance Win32_OperatingSystem
$free=[math]::Round($os.FreePhysicalMemory/1MB,2)
Write-Host "Free RAM GiB: $free"
$files=@()
if(Test-Path -LiteralPath $AiRoot){
    $files=@(Get-ChildItem -LiteralPath $AiRoot -Recurse -File -ErrorAction SilentlyContinue | Where-Object {$_.Name -in @('ollama.exe','lms.exe','LM Studio.exe')})
}
$files | ForEach-Object {
    [pscustomobject]@{Name=$_.Name;Version=$_.VersionInfo.FileVersion;ProductVersion=$_.VersionInfo.ProductVersion;SHA256=(Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash;Path=$_.FullName}
} | Format-List
Write-Host '=== OPTIONAL CONTEXT MODEL PLAN ==='
$root=$env:OLLAMA_MODELS
if($root -and (Test-Path -LiteralPath $root)){
    $base=Join-Path $root 'manifests'
    if(Test-Path -LiteralPath $base){
        $models=@(foreach($f in Get-ChildItem -LiteralPath $base -File -Recurse){
            try{
                $m=Get-Content -LiteralPath $f.FullName -Raw | ConvertFrom-Json
                $bytes=[long]0
                $missing=0
                foreach($l in (@($m.layers)+@($m.config))){
                    if(-not $l -or $l.digest -notmatch '^sha256:[a-f0-9]{64}$'){$missing++;continue}
                    $p=Join-Path (Join-Path $root 'blobs') ($l.digest.Replace(':','-'))
                    if(Test-Path -LiteralPath $p -PathType Leaf){$bytes+=(Get-Item -LiteralPath $p).Length}else{$missing++}
                }
                $size=[math]::Round($bytes/1GB,2)
                $name=$f.FullName.Substring($base.Length).TrimStart('\')
                $eligible=($missing -eq 0 -and ($size+2+3) -le $free -and $name -notmatch 'medgemma|embed')
                [pscustomobject]@{Model=$name;DiskGiB=$size;Missing=$missing;ContextTrialCandidate=$eligible}
            }catch{Write-Warning 'Unreadable model manifest'}
        })
        $models | Sort-Object DiskGiB | Format-Table -AutoSize
        $candidate=$models | Where-Object ContextTrialCandidate | Sort-Object DiskGiB | Select-Object -First 1
        if($candidate){Write-Host "Suggested optional context trial: $($candidate.Model)"}else{Write-Host 'No optional context model recommended with current RAM.'}
    }
}
Write-Host 'Primary translation remains Sokuji. RAM estimates are not inference benchmarks.'
Write-Host 'No executable launched, no model loaded, no downloads or deletions.'
