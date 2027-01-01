# Reproduction procedure

This directory contains the scripts used in the successful January 1, 2027 verification, copied without modification. The launcher and monitors in phase-ii/ are the actual 28-vCPU execution scripts. This document includes the manual preparation-completion steps used around the setup script. Do not run the full proof as part of setup or merely to test the packaging.

## Prerequisites

- A dedicated Windows 11 host or equivalent isolated Linux/KVM setup. The captured scripts target PowerShell 7, Docker Desktop Linux containers under WSL2, and a workspace on the Windows C: drive. They assume a Docker engine exposing /dev/kvm.
- The final run used 28 vCPUs, 50,000 MiB assigned guest memory, a 52,048 MiB launcher memory cap and a 100 GiB sparse disk. Actual available host physical memory and virtual-memory commitment must also be checked; the original run came close to exhausting both. The scripts' 35 GiB physical disk floor is a fail-fast guard, not sufficient space planning for a fresh setup. Reserve at least the measured storage plus a generous margin (the original full run began with approximately 100 GiB host free after preparation).
- Ensure the Docker engine has sufficient memory/CPU and no running workloads that would be displaced. The original measured engine capacity was 52.95 GiB and 32 logical CPUs; WSL2 was configured with a user-scoped memory=54GB cap only after approval and restoration information was retained. Do not automatically change this shared setting or stop any other workload. A fresh instance may require a larger physical host.
- Network is required only for obtaining the pinned cloud image, tools, packages and cache during connected preparation. Target checking is offline.
- Use a new dedicated run directory outside this repository, never the historical verification or publication directory. Treat all runtime disk images, SSH keys, host keys, raw evidence and logs as private unless separately reviewed.

## Step 1. Prepare the dedicated workspace

From the publication repository, in PowerShell 7:

~~~powershell
$source = (Resolve-Path -LiteralPath .\scripts).Path
$work = Join-Path $HOME 'cosmic-verifier-reproduction'
if (Test-Path -LiteralPath $work) { throw 'Choose a fresh directory' }
New-Item -ItemType Directory -Path $work | Out-Null
Get-ChildItem -LiteralPath $source -Force |
  Where-Object Name -ne 'README.md' |
  Copy-Item -Destination $work -Recurse
Set-Location -LiteralPath $work
~~~

Confirm Docker's availability, memory and CPU count, and KVM availability. Use a dedicated Docker engine or verify no same-named containers exist; the recorded scripts deliberately use fixed container names and refuse overwriting a target overlay. Review the scripts before executing them. To avoid exposing a host port, do not add any Docker port-publishing options.

~~~powershell
docker info --format '{{.MemTotal}} {{.NCPU}}'
docker ps -a
pwsh -NoProfile -File .\setup.ps1
if ($LASTEXITCODE -ne 0) { throw 'Preparation failed; preserve evidence' }
~~~

Setup builds the pinned-base launcher image, obtains and checks the Ubuntu image, generates a fresh SSH key and cloud-init seed, starts the connected preparation guest, installs the pinned verifier tools and dependencies, runs a separate synthetic positive fixture, and retrieves the Mathlib cache. It does not build the target challenge or solution. Preparation must finish with READY FOR REVIEW and a zero exit code.

## Step 2. Complete preparation and freeze the parent

The setup script leaves the connected preparation VM running. Complete the dependency audit, copy out the logs, sync and shut down the guest before creating offline overlays. These commands target only the dedicated preparation container; if a command fails, stop and preserve the guest for investigation. They are extracted from the original manual workflow rather than a newly executed second proof run.

~~~powershell
$name = 'qp-cosmic-verifier'
$ssh = @('-p','2222','-i','/tmp/qp-ssh','-o','BatchMode=yes',
  '-o','StrictHostKeyChecking=yes','-o','UserKnownHostsFile=/state/known_hosts',
  'verifier@127.0.0.1')
$scp = @('-P','2222','-i','/tmp/qp-ssh','-o','BatchMode=yes',
  '-o','StrictHostKeyChecking=yes','-o','UserKnownHostsFile=/state/known_hosts')
docker exec $name scp @scp /state/audit-dependencies.py verifier@127.0.0.1:
if ($LASTEXITCODE -ne 0) { throw 'Audit script copy failed' }
docker exec $name ssh @ssh 'set -eu; python3 ~/audit-dependencies.py > ~/qp-cosmic/logs/dependency-audit-summary.txt; cat ~/qp-cosmic/logs/dependency-audit-summary.txt'
if ($LASTEXITCODE -ne 0) { throw 'Dependency audit failed' }
docker exec $name bash -c 'mkdir -p /state/logs; scp -P 2222 -i /tmp/qp-ssh -o BatchMode=yes -o StrictHostKeyChecking=yes -o UserKnownHostsFile=/state/known_hosts -r verifier@127.0.0.1:qp-cosmic/logs/. /state/logs/'
if ($LASTEXITCODE -ne 0) { throw 'Log copy failed' }
docker exec $name ssh @ssh 'sync'
if ($LASTEXITCODE -ne 0) { throw 'Guest sync failed' }
docker exec $name bash -c 'exec 3<>/dev/tcp/127.0.0.1/4444; read -r x <&3; printf "{\"execute\":\"qmp_capabilities\"}\n" >&3; read -r x <&3; printf "{\"execute\":\"system_powerdown\"}\n" >&3; read -r x <&3; printf "%s\n" "$x"'
if ($LASTEXITCODE -ne 0) { throw 'ACPI shutdown request failed' }
docker wait $name
docker inspect --format '{{json .State}}' $name
~~~
Check that the guest has exited normally. If necessary, wait rather than opening the parent disk while the VM is active. Preserve the original parent, and do not run the target before the offline controls.

