@echo off
setlocal
cd /d "%~dp0"
set PYTHONNOUSERSITE=1
set PYTORCH_ALLOC_CONF=backend:cudaMallocAsync
set PYTORCH_CUDA_ALLOC_CONF=

"%~dp0.venv\Scripts\python.exe" "%~dp0main.py" ^
	--listen 127.0.0.1 ^
	--port 8189 ^
	--disable-api-nodes ^
	--user-directory "%~dp0user-current" ^
	--input-directory "%~dp0input-current" ^
	--output-directory "%~dp0output-current" ^
	--temp-directory "%~dp0temp-current" ^
	%* --use-sage-attention

endlocal