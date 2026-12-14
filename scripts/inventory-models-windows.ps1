[CmdletBinding()]
param([string[]]$ExtraRoots = @())
$ErrorActionPreference = 'Stop'
$roots = @($env:OLLAMA_MODELS, [Environment]::GetEnvironmentVariable('OLLAMA_MODELS','User'), [Environment]::GetEnvironmentVariable('OLLAMA_MODELS','Machine'), (Join-Path $HOME '.ollama\models'))
$cmd = Get-Command ollama -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
if ($cmd) {
    $parent = Split-Path $cmd.Source
    $roots += Join-Path $parent 'models'
    $roots += Join-Path (Split-Path $parent) 'models'
}
$roots += $ExtraRoots
$roots = @($roots | Where-Object { $_ -and (Test-Path -LiteralPath $_ -PathType Container) } | Select-Object -Unique)
$results = @()
foreach ($root in $roots) {
    $manifestRoot = Join-Path $root 'manifests'
    if (-not (Test-Path -LiteralPath $manifestRoot)) { continue }
    foreach ($file in Get-ChildItem -LiteralPath $manifestRoot -File -Recurse -ErrorAction SilentlyContinue) {
        try {
            $m = Get-Content -LiteralPath $file.FullName -Raw | ConvertFrom-Json
            $layers = @($m.layers) + @($m.config)
            $missing = 0
            $bytes = [long]0
            foreach ($layer in $layers) {
                if (-not $layer -or $layer.digest -notmatch '^sha256:[a-f0-9]{64}$') { $missing++; continue }
                $blob = Join-Path (Join-Path $root 'blobs') ($layer.digest.Replace(':','-'))
                if (Test-Path -LiteralPath $blob -PathType Leaf) {
                    $bytes += (Get-Item -LiteralPath $blob).Length
                } else { $missing++ }
            }
            $results += [pscustomobject]@{
                Model = $file.FullName.Substring($manifestRoot.Length).TrimStart('\')
                DiskGB = [math]::Round($bytes / 1GB,2)
                MissingBlobs = $missing
                Root = $root
            }
        } catch { Write-Warning "Manifest unreadable: $($file.Name)" }
    }
}
Write-Host '=== LOCAL OLLAMA MODEL INVENTORY ==='
$results | Format-Table -AutoSize -Wrap
if (-not $results.Count) { Write-Host 'No manifests found in known roots. Use -ExtraRoots for another model directory.' }
Write-Host 'Blob presence is not integrity, language, license or speed validation.'
Write-Host 'No server started, no models loaded, no downloads performed.'
