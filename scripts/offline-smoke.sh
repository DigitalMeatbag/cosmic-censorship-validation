#!/usr/bin/env bash
set -euo pipefail
test "$(id -u)" != 0
cd "$HOME/qp-cosmic"
export PATH="$HOME/.local/bin:$HOME/.elan/bin:$PATH"
export ELAN_TOOLCHAIN=leanprover/lean4:v4.34.1
export XDG_RUNTIME_DIR="/run/user/$(id -u)"
export DBUS_SESSION_BUS_ADDRESS="unix:path=$XDG_RUNTIME_DIR/bus"
exec > >(tee logs/offline-smoke.log) 2>&1
date -u +%FT%TZ
uname -r; nproc; free -h; df -h /
cmp math/lean/lake-manifest.json logs/upstream-lake-manifest.json
(cd math/lean; sha256sum -c ../../logs/pinned-sha256.txt; test ! -e .lake/build)
# No use of remote services; exercise a reserved documentation IP on offline VM.
python3 - <<'PY'
import socket
try:
    sock=socket.create_connection(("192.0.2.1",443),timeout=3)
except OSError as e:
    print("Offline probe blocked:",e)
else:
    sock.close()
    raise SystemExit("Unexpected connection")
PY
systemd-run --user --wait --pipe --collect -p RestrictAddressFamilies=~AF_UNIX -p NoNewPrivileges=yes /usr/bin/python3 -c 'import socket,sys; exec("try:\n socket.socket(socket.AF_UNIX)\nexcept OSError as e:\n print(e); sys.exit(0)\nsys.exit(1)")'
mkdir -p smoke/offline-positive smoke/offline-negative
for d in smoke/offline-positive smoke/offline-negative; do
 test ! -e "$d/.lake"
 cp smoke/comparator/{lakefile.toml,lean-toolchain,Challenge.lean,Solution.lean,config.json} "$d/"
done
printf 'axiom unauthorizedSmokeAxiom : True\ntheorem smoke : True := unauthorizedSmokeAxiom\n' > smoke/offline-negative/Solution.lean
run_fixture() {
 (cd "$1"; systemd-run --user --wait --pipe --collect -p RestrictAddressFamilies=~AF_UNIX -p NoNewPrivileges=yes -E PATH="$PATH" -E ELAN_TOOLCHAIN="$ELAN_TOOLCHAIN" --working-directory="$PWD" /usr/bin/time -v lake env comparator config.json)
}
run_fixture smoke/offline-positive 2>&1 | tee logs/offline-positive.log
grep -F 'nanoda kernel accepts the solution' logs/offline-positive.log
grep -F 'Lean default kernel accepts the solution' logs/offline-positive.log
set +e
run_fixture smoke/offline-negative >logs/offline-negative.log 2>&1
rc=$?
set -e
cat logs/offline-negative.log
test "$rc" != 0
grep -F 'unauthorizedSmokeAxiom' logs/offline-negative.log
test ! -e math/lean/.lake/build
echo "PASS: offline dual-kernel positive fixture and unauthorized axiom rejection; target untouched"
