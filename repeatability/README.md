# Replay evidence

This folder contains only the reviewed supplementary evidence. The original report and local indexed evidence remain private and unchanged. Paths in provenance are relative to the private replay root rather than absolute local paths.

- target/: full target output, timing and exit records (with only listed redactions if applicable).
- environment/: source pin/dependency/toolchain records, launch metadata, isolation and raw telemetry; resource stats remove the Docker ID and use parsed nested JSON.
- controls/: offline readiness records and separate positive and negative fixtures.
- orchestration/: local configuration differences, manual completion script, and selected execution records.
- reproduction-prompt.md: admitted instruction, one host alias redacted.
- source-identities.json: recomputed input hashes and cross-check counts.
- provenance.json: private source path, original hash, derivative path/hash and transformation per copied file. No byte identity claim for rewritten data.

Excluded: private VM images and seed, SSH material and known_hosts, host inventory and broad host audit transcripts, private assessment report, internal conversation identifiers, upstream source copies (canonical repository reachable via pinned revision), redundant staged release files, and the private full integrity index. Target stdout/stderr carry build warnings and acceptance markers; isolation limits are not suppressed. Selected preparation/host smoke excerpts are explicitly partial. The 165 private indexed entries were rehashed before drafting (excluding the index itself, Git internals, keys and images as in the retained assessment). Original raw records remain on the source host. Public replay evidence does not independently authenticate historical source records.

See the [review record](../reports/repeatability-audit.md) for the evidence quality checks and unresolved matters. Human publication decision follows review.

See [offline validator](validate-evidence.py). The target launcher log also redacts its standalone Docker ID.
