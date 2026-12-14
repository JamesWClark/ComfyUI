# Local Fork Changes

This fork keeps the upstream ComfyUI code at the pinned revision while documenting a local Windows runtime used for Wan video benchmarking.

## Supported launcher

`run.bat` is the only supported launcher for this checkout. It starts the local Python environment, keeps API nodes disabled, uses the migrated runtime directories, and selects SageAttention.

There are no separate SDPA or Comfy Kitchen/Triton launcher profiles. Triton remains installed because SageAttention 2.2.0 uses its Triton implementation on the RTX 3090 Ti path; it is an implementation dependency, not a separate profile.

## Python environment

- `run.bat` uses `.venv313` (CPython 3.13.13 from uv, at `%APPDATA%\uv\python\cpython-3.13-windows-x86_64-none`). The previous Python 3.10 `.venv` is kept, unused, for rollback: point `run.bat` back at `.venv\Scripts\python.exe`.
- Both venvs are isolated from Forge. Forge's venv and the old `.venv` share the system `C:\Program Files\Python310` base install, which must not be modified or removed.
- `.venv313` mirrors the 3.10 package set at the same pins (installed with `--no-deps`, because `qwen-tts` pins `accelerate`/`transformers` versions that other nodes have already moved past). Packages that differ:
  - Python 3.13-only additions: `standard-aifc`, `standard-sunau` (replacing modules removed from the standard library, used by librosa/audioread) and `ultralytics-platform`.
  - `nvidia-*-cu12` runtime packages are no longer installed.
  - `sageattention` and `onnxruntime-gpu` are now prebuilt public wheels (below).
- Expected `pip check` output is limited to the existing `qwen-tts` pins and its unused `gradio`/`onnxruntime` extras.

## SageAttention

- SageAttention 2.2.0 is installed from woct0rdho's prebuilt Windows wheel `sageattention-2.2.0+cu130torch2.9.1.post6-cp310-abi3-win_amd64.whl` ([v2.2.0-windows.post6](https://github.com/woct0rdho/SageAttention/releases/tag/v2.2.0-windows.post6)). It is ABI3, so it covers Python 3.10+, and must match torch 2.9.1 + cu130.
- The earlier local build procedure is kept for reference in [SAGEATTENTION-WINDOWS.md](SAGEATTENTION-WINDOWS.md); it only applies to the legacy 3.10 `.venv`.
- Candidate-only Python additions are listed in [requirements-candidate.txt](requirements-candidate.txt).
- The real-workflow performance benchmark remains a local qualification task.

## ONNX Runtime GPU (DWPose)

- `onnxruntime-gpu` 1.31.0 is the CUDA 13 build from the `onnxruntime-cuda-13` feed (`https://aiinfra.pkgs.visualstudio.com/PublicPackages/_packaging/onnxruntime-cuda-13/pypi/simple/`). The PyPI default build targets CUDA 12 and must not replace it; install it with `--no-deps`.
- The CUDA 13 build has no cuDNN of its own and uses torch's bundled cuDNN 9. ComfyUI always imports torch first, so the CUDA provider loads inside ComfyUI; a standalone script must `import torch` before creating an ORT session.
- No `PATH` changes are needed, and the DWPose `does not support CUDA 12.x` startup warning no longer appears.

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
