@echo off
setlocal
cd /d "%~dp0"
set PYTHONNOUSERSITE=1
set PYTORCH_ALLOC_CONF=backend:cudaMallocAsync
set PYTORCH_CUDA_ALLOC_CONF=

rem onnxruntime-gpu (DWPose etc.) is a CUDA 12 build; torch is cu130. Expose the venv's CUDA 12
rem runtime DLLs so ORT's CUDA provider loads. cuDNN is intentionally omitted: torch's cuDNN 9 is used.
set "NV=%~dp0.venv\Lib\site-packages\nvidia"
set "PATH=%NV%\cublas\bin;%NV%\cuda_runtime\bin;%NV%\cufft\bin;%NV%\curand\bin;%NV%\cuda_nvrtc\bin;%NV%\nvjitlink\bin;%PATH%"

"%~dp0.venv\Scripts\python.exe" "%~dp0main.py" ^
	--listen 127.0.0.1 ^
	--port 8189 ^
	--offline ^
	--user-directory "%~dp0user-current" ^
	--input-directory "%~dp0input-current" ^
	--output-directory "%~dp0output-current" ^
	--temp-directory "%~dp0temp-current" ^
	%* --use-sage-attention

endlocal