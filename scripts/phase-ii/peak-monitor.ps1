$ErrorActionPreference='Continue'
$run=$PSScriptRoot
$name='qp-cosmic-offline-verify'
while($true) {
 $utc=Get-Date -AsUTC -Format o
 $metrics=docker exec $name sh -c 'for f in /sys/fs/cgroup/memory/memory.max_usage_in_bytes /sys/fs/cgroup/memory/memory.usage_in_bytes /sys/fs/cgroup/memory/memory.failcnt /sys/fs/cgroup/cpuacct/cpuacct.usage; do if [ -r "$f" ]; then printf "%s " "$f"; cat "$f"; fi; done; grep -E "VmHWM|VmRSS|VmPeak" /proc/1/status' 2>$null
 if($LASTEXITCODE-eq 0){ @{utc=$utc;metrics=($metrics -join "`n")} | ConvertTo-Json -Compress | Add-Content -LiteralPath (Join-Path $run 'launcher-highwater-samples.jsonl') -Encoding utf8NoBOM}
 $statePath=Join-Path $run 'state.json'
 if(Test-Path -LiteralPath $statePath){try{$s=Get-Content -Raw -LiteralPath $statePath|ConvertFrom-Json;if($s.status-in @('finished','launcher_error')){break}}catch{}}
 Start-Sleep -Seconds 30
}