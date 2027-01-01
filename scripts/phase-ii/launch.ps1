# Phase II execution. Explicit owner authorization received at 2027-01-01 04:05 UTC.
$ErrorActionPreference='Stop'
$run=$PSScriptRoot
$root=Split-Path -Parent $run
$name='qp-cosmic-offline-verify'
$tag='qp-cosmic-verifier:prep'
$disk='verification-run.qcow2'
$mount="type=bind,source=$root,target=/state"
$MemoryMiB=50000
$Vcpus=28
$VirtualDiskGiB=100
function Log([string]$s){$line="$(Get-Date -AsUTC -Format o) $s"; $line | Tee-Object -FilePath (Join-Path $run 'launcher-events.log') -Append}
function Checked([scriptblock]$cmd){& $cmd; if($LASTEXITCODE -ne 0){throw "Command failed: exit $LASTEXITCODE"}}
function Save-State($kind,$data){$tmp=Join-Path $run "$kind.tmp";$data|ConvertTo-Json -Depth 8|Set-Content -LiteralPath $tmp -Encoding utf8NoBOM;Move-Item -LiteralPath $tmp -Destination (Join-Path $run "$kind.json") -Force}
$started=(Get-Date -AsUTC -Format o)
$rc=$null
try {
 $engine=[long](docker info --format '{{.MemTotal}}');$cpu=[int](docker info --format '{{.NCPU}}')
 if($MemoryMiB*1MB+4GB -gt $engine -or $Vcpus+2 -gt $cpu){throw 'Insufficient engine resource headroom'}
 if((Get-PSDrive C).Free -lt 35GB){throw 'Insufficient physical disk headroom'}
 if(Test-Path -LiteralPath (Join-Path $root $disk)){throw 'Verification overlay already exists; refuse overwriting evidence'}
 if((docker ps -q | Measure-Object).Count -ne 0){throw 'Unexpected running container; will not displace other workloads'}
 $baseline=Get-Item -LiteralPath (Join-Path $root 'guest.qcow2')
 $os=Get-CimInstance Win32_OperatingSystem
 Save-State 'launch-profile' @{started_utc=$started;engine_memory_bytes=$engine;engine_cpus=$cpu;physical_memory_kib=$os.TotalVisibleMemorySize;available_memory_kib=$os.FreePhysicalMemory;commit_available_kib=$os.FreeVirtualMemory;host_disk_free_bytes=(Get-PSDrive C).Free;guest_assigned_mib=$MemoryMiB;guest_vcpus=$Vcpus;disk_gib=$VirtualDiskGiB;baseline_file=$baseline.Name;baseline_length=$baseline.Length;baseline_mtime_utc=$baseline.LastWriteTimeUtc.ToString('o');challenge='ComparatorChallenges/CosmicCensorship.json';upstream_commit='a2bbc6fd79ca59f967fa6599169d1e688ca75185'}
 Get-FileHash -LiteralPath (Join-Path $root 'verify-proof.sh'),(Join-Path $root 'offline.ps1'),(Join-Path $root 'run-vm.sh'),(Join-Path $run 'run-vm-phase-ii.sh'),(Join-Path $root 'logs\pinned-sha256.txt'),(Join-Path $root 'logs\upstream-lake-manifest.json'),(Join-Path $root 'logs\dependency-audit.json') | Select-Object Hash,Path|Export-Csv -LiteralPath (Join-Path $run 'launch-input-hashes.csv')
 Log 'Creating fresh sparse overlay; retained parent remains read-only through QEMU backing chain.'
 Checked {docker run --rm --network none --cap-drop ALL --security-opt no-new-privileges --mount $mount $tag qemu-img create -f qcow2 -F qcow2 -b /state/guest.qcow2 /state/verification-run.qcow2 100G}
 Checked {docker run --rm --network none --cap-drop ALL --security-opt no-new-privileges --mount "$mount,readonly" $tag qemu-img info --output=json --backing-chain /state/verification-run.qcow2} | Set-Content -LiteralPath (Join-Path $run 'backing-chain.json')
 $limit=$MemoryMiB+2048
 Checked {docker run -d --name $name --network none --device=/dev/kvm --cap-drop ALL --security-opt no-new-privileges --memory "${limit}m" --cpus ($Vcpus+2) -e "QP_VCPUS=$Vcpus" -e "QP_MEMORY_MIB=$MemoryMiB" --mount $mount $tag bash /state/phase-ii/run-vm-phase-ii.sh on $disk}
 $net=docker inspect --format '{{.HostConfig.NetworkMode}}' $name
 $priv=docker inspect --format '{{.HostConfig.Privileged}}' $name
 $ports=docker inspect --format '{{json .HostConfig.PortBindings}}' $name
 $dockerInspect=docker inspect --format '{{json .HostConfig}}' $name
 $dockerInspect|Set-Content -LiteralPath (Join-Path $run 'container-hostconfig.json')
 if($net-ne 'none' -or $priv-ne 'false' -or $ports-notin @('{}','null')){throw 'Isolation assertion failed'}
 Log 'Offline nonprivileged QEMU/KVM container running; no published ports.'
 Checked {docker exec $name sh -c 'umask 077; cp /state/vm-ssh /tmp/qp-ssh; chmod 600 /tmp/qp-ssh'}
 $ssh=@('-p','2222','-i','/tmp/qp-ssh','-o','BatchMode=yes','-o','StrictHostKeyChecking=yes','-o','UserKnownHostsFile=/state/known_hosts','-o','ConnectTimeout=5','verifier@127.0.0.1')
 $ready=$false
 foreach($n in 1..120){docker exec $name ssh @ssh 'true' 2>$null;if($LASTEXITCODE-eq 0){$ready=$true;break};Start-Sleep -Seconds 5}
 if(-not $ready){throw 'Guest SSH failed'}
 Checked {docker exec $name ssh @ssh 'uname -a; nproc; free -k; df -h /; id; cat /proc/meminfo | head -n 3'} | Set-Content -LiteralPath (Join-Path $run 'guest-profile.txt')
 $g=Get-Content -Raw -LiteralPath (Join-Path $run 'guest-profile.txt')
 if($g -notmatch '(?m)^28\s*$'){throw 'Guest vCPU count unexpected'}
 Checked {docker exec $name scp -P 2222 -i /tmp/qp-ssh -o BatchMode=yes -o StrictHostKeyChecking=yes -o UserKnownHostsFile=/state/known_hosts /state/verify-proof.sh verifier@127.0.0.1:}
 Log 'Starting authorized full proof wrapper; input hashes, manifest and isolation will be checked before target compilation.'
 Save-State 'state' @{status='running';launch_utc=$started;guest_start_utc=(Get-Date -AsUTC -Format o);container=$name;pid=$PID}
 # SSH remains attached to dedicated hidden host process. This is the only target invocation.
 docker exec $name ssh @ssh 'bash verify-proof.sh --approved-full-verification' 2>&1 | Tee-Object -FilePath (Join-Path $run 'verification-wrapper.log')
 $rc=$LASTEXITCODE
 Log "Verifier guest wrapper exit=$rc; copying original evidence."
 Checked {docker exec $name bash -c 'mkdir -p /state/phase-ii/evidence; scp -P 2222 -i /tmp/qp-ssh -o BatchMode=yes -o StrictHostKeyChecking=yes -o UserKnownHostsFile=/state/known_hosts -r verifier@127.0.0.1:qp-cosmic/logs/. /state/phase-ii/evidence/'}
 Checked {docker exec $name ssh @ssh 'sync'}
 docker exec $name bash -c 'exec 3<>/dev/tcp/127.0.0.1/4444; read -r x <&3; printf "{\"execute\":\"qmp_capabilities\"}\n" >&3; read -r x <&3; printf "{\"execute\":\"system_powerdown\"}\n" >&3; read -r x <&3; printf "%s\n" "$x"'
 if($LASTEXITCODE-ne 0){Log 'ACPI command failed; retain container for inspection.'}
 foreach($n in 1..60){if((docker inspect --format '{{.State.Running}}' $name) -ne 'true'){break};Start-Sleep -Seconds 2}
 docker inspect --format '{{json .State}}' $name|Set-Content -LiteralPath (Join-Path $run 'container-final-state.json')
 $post=Get-Item -LiteralPath (Join-Path $root 'guest.qcow2')
 Log "Baseline length and mtime unchanged: $($post.Length-eq $baseline.Length -and $post.LastWriteTimeUtc-eq $baseline.LastWriteTimeUtc)"
 Save-State 'state' @{status='finished';launch_utc=$started;finished_utc=(Get-Date -AsUTC -Format o);wrapper_exit=$rc;container=$name;baseline_metadata_unchanged=($post.Length-eq $baseline.Length -and $post.LastWriteTimeUtc-eq $baseline.LastWriteTimeUtc)}
 exit $rc
} catch {
 Log "LAUNCHER ERROR: $($_.Exception.Message)"
 Save-State 'state' @{status='launcher_error';launch_utc=$started;finished_utc=(Get-Date -AsUTC -Format o);wrapper_exit=$rc;error=$_.Exception.Message;container=$name}
 # Do not destructively clean up; retain the overlay, logs and any live guest.
 exit 70
}