Compare the newly generated logs/upstream-lake-manifest.json and logs/pinned-sha256.txt to the recorded environment files. Compare logs/versions.txt to environment/versions.txt, including the four binary SHA-256 lines and version/commit records; the full versions file includes a timestamp and package/disk inventory and need not match byte for byte. Check the complete dependency audit against the recorded audit. The verifier wrapper hard-codes the recorded binary hashes and fails closed if the new build differs. Investigate any mismatch and document a separately reviewed reproduction profile; do not simply remove the hash checks.

## Step 3. Repeat offline readiness checks

On a machine with sufficient confirmed capacity, run the 48-GiB readiness procedure, which creates an independent smoke overlay, checks KVM/guest resources, source hashes, dependencies, offline egress, allowed and denied Landrun operations, AF_UNIX rejection, two fresh dual-kernel positive fixtures and an unauthorized-axiom negative fixture. It also checks that the actual target was not compiled.

~~~powershell
pwsh -NoProfile -File .\resize-smoke-48g.ps1
if ($LASTEXITCODE -ne 0) { throw 'Offline readiness failed' }
docker wait qp-cosmic-offline-smoke-48g
docker inspect --format '{{json .State}}' qp-cosmic-offline-smoke-48g
~~~

Verify the retained logs-resize-48g output and exit status. Both native Lean and Nanoda must accept the positives, and the unauthorized axiom must be rejected. The target build must remain absent. Do not advance if isolation or pins fail. The older offline.ps1 and offline-smoke.sh are included as historical inputs; use the phase-ii launcher for the recorded 28-vCPU profile, not the older 16-vCPU full run mode.

## Step 4. Explicitly authorize and execute one target challenge

Only after reviewing prerequisites, read the exact phase-ii/launch.ps1, phase-ii/run-vm-phase-ii.sh and verify-proof.sh. The launcher was written for the explicitly authorized original run. If reproducing, make a new authorization decision yourself before launching it. It creates a fresh 100 GiB overlay and refuses existing target evidence or unexpected running containers. It checks nonprivileged status and absent networking/ports, then calls the guest wrapper, which independently rechecks inputs, dependencies, binaries, network egress, AF_UNIX and target-build absence.

In one PowerShell host terminal, launch the actual challenge:

~~~powershell
pwsh -NoProfile -File .\phase-ii\launch.ps1
~~~

In separate host terminals, after phase-ii/state.json reports running, optionally run the recorded resource samplers while the verifier executes:

~~~powershell
pwsh -NoProfile -File .\phase-ii\monitor.ps1
# separately:
pwsh -NoProfile -File .\phase-ii\peak-monitor.ps1
~~~

These only monitor the dedicated container and exit after the launcher records finished or launcher_error. Do not use the guest while checking. Avoid other resource-intensive host workloads. Monitor physical and commit headroom separately; no setting should be changed merely to obtain success. The actual guest command is:

~~~sh
lake env comparator ComparatorChallenges/CosmicCensorship.json
~~~

It is executed via systemd-run and GNU time under the original verifier wrapper, not by manually executing lake build or disabling sandbox enforcement. Its logs are copied out before normal guest shutdown. A failure is evidence; do not overwrite it with a second attempt.

## Step 5. Evaluate acceptance and preserve evidence

Review the phase-ii/state.json, verification-wrapper.log, launcher-events.log, container-final-state.json and original phase-ii/evidence/verify-*/ directory. Confirm the actual command exit code and both kernel acceptance strings from stdout. The wrapper's acceptance-status.txt is derived from those checks. Distinguish a proof rejection, infrastructure failure, incomplete evidence transfer, and a verified dual-kernel acceptance. Check stderr warnings and GNU time rather than inferring peak memory from the unreliable systemd per-service memory figure. Inspect resource-samples.jsonl and launcher-highwater-samples.jsonl for aggregate context.

The original successful run is available in the publication repository's logs/ and environment/ directories. A future run should preserve its own timestamped evidence and report the actual environment, results, warnings and deviations. Do not publish VM disks, private keys, known_hosts, unsanitized personal paths, or private runtime state. The copied scripts and documented manual sequence are not a claim of a second successful reproduction or of bit-identical binary builds.

## Recorded dependencies and expected status

See [environment/versions.txt](../environment/versions.txt), [pinned source hashes](../environment/pinned-sha256.txt), [manifest](../environment/upstream-lake-manifest.json), [dependency audit](../environment/dependency-audit.json) and [the report](../reports/verification-report.md). Original scripts are byte-exact copies and their provenance is recorded in [artifact-provenance.json](../environment/artifact-provenance.json).
