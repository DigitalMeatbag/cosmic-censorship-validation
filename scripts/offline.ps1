param(
 [ValidateSet('Smoke','Verify')][string]$Mode='Smoke',
 [switch]$ApprovedFullVerification,
 [int]$MemoryMiB=50000,
 [ValidateSet(12,16)][int]$Vcpus=16,
 [int]$VirtualDiskGiB=100
)
$ErrorActionPreference='Stop'
if ($Mode -eq 'Verify' -and -not $ApprovedFullVerification) { throw 'Explicit Anthony approval required before target proof verification.' }
$root=$PSScriptRoot
$tag='qp-cosmic-verifier:prep'
$name=if($Mode -eq 'Smoke'){'qp-cosmic-offline-smoke'}else{'qp-cosmic-offline-verify'}
$disk=if($Mode -eq 'Smoke'){'offline-smoke.qcow2'}else{'verification-run.qcow2'}
$mount="type=bind,source=$root,target=/state"
$hostMem=[long](docker info --format '{{.MemTotal}}')
if ($MemoryMiB -lt 8000 -or $MemoryMiB*1MB + 4GB -gt $hostMem) { throw 'Requested memory exceeds Docker VM capacity with 4 GiB reserve; do not alter WSL globally.' }
$free=(Get-PSDrive -Name C).Free
if ($free -lt 35GB) {throw 'Insufficient host disk headroom for a new sparse overlay.'}
if ($VirtualDiskGiB -lt 72 -or $VirtualDiskGiB -gt 100) {throw 'Virtual disk must be 72–100 GiB; sparse allocation is not a physical space guarantee.'}
if (Test-Path -LiteralPath (Join-Path $root $disk)) {throw 'Overlay exists. Do not overwrite retained evidence; review or choose a new explicitly named run.'}
if ((docker inspect --format '{{.State.Running}}' qp-cosmic-verifier) -eq 'true') {
 throw 'Prepare guest is active; stop after completed setup and sync before opening overlay.'
}
docker run --rm --network none --cap-drop ALL --security-opt no-new-privileges --mount $mount $tag qemu-img create -f qcow2 -F qcow2 -b /state/guest.qcow2 "/state/$disk" ("${VirtualDiskGiB}G")
if ($LASTEXITCODE -ne 0) {throw 'Overlay failed'}
$limit=$MemoryMiB+2048
docker run -d --name $name --network none --device=/dev/kvm --cap-drop ALL --security-opt no-new-privileges --memory "${limit}m" --cpus ($Vcpus+2) -e "QP_VCPUS=$Vcpus" -e "QP_MEMORY_MIB=$MemoryMiB" --mount $mount $tag bash /state/run-vm.sh on $disk
if ($LASTEXITCODE -ne 0) {throw 'Offline VM launch failed'}
$net=docker inspect --format '{{.HostConfig.NetworkMode}}' $name
$priv=docker inspect --format '{{.HostConfig.Privileged}}' $name
$ports=docker inspect --format '{{json .HostConfig.PortBindings}}' $name
if ($net -ne 'none' -or $priv -ne 'false' -or $ports -notin @('{}','null')) {throw 'Isolation assertion failed'}
docker exec $name sh -c 'umask 077; cp /state/vm-ssh /tmp/qp-ssh; chmod 600 /tmp/qp-ssh'
$ssh=@('-p','2222','-i','/tmp/qp-ssh','-o','BatchMode=yes','-o','StrictHostKeyChecking=yes','-o','UserKnownHostsFile=/state/known_hosts','-o','ConnectTimeout=5','verifier@127.0.0.1')
$ready=$false
foreach($n in 1..120) {
 docker exec $name ssh @ssh 'true' 2>$null
 if($LASTEXITCODE -eq 0){$ready=$true;break}
 Start-Sleep -Seconds 5
}
if(-not $ready){throw 'Offline guest SSH failed; inspect dedicated container logs.'}
$script=if($Mode -eq 'Smoke'){'offline-smoke.sh'}else{'verify-proof.sh'}
docker exec $name scp -P 2222 -i /tmp/qp-ssh -o BatchMode=yes -o StrictHostKeyChecking=yes -o UserKnownHostsFile=/state/known_hosts "/state/$script" verifier@127.0.0.1:
if($LASTEXITCODE -ne 0){throw 'Script copy failed'}
$command=if($Mode -eq 'Smoke'){'bash offline-smoke.sh'}else{'bash verify-proof.sh --approved-full-verification'}
docker exec $name ssh @ssh $command
$runExit=$LASTEXITCODE
docker exec $name bash -c 'mkdir -p /state/logs; scp -P 2222 -i /tmp/qp-ssh -o BatchMode=yes -o StrictHostKeyChecking=yes -o UserKnownHostsFile=/state/known_hosts -r verifier@127.0.0.1:qp-cosmic/logs/. /state/logs/'
if ($LASTEXITCODE -ne 0){throw 'Log copy failed'}
docker exec $name ssh @ssh 'sync'
# ACPI shutdown through QMP confined to launcher loopback.
docker exec $name bash -c 'exec 3<>/dev/tcp/127.0.0.1/4444; read -r x <&3; printf "{\"execute\":\"qmp_capabilities\"}\n" >&3; read -r x <&3; printf "{\"execute\":\"system_powerdown\"}\n" >&3; read -r x <&3; printf "%s\n" "$x"'
if($runExit -ne 0){ throw "Guest run failed with $runExit; evidence retained." }
