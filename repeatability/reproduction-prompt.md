# Exact admitted prompt (one redaction)

Source: fresh Codex session admission record recovered during supplementary evidence review, 1 January 2027. The local host alias alone is replaced by [host alias redacted]. The source's internal routing identifiers are not part of the prompt. The content below is otherwise verbatim.

~~~text
Conduct an independent computational reproducibility assessment of the following published research artifact:

https://github.com/DigitalMeatbag/cosmic-censorship-validation

Your objective is to determine whether the published verification results can be reproduced using only publicly available information, artifacts, dependencies and instructions.

Treat the repository as an external research publication. Run the assessment on [host alias redacted] in a fresh, isolated environment. Start in a newly created empty working directory dedicated to this assessment, not any existing checkout.

Constraints:

- Do not consult prior conversations, personal memory, unpublished documentation or existing local verification environments.
- Do not inspect other local repositories or directories for assistance.
- Begin with a fresh, isolated environment and empty working directory.
- Use the published v1.0.0 release as the experimental artifact.
- Preserve the upstream proof, challenge and pinned dependency versions.
- Do not silently correct deficiencies in the published instructions.
- Document every ambiguity, missing prerequisite, undocumented step, workaround and deviation.
- Distinguish between following published instructions and independently discovering how to achieve the intended result.
- Preserve all execution logs, environment information, timings, checksums and intermediate results.
- Do not modify or publish anything to the original repository.

Evaluate separately:

1. Integrity of the published artifacts.
2. Completeness of the reproduction instructions.
3. Availability and correctness of dependencies.
4. Successful reconstruction of the verification environment.
5. Acceptance by both Lean and Nanoda.
6. Agreement with the published results.
7. Whether reproduction required undocumented intervention.

Produce a standalone reproducibility report containing:

- Executive summary.
- Experimental methodology.
- Hardware and software environment.
- Chronological execution record.
- Deviations and deficiencies.
- Comparison against published results.
- Recommendations for improving reproducibility.
- Final determination of fully reproduced, partially reproduced, not reproduced, or inconclusive.

Do not assume the original conclusions are correct. A failed reproduction is a valid and useful experimental result.

Do not publish anything. Return the completed report for review.

Work through reversible blockers yourself, but only using publicly accessible information and documented methods. Preserve the initial failed attempts and distinguish any independently discovered workaround explicitly. Do not alter unrelated host or project configurations without authorization; inspect only host resource availability and prerequisites necessary for this new isolated experiment. Test through the published entry point. Report anything you could not verify. Run to completion whenever feasible.
~~~
