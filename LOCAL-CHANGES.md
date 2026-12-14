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

## ONNX Runtime GPU (DWPose)

- Torch is `2.9.1+cu130`, but `onnxruntime-gpu` 1.23.2 is a CUDA 12 build. CUDA 13 ORT wheels exist only for Python 3.11+, and this venv is Python 3.10.
- `run.bat` prepends the venv's `nvidia\*\bin` CUDA 12 runtime folders (cuBLAS, cudart, cuFFT, cuRAND, NVRTC, nvJitLink) to `PATH` so ORT's `CUDAExecutionProvider` loads. cuDNN is intentionally left out; ORT shares torch's already-loaded cuDNN 9.
- The startup warning `PyTorch 2.9.1+cu130 does not support CUDA 12.x` comes from the DWPose node and is expected; it does not mean ORT fell back to CPU.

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
