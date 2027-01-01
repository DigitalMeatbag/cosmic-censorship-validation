#!/usr/bin/env bash
# DO NOT INVOKE UNTIL ANTHONY EXPLICITLY APPROVES FULL VERIFICATION.
set -euo pipefail
test "${1:-}" = "--approved-full-verification" || { echo 'Approval gate: pass --approved-full-verification only after review'; exit 64; }
test "$(id -u)" != 0
cd "$HOME/qp-cosmic/math/lean"
export PATH="$HOME/.local/bin:$HOME/.elan/bin:$PATH"
export ELAN_TOOLCHAIN=leanprover/lean4:v4.34.1
export XDG_RUNTIME_DIR="/run/user/$(id -u)"
export DBUS_SESSION_BUS_ADDRESS="unix:path=$XDG_RUNTIME_DIR/bus"
test "$(git rev-parse HEAD)" = a2bbc6fd79ca59f967fa6599169d1e688ca75185
cmp -s lake-manifest.json ../../logs/upstream-lake-manifest.json
sha256sum -c ../../logs/pinned-sha256.txt
git diff --exit-code
jq -e '.enable_nanoda == true and .permitted_axioms == ["propext","Quot.sound","Classical.choice"]' ComparatorChallenges/CosmicCensorship.json >/dev/null
python3 "$HOME/audit-dependencies.py"
test ! -e .lake/build
printf '%s\n' 'afa65e57a1770f5961efe7681626a9a1cd99705262421658abd30b705f66e4a2  /home/verifier/.local/bin/comparator' '8c5d64ba68f4d3a68b3bcb7e1c5f188e35ae573b29470b8d4530a62324c9ddd1  /home/verifier/.local/bin/lean4export' 'bc637b7105bb0efc7ebea4ec4e3990820d743af7049c9fc8e0f287c3bad45a6d  /home/verifier/.local/bin/landrun' 'd5e3a8ebb5b13c6df0dfb5c27e6e256711ab58840164be53f88395e36278e4e9  /home/verifier/.local/bin/nanoda_bin' | sha256sum -c -
# Launch only via the outer offline.ps1 wrapper, which verifies --network none,
# nonprivileged container, no published ports and QEMU user-net restrict=on.
python3 - <<'PY'
import socket
try: sock=socket.create_connection(("192.0.2.1",443),timeout=3)
except OSError: pass
else: sock.close(); raise SystemExit("Unexpected network connection")
PY
systemd-run --user --wait --pipe --collect -p RestrictAddressFamilies=~AF_UNIX -p NoNewPrivileges=yes /usr/bin/python3 -c 'import socket,sys; exec("try:\n socket.socket(socket.AF_UNIX)\nexcept OSError as e:\n print(e); sys.exit(0)\nsys.exit(1)")'
out="$HOME/qp-cosmic/logs/verify-$(date -u +%Y%m%dT%H%M%SZ)"
mkdir -m 700 "$out"
date -u +%FT%TZ > "$out/start-utc.txt"
set +e
systemd-run --user --wait --pipe --collect -p RestrictAddressFamilies=~AF_UNIX -p NoNewPrivileges=yes -p CPUAccounting=yes -p MemoryAccounting=yes -E PATH="$PATH" -E ELAN_TOOLCHAIN="$ELAN_TOOLCHAIN" -E COMPARATOR_LANDRUN="$HOME/.local/bin/landrun" -E COMPARATOR_LEAN4EXPORT="$HOME/.local/bin/lean4export" -E COMPARATOR_NANODA="$HOME/.local/bin/nanoda_bin" --working-directory="$PWD" /usr/bin/time -v -o "$out/time.txt" lake env comparator ComparatorChallenges/CosmicCensorship.json > "$out/stdout.txt" 2> "$out/stderr.txt"
rc=$?
set -e
printf '%s\n' "$rc" > "$out/exit-status.txt"
date -u +%FT%TZ > "$out/end-utc.txt"
if [ "$rc" -eq 0 ] && grep -Fq 'nanoda kernel accepts the solution' "$out/stdout.txt" && grep -Fq 'Lean default kernel accepts the solution' "$out/stdout.txt"; then
 echo 'Both kernels accepted per Comparator output' > "$out/acceptance-status.txt"
else
 echo 'Not a confirmed dual-kernel acceptance; inspect output' > "$out/acceptance-status.txt"
 [ "$rc" -ne 0 ] || rc=65
fi
printf '%s\n' "$rc" > "$out/wrapper-exit-status.txt"
exit "$rc"
