#!/usr/bin/env bash
set -euo pipefail
umask 077
cd "$HOME"
mkdir -p "$HOME/qp-cosmic/logs" "$HOME/qp-cosmic/tools" "$HOME/qp-cosmic/downloads" "$HOME/.local/bin"
cd "$HOME/qp-cosmic"
exec > >(tee -a logs/setup.log) 2>&1
trap 'rc=$?; printf "setup exit=%s at %s\n" "$rc" "$(date -u +%FT%TZ)" | tee logs/setup-status; exit "$rc"' EXIT
export PATH="$HOME/.local/bin:$HOME/.elan/bin:$HOME/.cargo/bin:$PWD/tools/go/bin:$PATH"
export GIT_TERMINAL_PROMPT=0
printf 'Start: %s\n' "$(date -u +%FT%TZ)"
test "$(id -u)" != 0
uname -a; cat /etc/os-release; nproc; free -h; df -h .
cloud-init status --wait
python3 - <<'PY'
import ctypes, os
libc=ctypes.CDLL(None,use_errno=True)
abi=libc.syscall(444,0,0,1)
print("Landlock ABI",abi,"errno",ctypes.get_errno())
if abi < 4: raise SystemExit("Landlock ABI below 4: stop, not safe to continue")
PY
export XDG_RUNTIME_DIR="/run/user/$(id -u)"
export DBUS_SESSION_BUS_ADDRESS="unix:path=$XDG_RUNTIME_DIR/bus"
systemd-run --user --wait --pipe --collect -p RestrictAddressFamilies=~AF_UNIX -p NoNewPrivileges=yes /usr/bin/python3 -c 'import socket,sys; exec("try:\n socket.socket(socket.AF_UNIX)\nexcept OSError as e:\n print(e); sys.exit(0)\nsys.exit(1)")'
dl() { local url="$1" file="$2" sum="$3"; if [ ! -f "$file" ]; then curl --fail --location --retry 3 "$url" -o "$file.part"; echo "$sum  $file.part" | sha256sum -c -; mv "$file.part" "$file"; fi; echo "$sum  $file" | sha256sum -c -; }
checkout() { local remote="$1" rev="$2" dir="$3"; if [ ! -d "$dir/.git" ]; then git init "$dir"; git -C "$dir" remote add origin "$remote"; fi; if ! git -C "$dir" cat-file -e "$rev^{commit}" 2>/dev/null; then git -C "$dir" fetch --depth=1 origin "$rev"; fi; git -C "$dir" checkout --detach "$rev"; test "$(git -C "$dir" rev-parse HEAD)" = "$rev"; }
elantar=downloads/elan-v4.5.0.tar.gz
dl https://github.com/leanprover/elan/releases/download/v4.5.0/elan-x86_64-unknown-linux-gnu.tar.gz "$elantar" 797beeb1244d07a6887942f85b32b5c03339c5a69adbb24ffa6ca747eb6bd5e4
if ! command -v elan >/dev/null; then tar -xzf "$elantar" -C tools; tools/elan-init -y --default-toolchain none; fi
elan toolchain install leanprover/lean4:v4.34.1
export ELAN_TOOLCHAIN=leanprover/lean4:v4.34.1
lean --version; lake --version; elan --version
dl https://go.dev/dl/go1.26.0.linux-amd64.tar.gz downloads/go1.26.0.tar.gz aac1b08a0fb0c4e0a7c1555beb7b59180b05dfc5a3d62e40e9de90cd42f88235
if [ ! -x tools/go/bin/go ]; then tar xzf downloads/go1.26.0.tar.gz -C tools; fi
export GOTOOLCHAIN=local
checkout https://github.com/Zouuup/landrun.git 68b39a385e2fa545f3c1ff25cdece2e921e590c5 tools/landrun
(cd tools/landrun; CGO_ENABLED=0 go build -mod=readonly -trimpath -o "$HOME/.local/bin/landrun" ./cmd/landrun)
landrun --version
mkdir -p smoke/allowed smoke/denied
printf 'must survive\n' > smoke/denied/protected
landrun --rox / --rw "$PWD/smoke/allowed" -- /bin/sh -c 'printf yes > "$1/ok"; if printf no > "$2/protected"; then exit 99; fi' sh "$PWD/smoke/allowed" "$PWD/smoke/denied"
test "$(cat smoke/allowed/ok)" = yes
test "$(cat smoke/denied/protected)" = 'must survive'
dl https://static.rust-lang.org/rustup/archive/1.28.2/x86_64-unknown-linux-gnu/rustup-init downloads/rustup-init 20a06e644b0d9bd2fbdbfd52d42540bdde820ea7df86e92e533c073da0cdd43c
chmod 700 downloads/rustup-init
if ! command -v rustup >/dev/null; then downloads/rustup-init -y --no-modify-path --profile minimal --default-toolchain none; fi
rustup toolchain install 1.95.0 --profile minimal
checkout https://github.com/ammkrn/nanoda_lib.git 7aa17cf6d5aca6a298db935f5a317076db2d1e25 tools/nanoda
(cd tools/nanoda; cargo +1.95.0 build --release --locked --bin nanoda_bin)
install -m 755 tools/nanoda/target/release/nanoda_bin "$HOME/.local/bin/nanoda_bin"
checkout https://github.com/leanprover/comparator.git d03acab154d269c06e60e4de7e4cc85deebff94b tools/comparator
# The v4.34.0 source tag has no v4.34.1 tag. Build its unchanged sources using
# the project's v4.34.1 patch toolchain, checking the pinned exporter checkout.
(cd tools/comparator; lake build comparator lean4export; test "$(git -C .lake/packages/lean4export rev-parse HEAD)" = 076e8e57707e813375e8f9da8bf989799ace9680; git diff --exit-code -- lake-manifest.json lean-toolchain)
install -m 755 tools/comparator/.lake/build/bin/comparator "$HOME/.local/bin/comparator"
install -m 755 tools/comparator/.lake/packages/lean4export/.lake/build/bin/lean4export "$HOME/.local/bin/lean4export"
# Minimal, separate proof fixture; never compile a target OAI proof in setup.
mkdir -p smoke/comparator
cat > smoke/comparator/lakefile.toml <<'EOF'
name = "qp_smoke"
version = "0.1.0"
[[lean_lib]]
name = "Challenge"
[[lean_lib]]
name = "Solution"
EOF
echo 'leanprover/lean4:v4.34.1' > smoke/comparator/lean-toolchain
echo 'theorem smoke : True := by sorry' > smoke/comparator/Challenge.lean
echo 'theorem smoke : True := True.intro' > smoke/comparator/Solution.lean
cat > smoke/comparator/config.json <<'EOF'
{"challenge_module":"Challenge","solution_module":"Solution","theorem_names":["smoke"],"permitted_axioms":["propext","Quot.sound","Classical.choice"],"enable_nanoda":true}
EOF
(
cd smoke/comparator
systemd-run --user --wait --pipe --collect -p RestrictAddressFamilies=~AF_UNIX -p NoNewPrivileges=yes -E PATH="$PATH" -E ELAN_TOOLCHAIN="$ELAN_TOOLCHAIN" --working-directory="$PWD" /usr/bin/time -v lake env comparator config.json
)
# Retrieve the repository's Lean tree without building its default target.
pin=a2bbc6fd79ca59f967fa6599169d1e688ca75185
if [ ! -d math/.git ]; then
 git init math; git -C math remote add origin https://github.com/openai/math.git
 git -C math config remote.origin.promisor true
 git -C math config remote.origin.partialclonefilter blob:none
 git -C math sparse-checkout init --cone
 git -C math sparse-checkout set lean
 git -C math fetch --depth=1 --filter=blob:none origin "$pin"
 git -C math checkout --detach "$pin"
