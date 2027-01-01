# Environment and provenance

- versions.txt: measured versions, four verifier binary checksums, package inventory.
- upstream-lake-manifest.json: byte-exact upstream lockfile.
- pinned-sha256.txt: original run-time hashes of manifest, Lean toolchain, challenge JSON and solution. This file is an exact evidence copy.
- trusted-challenge-provenance.json: separately recorded retrospective SHA-256 and Git blob identity of the trusted upstream challenge statement.
- dependency-audit.json / dependency-audit-summary.txt: per-package pins, tracked diff hashes, upstream patch checks and lexical import estimates.
- launch-profile.json / guest-profile.txt: measured final host and guest resource profile.
- container-hostconfig.json: original container configuration with host mount source replaced by a placeholder.
- backing-chain.json / container-final-state.json: recorded overlay configuration and container exit (no OOM).
- launch-input-hashes.csv: original launch-input digests with relative workspace paths.
- artifact-provenance.json: source relative paths, published relative paths, original and reviewed-file checksums, copy or redaction mode. "exact" means byte-for-byte identical. "hostconfig" means host mount path replaced and JSON reserialized. "paths" means absolute host paths made relative and CSV reserialized.

The 54GB WSL2 memory cap, 28 vCPUs, 50,000 MiB guest memory and 100 GiB disk describe the successful attempt, not guaranteed minimums. The WSL2 configuration is recorded rather than applied by reproduction scripts. The launcher base image digest is pinned in scripts/Dockerfile; observed built image ID sha256:5bfa765887359b2cc24ff561cebf23b6c1d641e4f9832d04c62a75b13794044f. The Ubuntu cloud image hash and release URL are specified in scripts/init-vm.sh.

Original source proof, challenge, and dependency code remain upstream; no source changes or private credentials are included here. A fresh build may resolve different distribution packages and produce different hashes. Read the report for isolation limits.
