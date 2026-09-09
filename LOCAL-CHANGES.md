# Local Fork Changes

This fork keeps the upstream ComfyUI code at the pinned revision while documenting a local Windows runtime used for Wan video benchmarking.

## Supported launcher

`run.bat` is the only supported launcher for this checkout. It starts the local Python environment, keeps API nodes disabled, uses the migrated runtime directories, and selects SageAttention.

There are no separate SDPA or Comfy Kitchen/Triton launcher profiles. Triton remains installed because SageAttention 2.2.0 uses its Triton implementation on the RTX 3090 Ti path; it is an implementation dependency, not a separate profile.

## SageAttention

- SageAttention 2.2.0 is built locally for the SM86 Windows target.
- The reproducible build and validation procedure is in [SAGEATTENTION-WINDOWS.md](SAGEATTENTION-WINDOWS.md).
- Candidate-only Python additions are listed in [requirements-candidate.txt](requirements-candidate.txt).
- The real-workflow performance benchmark remains a local qualification task.

## Runtime data boundary

The following remain machine-local and are ignored by Git:

- Model files and custom nodes
- User databases, Manager state, logs, and settings
- Input images, output videos/images, temporary files, and imported workflows
- Migration backups, Sage build sources, and local wheel artifacts
- Machine-specific runtime metadata and extra model path configuration

Do not force-add these paths when publishing the fork. Keep personal prompts, source images, generated media, and workflow exports outside the repository history.

## Benchmark intent

The local work compared attention backends and Wan workflows while preserving the preferred 800-pixel long edge. The repository changes here are limited to the launcher, reproducibility notes, and publication boundary; model files and generated results are not part of the fork.
