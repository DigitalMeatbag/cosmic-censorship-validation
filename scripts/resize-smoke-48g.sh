#!/usr/bin/env bash
set -euo pipefail
test "$(id -u)" != 0
cd "$HOME/qp-cosmic"
export PATH="$HOME/.local/bin:$HOME/.elan/bin:$PATH"
export ELAN_TOOLCHAIN=leanprover/lean4:v4.34.1
export XDG_RUNTIME_DIR="/run/user/$(id -u)"
export DBUS_SESSION_BUS_ADDRESS="unix:path=$XDG_RUNTIME_DIR/bus"
exec > >(tee logs/resize-smoke-48g.log) 2>&1
date -u +%FT%TZ
uname -r; nproc; free -h; df -h /
awk '/^MemTotal:/ { print "Guest memory GiB:", $2/1048576; if($2<47*1048576) exit 1 }' /proc/meminfo
test "$(nproc)" = 16
python3 - <<'PY'
import ctypes
libc=ctypes.CDLL(None,use_errno=True)
abi=libc.syscall(444,0,0,1)
print("Landlock ABI",abi)
assert abi >= 4
PY
mkdir -p smoke/resize-allowed smoke/resize-denied
printf 'must survive\n' > smoke/resize-denied/protected
landrun --rox / --rw "$PWD/smoke/resize-allowed" -- /bin/sh -c 'printf yes > "$1/ok"; if printf no > "$2/protected"; then exit 99; fi' sh "$PWD/smoke/resize-allowed" "$PWD/smoke/resize-denied"
test "$(cat smoke/resize-allowed/ok)" = yes
test "$(cat smoke/resize-denied/protected)" = 'must survive'
echo 'PASS: Landrun allow and deny'
lean --version; lake --version; elan --version; landrun --version
grep -E '^([0-9a-f]{64})  /home/verifier/\.local/bin/(comparator|lean4export|landrun|nanoda_bin)$' logs/versions.txt > logs/resize-binary-hashes.txt
test "$(wc -l < logs/resize-binary-hashes.txt)" = 4
sha256sum -c logs/resize-binary-hashes.txt
cp logs/dependency-audit.json logs/resize-prior-dependency-audit.json
python3 "$HOME/audit-dependencies.py" | tee logs/resize-dependency-audit-summary.txt
cmp logs/resize-prior-dependency-audit.json logs/dependency-audit.json
echo 'PASS: Dependency audit identical to original'
(cd math/lean; lake exe cache get; test ! -e .lake/build; git diff --exit-code) 2>&1 | tee logs/resize-cache-check.log
grep -F 'Already decompressed 8908 file(s)' logs/resize-cache-check.log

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
mkdir -p smoke/resize-positive smoke/resize-negative
for d in smoke/resize-positive smoke/resize-negative; do
 test ! -e "$d/.lake"
 cp smoke/comparator/{lakefile.toml,lean-toolchain,Challenge.lean,Solution.lean,config.json} "$d/"
done
printf 'axiom unauthorizedSmokeAxiom : True\ntheorem smoke : True := unauthorizedSmokeAxiom\n' > smoke/resize-negative/Solution.lean
run_fixture() {
 (cd "$1"; systemd-run --user --wait --pipe --collect -p RestrictAddressFamilies=~AF_UNIX -p NoNewPrivileges=yes -E PATH="$PATH" -E ELAN_TOOLCHAIN="$ELAN_TOOLCHAIN" --working-directory="$PWD" /usr/bin/time -v lake env comparator config.json)
}
run_fixture smoke/resize-positive 2>&1 | tee logs/resize-positive.log
grep -F 'nanoda kernel accepts the solution' logs/resize-positive.log
grep -F 'Lean default kernel accepts the solution' logs/resize-positive.log
set +e
run_fixture smoke/resize-negative >logs/resize-negative.log 2>&1
rc=$?
set -e
cat logs/resize-negative.log
test "$rc" != 0
grep -F 'unauthorizedSmokeAxiom' logs/resize-negative.log
test ! -e math/lean/.lake/build
echo "PASS: offline dual-kernel positive fixture and unauthorized axiom rejection; target untouched"

mkdir -p smoke/resize-positive-second
test ! -e smoke/resize-positive-second/.lake
cp smoke/comparator/{lakefile.toml,lean-toolchain,Challenge.lean,Solution.lean,config.json} smoke/resize-positive-second/
run_fixture smoke/resize-positive-second 2>&1 | tee logs/resize-second-positive.log
grep -F 'nanoda kernel accepts the solution' logs/resize-second-positive.log
grep -F 'Lean default kernel accepts the solution' logs/resize-second-positive.log
(cd math/lean; git diff --exit-code; sha256sum -c ../../logs/pinned-sha256.txt; test ! -e .lake/build)
echo "PASS: resized 48-GiB readiness; no target proof compilation"
