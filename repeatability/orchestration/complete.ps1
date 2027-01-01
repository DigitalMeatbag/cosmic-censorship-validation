
$name = 'cc7318-verifier'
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

