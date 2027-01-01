$ErrorActionPreference='Continue'
$run=$PSScriptRoot
$name='qp-cosmic-offline-verify'
$ssh=@('-p','2222','-i','/tmp/qp-ssh','-o','BatchMode=yes','-o','StrictHostKeyChecking=yes','-o','UserKnownHostsFile=/state/known_hosts','-o','ConnectTimeout=5','verifier@127.0.0.1')
while($true){
 $utc=Get-Date -AsUTC -Format o
 $os=Get-CimInstance Win32_OperatingSystem -ErrorAction SilentlyContinue
 $wsl=Get-Process -Name vmmemWSL -ErrorAction SilentlyContinue
 $stats=docker stats --no-stream --format '{{json .}}' $name 2>$null
 $guest=docker exec $name ssh @ssh 'printf "Mem/CPU: "; grep -E "^MemTotal:|^MemAvailable:|^SwapTotal:|^SwapFree:" /proc/meminfo | tr "\n" " "; printf "\nload: "; cat /proc/loadavg; printf "disk: "; df -k / | tail -n 1; printf "processes: "; ps -eo comm | sort | uniq -c | grep -E "lean|lake|nanoda|comparator|landrun|clang" || true; d=$(ls -dt "$HOME"/qp-cosmic/logs/verify-* 2>/dev/null | head -n 1); if [ -n "$d" ]; then printf "log bytes: "; wc -c "$d/stdout.txt" "$d/stderr.txt" 2>/dev/null; fi' 2>$null
 @{utc=$utc;host_available_kib=$os.FreePhysicalMemory;host_commit_free_kib=$os.FreeVirtualMemory;host_disk_free_bytes=(Get-PSDrive C).Free;wsl_rss_bytes=$wsl.WorkingSet64;docker_stats=($stats -join ' ');guest=($guest -join "`n")} | ConvertTo-Json -Compress | Add-Content -LiteralPath (Join-Path $run 'resource-samples.jsonl') -Encoding utf8NoBOM
 $statePath=Join-Path $run 'state.json'
 if(Test-Path -LiteralPath $statePath){try{$s=Get-Content -Raw -LiteralPath $statePath|ConvertFrom-Json;if($s.status-in @('finished','launcher_error')){break}}catch{}}
 Start-Sleep -Seconds 60
}
