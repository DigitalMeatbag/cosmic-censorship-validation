param([switch]$Resume)
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$tag = 'qp-cosmic-verifier:prep'
$name = 'qp-cosmic-verifier'
$mount = "type=bind,source=$root,target=/state"
function Invoke-Checked { param([scriptblock]$Action) & $Action; if ($LASTEXITCODE -ne 0) { throw "Native process failed: $LASTEXITCODE" } }
if (-not $Resume) {
 Invoke-Checked { docker build -t $tag $root }
 Invoke-Checked { docker run --rm --cap-drop ALL --security-opt no-new-privileges --mount $mount $tag bash /state/init-vm.sh }
 Invoke-Checked { docker run -d --name $name --device=/dev/kvm --cap-drop ALL --security-opt no-new-privileges --memory 25g --cpus 14 --mount $mount $tag bash /state/run-vm.sh off }
}
$ssh = @('-p','2222','-i','/state/vm-ssh','-o','BatchMode=yes','-o','StrictHostKeyChecking=accept-new','-o','UserKnownHostsFile=/state/known_hosts','-o','ConnectTimeout=5','verifier@127.0.0.1')
# Windows bind mount permits SSH key files to appear too permissive; copy into the
# isolated launcher container's private tmpfs, with mode 600, not into the guest.
Invoke-Checked { docker exec $name sh -c 'umask 077; cp /state/vm-ssh /tmp/qp-ssh; chmod 600 /tmp/qp-ssh' }
$ssh[3] = '/tmp/qp-ssh'
$ready = $false
foreach ($n in 1..120) {
 docker exec $name ssh @ssh 'true' 2>$null
 if ($LASTEXITCODE -eq 0) { $ready = $true; break }
 Start-Sleep -Seconds 5
}
if (-not $ready) { throw 'Guest SSH did not become ready; inspect docker logs qp-cosmic-verifier' }
# Copy only session-specific scripts; execute setup as the nonprivileged guest user.
Invoke-Checked { docker exec $name scp -P 2222 -i /tmp/qp-ssh -o BatchMode=yes -o StrictHostKeyChecking=yes -o UserKnownHostsFile=/state/known_hosts /state/guest-setup.sh /state/verify-proof.sh verifier@127.0.0.1: }
Invoke-Checked { docker exec $name ssh @ssh 'bash guest-setup.sh' }
