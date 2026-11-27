@echo off
REM ============================================================
REM  Instala o ilumpy para TODOS os usuarios de uma maquina Windows.
REM  Executar em um CMD como ADMINISTRADOR, dentro da pasta do
REM  projeto (onde estao pyproject.toml e uv.lock).
REM  Pre-requisito: Python 3.14 instalado "para todos os usuarios".
REM ============================================================
setlocal
set "PY=C:\Program Files\Python314\python.exe"
set "VENV=C:\venv\ilumpy"

REM venv fora da pasta do projeto, usando o Python do sistema
set "UV_PROJECT_ENVIRONMENT=%VENV%"
set "UV_PYTHON_DOWNLOADS=never"
REM copiar (e nao hardlinkar) do cache do admin: evita problemas de permissao
set "UV_LINK_MODE=copy"

if not exist "%PY%" (echo Python nao encontrado em "%PY%" & exit /b 1)
if not exist C:\JupyterLab mkdir C:\JupyterLab

echo [1/4] Instalando/atualizando uv no Python do sistema...
"%PY%" -m pip install --upgrade uv || exit /b 1

echo [2/4] Criando %VENV% a partir do uv.lock...
"%PY%" -m uv sync --locked --python "%PY%" || exit /b 1

echo [3/4] Registrando kernel para todos os usuarios (C:\ProgramData\jupyter\kernels)...
"%VENV%\Scripts\python.exe" -m ipykernel install --name ilumpy --display-name "ilumpy" || exit /b 1

echo [4/4] Criando atalho publico do JupyterLab...
powershell -NoProfile -Command "$s=(New-Object -ComObject WScript.Shell).CreateShortcut('C:\Users\Public\Desktop\JupyterLab.lnk'); $s.TargetPath='%VENV%\Scripts\jupyter-lab.exe'; $s.WorkingDirectory='C:\JupyterLab'; $s.Save()"

echo.
echo Teste rapido:
"%VENV%\Scripts\python.exe" -c "import numpy, torch, pygraphviz, sklearn; print('torch', torch.__version__, '| CUDA:', torch.cuda.is_available())"
"%VENV%\Scripts\jupyter.exe" kernelspec list
endlocal
