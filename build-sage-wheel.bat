@echo off
setlocal

set "ROOT=%~dp0"
set "SOURCE=%~1"
if not defined SOURCE set "SOURCE=%ROOT%sage-build\SageAttention"
set "PATH=%ProgramFiles%\Git\cmd;%SystemRoot%\System32;%SystemRoot%;%SystemRoot%\System32\Wbem;%SystemRoot%\System32\WindowsPowerShell\v1.0"

if not exist "%SOURCE%\setup.py" (
  echo SageAttention source not found: %SOURCE%
  exit /b 1
)

for /f %%H in ('git -C "%SOURCE%" rev-parse HEAD') do set "SOURCE_COMMIT=%%H"
if /i not "%SOURCE_COMMIT%"=="eb615cf6cf4d221338033340ee2de1c37fbdba4a" (
  echo Expected SageAttention v2.2.0 commit eb615cf6cf4d221338033340ee2de1c37fbdba4a
  echo Found: %SOURCE_COMMIT%
  exit /b 1
)

call "C:\Program Files\Microsoft Visual Studio\2022\Community\VC\Auxiliary\Build\vcvars64.bat"
if errorlevel 1 exit /b %errorlevel%

set "CUDA_HOME=C:\Program Files\NVIDIA GPU Computing Toolkit\CUDA\v13.0"
set "CUDA_PATH=%CUDA_HOME%"
set "PATH=%CUDA_HOME%\bin;%PATH%"
set "DISTUTILS_USE_SDK=1"
set "MSSdk=1"
set "TORCH_CUDA_ARCH_LIST=8.6"
set "NVCC_APPEND_FLAGS=-DUSE_CUDA"
set "MAX_JOBS=4"
set "EXT_PARALLEL=1"

if exist "%SOURCE%\build" rmdir /s /q "%SOURCE%\build"
if exist "%SOURCE%\dist" rmdir /s /q "%SOURCE%\dist"

pushd "%SOURCE%"
"%ROOT%.venv\Scripts\python.exe" setup.py bdist_wheel
set "BUILD_EXIT=%ERRORLEVEL%"
popd
if not "%BUILD_EXIT%"=="0" exit /b %BUILD_EXIT%

if not exist "%ROOT%wheels" mkdir "%ROOT%wheels"
move /y "%SOURCE%\dist\sageattention-2.2.0-cp310-cp310-win_amd64.whl" "%ROOT%wheels\"
exit /b %ERRORLEVEL%