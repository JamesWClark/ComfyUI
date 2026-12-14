# SageAttention 2.2.0 Windows Build

> **Superseded for the current runtime.** `run.bat` now uses `.venv313` (Python 3.13), which installs woct0rdho's prebuilt ABI3 wheel `sageattention-2.2.0+cu130torch2.9.1.post6-cp310-abi3-win_amd64.whl` instead of a local build; see [LOCAL-CHANGES.md](LOCAL-CHANGES.md). On `.venv313` it passed the same FP16/BF16 smoke test (FP16 mean absolute error versus SDPA 0.000425, max 0.006348) and the `--quick-test-for-ci` startup with `Using sage attention`. The procedure below is kept for the legacy Python 3.10 `.venv` and for rebuilding if a matching prebuilt wheel is ever unavailable.

This fork uses a locally built SageAttention wheel because the project does not publish an official Windows wheel matching this runtime.

## Runtime Baseline

- Original Sage qualification: ComfyUI 0.34.2 at `169fcf35a2fc163fec31338b816503ddac0d3fcf`
- Current merged checkout: ComfyUI 0.45.0 at `4397cf3afa91a15718baf4d58c860ab2b709e2bf` (comfy-kitchen 0.2.41, comfy-aimdo 0.6.0); startup quick-test passes with `Using sage attention`, and the real-workflow benchmark remains pending.
- Python: 3.10.11, 64-bit
- PyTorch: 2.9.1+cu130
- Triton for Windows: 3.5.1.post24
- CUDA Toolkit: 13.0.88
- Visual Studio: 2022 Community, MSVC 14.44.35207, x64 tools
- GPU: NVIDIA GeForce RTX 3090 Ti, compute capability 8.6
- SageAttention: 2.2.0 at `eb615cf6cf4d221338033340ee2de1c37fbdba4a`

Forge is not involved in this build. Its bundled CUDA runtime does not provide `nvcc`, headers, or development libraries, and its environment must remain unchanged.

## Preserved Artifact

The qualified wheel is:

```text
wheels\sageattention-2.2.0-cp310-cp310-win_amd64.whl
```

Current SHA-256:

```text
9D38465F3BF21D5DF11E3E410EE76A0B2539C984A649F6531E6BF97B379C86ED
```

Wheel ZIP timestamps change on each rebuild, so a newly rebuilt wheel can have a different whole-file hash even when its compiled contents and inputs are equivalent. Update `candidate-runtime.json` only after validating the rebuilt artifact.

## Prerequisites

Install the complete CUDA Toolkit 13.0 side by side with any older toolkit. Normal Forge inference continues using the CUDA runtime bundled with its Torch installation.

The CUDA installer can stall while installing Nsight Visual Studio Edition when Visual Studio is open. Nsight is not needed to build SageAttention. A custom CUDA installation may omit Nsight, the display driver, and GeForce Experience while retaining the CUDA compiler and development components.

The candidate build dependencies are pinned in `requirements-candidate.txt`:

```text
triton-windows==3.5.1.post24
ninja==1.13.2
wheel==0.48.0
```

## Obtain the Source

The default builder expects the source at `sage-build\SageAttention`:

```powershell
git clone --branch v2.2.0 --depth 1 https://github.com/thu-ml/SageAttention.git .\sage-build\SageAttention
git -C .\sage-build\SageAttention rev-parse HEAD
```

The commit must be:

```text
eb615cf6cf4d221338033340ee2de1c37fbdba4a
```

The builder rejects another commit. A different source directory can be passed as its first argument.

## Build

Run:

```powershell
build-sage-wheel.bat
```

The script performs these required setup steps:

1. Resets an oversized inherited `PATH` before calling `vcvars64.bat`. Without this, a long-lived VS Code terminal produced `The input line is too long`.
2. Activates the Visual Studio 2022 x64 compiler environment.
3. Sets `DISTUTILS_USE_SDK=1` and `MSSdk=1`. Without these, PyTorch rejects the already-active Visual C++ environment.
4. Pins `CUDA_HOME` and `CUDA_PATH` to CUDA 13.0. This is necessary because the existing VS Code process can retain the old CUDA 11.8 values after CUDA 13.0 is installed.
5. Sets `TORCH_CUDA_ARCH_LIST=8.6` so the wheel targets the RTX 3090 Ti instead of compiling unrelated GPU architectures.
6. Sets `NVCC_APPEND_FLAGS=-DUSE_CUDA`. Without `USE_CUDA`, CUDA 13's MSVC host pass enters a known-broken branch in PyTorch's `compiled_autograd.h` and fails with `error C2872: 'std': ambiguous symbol` while compiling `fused.cu`.
7. Limits build parallelism with `MAX_JOBS=4` and `EXT_PARALLEL=1`.
8. Cleans prior build output, creates the wheel, and moves it into `wheels` without retaining a second wheel in the source tree.

No SageAttention source patch is required. The Windows compatibility adjustment is supplied through the supported `NVCC_APPEND_FLAGS` environment variable.

## Install

Install only the preserved wheel and do not let pip replace Torch or Triton:

```powershell
.venv\Scripts\python.exe -m pip install --no-deps --force-reinstall .\wheels\sageattention-2.2.0-cp310-cp310-win_amd64.whl
.venv\Scripts\python.exe -m pip check
```

`requirements-candidate.txt` contains the public Python dependency pins. The local SageAttention wheel is intentionally not committed; build or install it separately using the commands above.

## Validation

The qualified artifact passed all of the following:

- Imported `sageattention`, `sageattention._fused`, and `sageattention._qattn_sm80` from the candidate venv.
- Ran FP16 and BF16 Sage attention on CUDA with shape `(1, 8, 1024, 64)`.
- Returned finite outputs with the expected shape and dtype.
- FP16 comparison against PyTorch SDPA produced mean absolute error `0.0005173683` and maximum absolute error `0.0056152344` for the fixed qualification input.
- `run.bat --quick-test-for-ci` completed and logged `Using sage attention`.
- `run.bat` served HTTP 200 at `http://127.0.0.1:8189/`.
- `pip check` reported no broken requirements.

On SM86, SageAttention 2.2.0's public `sageattn()` dispatcher uses its Triton implementation. The wheel still includes and imports the package's `_fused` and `_qattn_sm80` native extensions.

## Launch

Use:

```text
run.bat
```

This is the only supported launcher for the local fork. It selects SageAttention, whose SM86 path uses Triton internally, so `triton-windows` remains pinned even though there is no separate Triton launcher.

To remove SageAttention, stop ComfyUI and run:

```powershell
.venv\Scripts\python.exe -m pip uninstall sageattention
```

## Remaining Qualification

Installation and startup do not establish a performance win. Run the same neutral 800-edge Wan workflow with the Sage launcher and record cold time, warm median, peak VRAM/RAM, output review, errors, and any logged fallback before treating the setup as qualified.

The migrated custom-node import failures for OpenCV, PEFT, Diffusers, and FFmpeg support are separate dependency work and were present during both control and Sage startup checks.