fi
test "$(git -C math rev-parse HEAD)" = "$pin"
cd math/lean
git show "HEAD:lean/lake-manifest.json" > ../../logs/upstream-lake-manifest.json; cmp -s lake-manifest.json ../../logs/upstream-lake-manifest.json
sha256sum lake-manifest.json lean-toolchain ComparatorChallenges/CosmicCensorship.json OAI/MathematicalPhysics/VacuumCollapse/CosmicCensorship/CosmicCensorship.lean > ../../logs/pinned-sha256.txt
# Lake update is upstream's prescribed prerequisite; fail closed on any drift.
lake update
if ! cmp -s lake-manifest.json ../../logs/upstream-lake-manifest.json; then
 diff -u ../../logs/upstream-lake-manifest.json lake-manifest.json > ../../logs/manifest-drift.diff || true
 echo 'Manifest drift; stop for investigation before cache or verification.'; exit 31
fi
# Only Mathlib cache tooling; do not build OAI or challenge/solution modules.
lake exe cache get
git diff --exit-code -- lake-manifest.json lean-toolchain ComparatorChallenges/CosmicCensorship.json OAI/MathematicalPhysics/VacuumCollapse/CosmicCensorship/CosmicCensorship.lean
test ! -e .lake/build/lib/lean/OAI/MathematicalPhysics/VacuumCollapse/CosmicCensorship/CosmicCensorship.olean
cd ../..
{
 date -u +%FT%TZ; uname -a; cat /etc/os-release; lean --version; lake --version; elan --version; go version; rustc +1.95.0 --version; cargo +1.95.0 --version; landrun --version
 for dir in math tools/landrun tools/nanoda tools/comparator tools/comparator/.lake/packages/lean4export; do printf '%s ' "$dir"; git -C "$dir" rev-parse HEAD; done
 sha256sum "$HOME/.local/bin/"{comparator,lean4export,landrun,nanoda_bin}
 dpkg-query -W
 du -sh math math/lean/.lake tools
 df -h .
} > logs/versions.txt
printf 'READY FOR REVIEW (target proof not run)\n'
