@echo off
setlocal EnableExtensions EnableDelayedExpansion

title Windows Sandbox Python Mega Toolkit Installer

echo =========================================================
echo   Windows Sandbox Python Toolkit Installer
echo   Original libs kept where still useful/current
echo =========================================================
echo.

REM --- Detect Python robustly ---
set "PY_CMD="
set "PY_EXE="

REM 1) Try Python launcher
py -3 --version >nul 2>&1
if %errorlevel%==0 (
    set "PY_CMD=py -3"
    goto :python_found
)

REM 2) Try python in PATH
python --version >nul 2>&1
if %errorlevel%==0 (
    set "PY_CMD=python"
    goto :python_found
)

REM 3) Try common per-user install locations
if exist "%LOCALAPPDATA%\Programs\Python\Python314\python.exe" (
    set "PY_EXE=%LOCALAPPDATA%\Programs\Python\Python314\python.exe"
    set "PY_CMD="%PY_EXE%""
    goto :python_found
)

if exist "%LOCALAPPDATA%\Programs\Python\Python313\python.exe" (
    set "PY_EXE=%LOCALAPPDATA%\Programs\Python\Python313\python.exe"
    set "PY_CMD="%PY_EXE%""
    goto :python_found
)

if exist "%LOCALAPPDATA%\Programs\Python\Python312\python.exe" (
    set "PY_EXE=%LOCALAPPDATA%\Programs\Python\Python312\python.exe"
    set "PY_CMD="%PY_EXE%""
    goto :python_found
)

if exist "%LOCALAPPDATA%\Programs\Python\Python311\python.exe" (
    set "PY_EXE=%LOCALAPPDATA%\Programs\Python\Python311\python.exe"
    set "PY_CMD="%PY_EXE%""
    goto :python_found
)

REM 4) Try stable custom folder if you used the newer installer script
if exist "%LOCALAPPDATA%\Programs\Python\Python3\python.exe" (
    set "PY_EXE=%LOCALAPPDATA%\Programs\Python\Python3\python.exe"
    set "PY_CMD="%PY_EXE%""
    goto :python_found
)

REM 5) Try Program Files locations
if exist "%ProgramFiles%\Python314\python.exe" (
    set "PY_EXE=%ProgramFiles%\Python314\python.exe"
    set "PY_CMD="%PY_EXE%""
    goto :python_found
)

if exist "%ProgramFiles%\Python313\python.exe" (
    set "PY_EXE=%ProgramFiles%\Python313\python.exe"
    set "PY_CMD="%PY_EXE%""
    goto :python_found
)

if exist "%ProgramFiles%\Python312\python.exe" (
    set "PY_EXE=%ProgramFiles%\Python312\python.exe"
    set "PY_CMD="%PY_EXE%""
    goto :python_found
)

echo [ERROR] Python was not found.
echo.
echo Install Python first, or run your Python installer batch before this one.
echo Common expected path:
echo   %LOCALAPPDATA%\Programs\Python\Python3\python.exe
echo.
pause
exit /b 1

:python_found
echo Using Python command: %PY_CMD%
%PY_CMD% --version
echo.

REM --- Upgrade packaging tools first ---
echo Upgrading pip, setuptools, and wheel...
%PY_CMD% -m pip install --upgrade pip setuptools wheel
if errorlevel 1 goto :fail

echo.
echo =========================================================
echo Installing ORIGINAL retained packages
echo =========================================================
call :install scapy
if errorlevel 1 goto :fail
call :install nltk
if errorlevel 1 goto :fail
call :install pywifi
if errorlevel 1 goto :fail
call :install psutil
if errorlevel 1 goto :fail
call :install openai
if errorlevel 1 goto :fail
call :install black
if errorlevel 1 goto :fail
call :install pylite
if errorlevel 1 goto :fail
call :install requests
if errorlevel 1 goto :fail
call :install zxcvbn
if errorlevel 1 goto :fail
call :install beautifulsoup4
if errorlevel 1 goto :fail
call :install chatterbot
if errorlevel 1 goto :fail
call :install numpy
if errorlevel 1 goto :fail
call :install cryptography
if errorlevel 1 goto :fail
call :install GPUtil
if errorlevel 1 goto :fail
call :install pyttsx3
if errorlevel 1 goto :fail
call :install WMI
if errorlevel 1 goto :fail
call :install transformers
if errorlevel 1 goto :fail

echo.
echo =========================================================
echo Installing added Windows sandbox / defensive / analysis libs
echo =========================================================
call :install urllib3 certifi idna charset-normalizer
if errorlevel 1 goto :fail
call :install lxml html5lib soupsieve
if errorlevel 1 goto :fail
call :install pyyaml python-dateutil packaging toml tomli
if errorlevel 1 goto :fail
call :install pandas tabulate rich colorama openpyxl xlsxwriter matplotlib
if errorlevel 1 goto :fail
call :install dnspython netifaces ifaddr pyshark
if errorlevel 1 goto :fail
call :install pywin32 pywin32-ctypes comtypes
if errorlevel 1 goto :fail
call :install pefile lief yara-python volatility3
if errorlevel 1 goto :fail
call :install pycryptodome bcrypt
if errorlevel 1 goto :fail
call :install ipython jupyterlab notebook prompt-toolkit
if errorlevel 1 goto :fail
call :install pyright ruff isort mypy
if errorlevel 1 goto :fail
call :install click tqdm
if errorlevel 1 goto :fail

echo.
echo =========================================================
echo Downloading common NLTK data
echo =========================================================
%PY_CMD% -c "import nltk; nltk.download('punkt'); nltk.download('stopwords'); nltk.download('wordnet'); nltk.download('omw-1.4'); nltk.download('averaged_perceptron_tagger')"

echo.
echo =========================================================
echo Installation complete
echo =========================================================
pause
exit /b 0

:install
echo Installing: %*
%PY_CMD% -m pip install --upgrade %*
exit /b %errorlevel%

:fail
echo.
echo [ERROR] One or more packages failed to install.
echo Check the last package shown above.
pause
exit /b 1
