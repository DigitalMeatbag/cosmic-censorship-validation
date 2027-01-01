# Repeatability Assessment of the Independent Dual-Kernel Verification of OpenAI's Cosmic Censorship Formalization

**Anthony Vargo · Quantum Pineapple LLC**  
**ORCID:** [0009-0003-6273-5176](https://orcid.org/0009-0003-6273-5176)  
**Experiment date:** 1 January 2027 UTC  
**Status:** supplementary manuscript prepared for human review; not a new archived publication.  
**Related publication:** [Independent Dual-Kernel Verification of OpenAI's Cosmic Censorship Formalization, v1.0.0](https://doi.org/10.5281/zenodo.25859188).

## Abstract

Can a fresh-context software agent, given the publicly archived verification procedure and results but not the original private working environment or conversation, reconstruct the environment and repeat the published computational outcome on the same host? In a second, separately prepared offline execution of the unmodified CosmicCensorship Comparator challenge at OpenAI's pinned revision, both Lean and Nanoda accepted the supplied solution and Comparator returned zero. The original run took 4,617 s and the replay 4,818 s by GNU time. Both reported identical Lake build job totals. The replay used a different local Docker namespace and a smaller guest-memory allocation; synthetic controls preceded the memory reduction. This is successful outcome repeatability under changed operational conditions, not exact procedural replication, third-party reproduction, mathematical derivation, semantic review or physical validation.

## Research question and relationship to the archive

This is a supplementary assessment of the single formal challenge reported in [the original verification report](verification-report.md), not an amendment to its historical evidence or a new proof. The replay used the public [v1.0.0 tag](https://github.com/DigitalMeatbag/cosmic-censorship-validation/tree/v1.0.0) at commit `d119d0d99d879b5d8620a8a81b512d89662199dd`. Its archived DOI identifies that publication, not this supplement. No priority, peer review, sponsorship or endorsement claim is made.

The replay agent's acceptance criterion was the distinct positive messages from both kernels, a zero Comparator exit, passed integrity checks, readiness controls and preserved isolation. The published outputs and expected results were accessible to the agent. The fresh Codex session was admitted with no parent conversation copied into its context; the prompt instructed it not to consult personal memory, earlier conversations, unrelated directories or the original verification environment. The retained logs are consistent with a new workspace, public release checkout, public dependency acquisition, fresh guest and new SSH identity. Admission and the logs do not independently prove the model had no other latent knowledge, or that all of its actions were exhaustively recorded. The physical host and Docker engine were shared; no claim is made that base layers had never existed in that engine. The exact admitted prompt is in [the prompt record](../repeatability/reproduction-prompt.md), with only the local host alias redacted.

The source theorem was `OAI.MathematicalPhysics.VacuumCollapse.CosmicCensorship.cosmicCensorship`, in [openai/math at a2bbc6fd79ca59f967fa6599169d1e688ca75185](https://github.com/openai/math/tree/a2bbc6fd79ca59f967fa6599169d1e688ca75185). The pinned JSON configures Nanoda and permits `propext`, `Quot.sound` and `Classical.choice`. The experiment concerns the configured formal statement and supplied proof only.

## Evidence reconciliation

The present evidence-review pass rehashed all 165 indexed private replay entries against the retained index and all 70 archived release manifest entries against the fresh release checkout. It directly rehashed all 60 original private-to-public evidence provenance pairs against the original verification workspace and published package; all matched. The release manifest hash and the five separately retained upstream-file digests agree with the original published pin/provenance records ([source identities](../repeatability/source-identities.json)). The fifth digest is for the trusted challenge statement; it was retrospective for the original run. The replay agent reported separately measuring that statement inside the prepared VM; the retained upstream copy supports source identity, but this supplementary review did not extract the statement from the VM disk or rerun the guest. No contemporaneous in-guest fifth hash is asserted without a distinct measurement record.

Both runs' dependency audit files, manifests and four pinned input hashes agree byte for byte. Parsing the replay's recorded dependency audit against the manifest yields 59 matching revisions after stripping Lean guillemet quotation from package names, as the published audit does. There are 27 entries with a recorded compatibility patch; logs report reverse checking all 27. This is not proof of absence of extra edits in patched packages. The recorded hashes of Comparator, Lean4Export, Landrun and Nanoda match between original, replay preparation and replay readiness records; the target wrapper reports all four hash gates passed. Actual binaries were not extracted and separately rehashed in this review. All seven replay launch-input hash entries matched retained local files. These entries cover the fixed guest verification wrapper, offline script, two VM launch shell scripts, pinned input list, manifest and dependency audit; they do not cover the changed phase-ii PowerShell launcher or monitor scripts. The retained local orchestration differences were checked retrospectively, not as a contemporaneous hash gate. The published VM shell and Python scripts compare byte-for-byte against the copies from the replay; differences occur in six PowerShell orchestration files only, as recorded in the [changes transcript](../repeatability/orchestration/changes.txt) and [target launcher diff](../repeatability/orchestration/launch.diff). This establishes identity of the retained guest scripts and recorded gates, not an exhaustive attestation of runtime guest contents. Original private evidence and the replay workspace were not modified and neither experiment was rerun.

## Environment and isolation

Both runs used the same physical Windows 11 Pro AMD Ryzen 9 7950X3D workstation (16 cores, 32 logical threads; 66,213,240 KiB visible RAM), Docker Desktop under WSL2, QEMU q35/KVM with host CPU and Ubuntu 24.04.5 LTS (Linux 6.8.0-155-generic x86-64). The recorded Docker engine capacity was 56,855,666,688 bytes and 32 logical CPUs. The replay's preparation allocation was 12 vCPUs / 22,000 MiB and 72 GiB sparse parent; the synthetic offline readiness guest was 16 vCPUs / 50,000 MiB. The target used 28 vCPUs / 32,768 MiB assigned (32,859,044 KiB usable), no guest swap and a 100 GiB sparse overlay, versus 28 vCPUs / 50,000 MiB (50,178,968 KiB usable) originally. The replay launcher cap was 34 GiB and 30 CPU quota; no GPU was allocated. See the [launch profile](../repeatability/environment/launch-profile.json) and [guest profile](../repeatability/environment/guest-profile.txt).

Lean 4.34.1, Lake 5.0.0-src+5045d00, Elan 4.5.0, Go 1.26.0 and Rust/Cargo 1.95.0 were recorded. Comparator v4.34.0 source was built against Lean 4.34.1; its commit, exporter, Landrun, Nanoda and package revisions are in [versions](../repeatability/environment/versions.txt) and the [dependency audit](../repeatability/environment/dependency-audit.json). Apt repositories and external caches remain live sources. A successful pin/binary check does not guarantee identical future builds.

The stored [container configuration](../repeatability/environment/container-hostconfig.json) shows network mode none, no published ports, nonprivileged operation, capability drop ALL and no-new-privileges, and KVM passed to the launcher. The supplied guest scripts configure restricted QEMU networking and non-root verification with systemd AF_UNIX denial. The offline readiness log records Landlock ABI 4, successful allowed write, protected write denial, blocked egress (errno 101), AF_UNIX denied (97), positive tests and unauthorized axiom rejection. The target preflight repeated AF_UNIX denial, input checks and absent root build directory. Landlock ABI 4 does not implement newer ioctl, pathname UNIX socket, UDP, abstract UNIX socket and signal-scoping restrictions; these warnings remain in [stderr](../repeatability/target/stderr.txt). These observations are not a security proof. Connected preparation was not offline. The launcher bind-mounted its dedicated workspace, not a shared host filesystem in the verification guest. The shared engine and common infrastructure are correlated sources of failure.

## Chronological execution record (UTC)

| Time | Observed activity |
|---|---|
| 06:53–06:55 | Created fresh workspace, checked public release, encountered fixed-name collisions, built launcher with pull/no-cache and started fresh preparation guest. |
| 06:55–07:04 | Connected preparation, pinned tools/dependencies, positive fixture and cache retrieval; READY FOR REVIEW; manual Step 2 copied logs and shut down baseline guest. |
| 07:05–07:06 | Offline larger-memory readiness: two positive fixtures accepted by both kernels, unauthorized axiom rejected, write and egress controls passed; target build absent. |
| 07:06:43 | Target launcher started with a reduced memory allocation; monitored host and launcher resource use. |
| 07:07:24 | Target verification started after gate checks. |
| 08:27:43 | Target wrapper completed and copied evidence; both kernel markers present. |
| 08:27:48 | Guest shutdown and container exit zero; baseline metadata unchanged (not a whole-disk hash). |

Supporting records: [preparation completion](../repeatability/orchestration/complete.log), [readiness](../repeatability/controls/resize-smoke-48g.log), [target wrapper](../repeatability/environment/verification-wrapper.log), [launcher events](../repeatability/environment/launcher-events.log), [final state](../repeatability/environment/container-final-state.json). The timeline includes the replay agent's reported workspace preparation and not a complete shell replay transcript.

## Quantitative comparison

These values were independently recomputed from the retained target streams, exit records, GNU time files and telemetry, not copied from the narrative reports. See [structured results](repeatability-results.json), the original [raw logs](../logs/verify-20270101T040741Z/stdout.txt), the replay [stdout](../repeatability/target/stdout.txt), [GNU time](../repeatability/target/time.txt), [resource samples](../repeatability/environment/resource-samples.jsonl) and [highwater samples](../repeatability/environment/launcher-highwater-samples.jsonl).

| Measure | Original | Fresh replay |
|---|---:|---:|
| Lean / Nanoda | accepted / accepted | accepted / accepted |
| Comparator / wrapper / container exit | 0 / 0 / 0 | 0 / 0 / 0 |
| Challenge / solution Lake job totals | 8,924 / 13,218 | 8,924 / 13,218 |
| GNU wall s | 4,617 | 4,818 |
| Whole-second UTC end minus start s | 4,617 | 4,819 |
| User / system CPU s | 43,014.12 / 6,684.12 | 43,858.89 / 6,528.55 |
| CPU hours (sum of user and system, rounded) | 13.805 | 13.997 |
| GNU time max resident set (KiB) | 22,255,516 | 22,207,432 |
| Launcher cgroup observed high-water (bytes) | 51,415,040,000 | 34,709,917,696 |
| QEMU observed VmHWM (KiB) | 49,702,096 | 33,661,728 |
| Resource / highwater samples | 77 / 153 | 79 / 161 |
| Maximum sampled memory fail count | 0 | 0 |
| Minimum sampled host available physical (KiB) | 495,080 | 1,539,240 |
| Minimum sampled host free virtual memory proxy (KiB) | 345,816 | 611,996 |
| Minimum sampled host disk free (bytes) | 63,790,022,656 | 25,048,518,656 |
| Maximum sampled WSL RSS (bytes) | 53,709,533,184 | 48,680,787,968 |
| Container OOM kill flag | false | false |
| Offline positive fixture times (s) | 2.13 / 2.05 | 2.06 / 1.84 |
| Unauthorized axiom negative fixture time (s), exit | 2.00, 1 | 1.71, 1 |

The difference in rounded GNU time is 201 seconds (4.35% of the original time); the replay systemd reports 4,818.421 s and the UTC endpoints have whole-second precision. GNU maximum RSS measures a process high-water, not total guest memory; the cgroup measure and QEMU VmHWM are distinct. The systemd reported peak of 256 KiB is implausibly low compared with GNU time and is not used for peak-memory inference. Sampled extrema may be missed, and the host free virtual-memory counter is only a commitment proxy. Equal Lake job totals include dependencies and do not establish identical compilation traces. No causal claim about timing or memory differences is warranted. The observed headroom was tight; no minimum resource requirement or performance equivalence is established.

The two replay offline positives occurred at 50,000 MiB and 16 vCPUs before the subsequent 32,768 MiB target; no matching-profile synthetic rerun was performed. Target preflight and both acceptance markers nevertheless passed. The negative fixture demonstrates rejection of that unauthorized axiom, not universal rejection of malicious inputs. The expected challenge-statement sorry warning is not evidence of an accepted sorry in the supplied solution.

## Interventions, deficiencies and threats to validity

- Fixed Docker names collided with stopped containers. Retained PowerShell differences show a new run namespace in setup, smoke, offline, target and monitor files; existing objects were left alone per the replay record. Setup requested pull and no build cache; shared content-addressed layers could still be reused. The manual Step 2 was transcribed to a separate completion script. No full failed attempt or proof retry is indicated.
- The target launcher changed the guest allocation from 50,000 to 32,768 MiB, retaining the extra outer allowance and checks. This was a resource-headroom decision made after larger-profile controls; no matching-profile control followed. At target preparation launch free disk was 57,804,034,048 bytes vs 107,332,108,288 originally; recorded free virtual memory was 21,362,244 KiB. These are observations, not sizing guarantees.
- The runbook's Step 2 requires manual extraction; fixed names require intervention; the verify-proof.sh comment points to the stale offline path while Step 4 specifies the target launcher. The setup comment describes private tmpfs without an explicit tmpfs mount. These are genuine documentation/orchestration deficiencies. No guest-script or verification-input changes were required.
- Initial comparison of raw quoted package identifiers produced apparent name mismatches; canonical guillemet stripping resolves them. Dynamic packages/caches and example host assumptions may fail later. Neither suppressed SSH retry details nor every tool action is recoverable. No complete unchanged, literal end-to-end procedure execution was demonstrated.
- Same human-directed project, hardware, Docker engine, shared verifier machinery, public expected results, two nonrandomized invocations, changed memory and nonmatching synthetic profiles limit generalization. The exercise does not independently authenticate the private historical run, validate formal definitions or physical interpretation, establish kernel/exporter soundness, review the underlying mathematics or show third-party replication.

## Recommendations and publication disposition

Separate archival scripts from a new user-facing runbook; make namespace and resources explicit, automate the manual completion step, correct stale commentary, test name collisions and matching-profile synthetic controls, improve disk/commit estimates and key storage, add trusted statement hash gate, preserve dependency availability and provide machine-readable outcome validation. These are recommendations, not implemented fixes. No additional full verification run is authorized or needed for this manuscript.

Recommend supplementary material in the existing GitHub repository after human review. Preserve v1.0.0, its DOI and the original historical report unchanged. A Zenodo version is appropriate only if deliberately publishing an expanded archived edition ([record versions](https://help.zenodo.org/docs/deposit/manage-versions/), [file management](https://help.zenodo.org/docs/deposit/manage-files/)); a distinct, related record may be justified if the supplementary study/data merit independent citation and durable archival access, with an IsSupplementTo relation and its own DOI, not the original DOI ([metadata relations](https://help.zenodo.org/docs/vcs/describe-software/zenodo-json/)). Avoid unnecessary duplicate publication. The existing version DOI resolves to the original report; [DataCite](https://api.datacite.org/dois/10.5281/zenodo.25859188) links it to concept DOI 10.5281/zenodo.25859187. No publication, release, or DOI action has been taken.

## AI assistance and responsibilities

Anthony Vargo directed the original verification and instructed a fresh Codex session to attempt the same published procedure without private prior context. The agent executed the replay, selected and documented operational adaptations, and wrote the private assessment. AI assistance also reconciled stored evidence and prepared this supplement. The human author is responsible for methodological scope, attribution, accuracy, review and publication decisions; the kernel decisions are recorded tool outputs, not model judgments. The original upstream authors retain credit for the paper and proof. This draft awaits human approval; it is not evidence of human peer review.

## Evidence inventory

[Evidence README](../repeatability/README.md) describes retained sources, provenance and selection. [Per-file provenance](../repeatability/provenance.json) records pre- and post-transformation SHA-256 and private workspace-relative source paths, allowing an authorized holder to check traceability. Transformed files are not byte-identical; untransformed files are identified as exact. The repository manifest covers the new supplement and original published materials. See also the [supplementary evidence audit](repeatability-audit.md) and [offline validation utility](../repeatability/validate-evidence.py). Private VM images, SSH keys, host transcripts, host identifiers and unrelated data are not included. Co-distributed hashes establish consistency, not independent authentication. Original experimental records remain unchanged. No computational run was performed for this supplement.

**Determination:** successful fresh-context, same-host repeatability of the specified dual-kernel computational outcome, with documented operational interventions; exact procedural replication, third-party reproduction and mathematical/physical validation remain unestablished.
