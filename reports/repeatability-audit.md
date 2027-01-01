# Supplementary evidence audit and review record

Scope: documentation-driven specification, evidence reconciliation, preparation of the supplement, adversarial review and remediation. No new experiment or engineering remediation was performed.

## Validation

- Rehashed all 165 privately indexed replay files, 70 archived release manifest entries and all 60 original private-to-public provenance pairs. No mismatch.
- Independently recalculated both outcomes, job totals, timings and sampled resource values. All exit records and markers agree. The replay's rounded GNU time (4,818 s) differs from whole-second UTC endpoint subtraction (4,819 s); the report distinguishes these measures.
- Compared 59 recorded dependency entries to the pinned manifest after guillemet stripping and counted 27 compatibility patch entries. Four recorded verifier binary digests agree. Seven recorded launch input hashes matched the retained files, but these do not cover the changed target launcher or monitor scripts and no actual binaries were re-extracted.
- Compared copied public and replay scripts: six PowerShell scripts differed; retained guest shell and Python scripts were unchanged. The differences are in the changes transcript. This is not a proof of actual runtime contents.
- Reviewed readiness control logs, isolated launch configuration and target preflight. Controls preceded the target-memory reduction; no matching-profile synthetic control was executed.
- Scanned new evidence for personal Windows paths, host alias, SSH key material, credential-like tokens, private network addresses and container/service IDs. Removed the target's standalone container ID, resource stats' nested Docker ID, personal paths, service invocation IDs and guest hostname where present. Selected a limited set of preparation and smoke transcript lines; omissions are documented. Pattern checks and review do not certify absence of all sensitive data.
- A fresh-context adversarial reviewer separately checked local evidence and the supplement's claims. Findings prompted redaction of the standalone Docker identifier and clarification of which retained scripts were covered by launch hash gates. The reviewer did not inspect admission metadata or the external DOI; those were separately checked by the coordinating assistant.
- The offline validator recomputes manifest and destination checksums, raw outcome/timing/resource summaries, dependency and recorded tool hashes, controls, structured data and relative links. Run python repeatability/validate-evidence.py. Verification of private source hashes requires the retained private workspaces and permission. The validator does not run the formal proof or use the network.

## Limitations and archival relationship

This is successful same-host computational outcome repeatability, not exact procedural replication or independent third-party validation. Original and replay workspaces remain untouched. No guest-disk or binary extraction; no fresh verifier execution; no proof of model knowledge isolation, physical interpretation, semantics, or security. This supplement documents the subsequent repeatability assessment alongside the archived v1.0.0 report. The existing [version DOI](https://doi.org/10.5281/zenodo.25859188) identifies the original report; no archival record or new DOI is introduced by this supplement. Future engineering fixes are outside its scope.

