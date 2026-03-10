@ECHO OFF
SETLOCAL EnableExtensions EnableDelayedExpansion

TITLE Python Latest Installer

REM Stable install location for the current user
SET "PY_BASE=%LOCALAPPDATA%\Programs\Python\Python3"
SET "PYTHON_PATH=%PY_BASE%\python.exe"
SET "PY_SCRIPTS=%PY_BASE%\Scripts"

ECHO ==========================================
ECHO   Python Latest Installer
ECHO ==========================================
ECHO.

REM ------------------------------------------------------------
REM 1) Try to find an existing usable Python first
REM ------------------------------------------------------------
SET "FOUND_PY="
IF EXIST "%PYTHON_PATH%" SET "FOUND_PY=%PYTHON_PATH%"

IF NOT DEFINED FOUND_PY (
    FOR %%P IN (
        "%LOCALAPPDATA%\Programs\Python\Python314\python.exe"
        "%LOCALAPPDATA%\Programs\Python\Python313\python.exe"
        "%LOCALAPPDATA%\Programs\Python\Python312\python.exe"
        "%ProgramFiles%\Python314\python.exe"
        "%ProgramFiles%\Python313\python.exe"
        "%ProgramFiles%\Python312\python.exe"
    ) DO (
        IF NOT DEFINED FOUND_PY IF EXIST %%~P SET "FOUND_PY=%%~P"
    )
)

IF DEFINED FOUND_PY (
    ECHO Found existing Python:
    ECHO   %FOUND_PY%
    FOR /F "usebackq delims=" %%I IN (`"%FOUND_PY%" --version 2^>^&1`) DO SET "INSTALLED_VER=%%I"
    ECHO   %INSTALLED_VER%
) ELSE (
    ECHO No existing Python found in common locations.
)

ECHO.
ECHO Checking latest Python 3 version from python.org...

REM ------------------------------------------------------------
REM 2) Get latest Python 3 version from official Windows page
REM ------------------------------------------------------------
FOR /F "usebackq delims=" %%V IN (`powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$ProgressPreference='SilentlyContinue';" ^
  "$page = Invoke-WebRequest 'https://www.python.org/downloads/windows/';" ^
  "$m = [regex]::Match($page.Content, 'Latest Python 3 Release - Python ([0-9]+\.[0-9]+\.[0-9]+)');" ^
  "if ($m.Success) { $m.Groups[1].Value } else { exit 1 }"`) DO (
    SET "PY_VER=%%V"
)

IF NOT DEFINED PY_VER (
    ECHO [ERROR] Failed to determine the latest Python version from python.org.
    PAUSE
    EXIT /B 1
)

SET "INSTALLER=%TEMP%\python-%PY_VER%-amd64.exe"
SET "PY_URL=https://www.python.org/ftp/python/%PY_VER%/python-%PY_VER%-amd64.exe"

ECHO Latest Python version found: %PY_VER%
ECHO Download URL: %PY_URL%
ECHO.

REM ------------------------------------------------------------
REM 3) If existing version already matches, skip install
REM ------------------------------------------------------------
IF DEFINED FOUND_PY (
    IF /I "%INSTALLED_VER%"=="Python %PY_VER%" (
        ECHO Python is already up to date.
        SET "PYTHON_PATH=%FOUND_PY%"
        GOTO :ADDPATH
    )
)

REM ------------------------------------------------------------
REM 4) Download installer
REM ------------------------------------------------------------
ECHO Downloading Python %PY_VER% installer...
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$ProgressPreference='SilentlyContinue'; Invoke-WebRequest '%PY_URL%' -OutFile '%INSTALLER%'"

IF NOT EXIST "%INSTALLER%" (
    ECHO [ERROR] Installer download failed.
    PAUSE
    EXIT /B 1
)

FOR %%A IN ("%INSTALLER%") DO SET "INSTALLER_SIZE=%%~zA"
IF "%INSTALLER_SIZE%"=="0" (
    ECHO [ERROR] Installer downloaded as a zero-byte file.
    PAUSE
    EXIT /B 1
)

ECHO Installer saved to:
ECHO   %INSTALLER%
ECHO.

REM ------------------------------------------------------------
REM 5) Install Python for current user
REM    Keep stable TargetDir so later scripts know where it is.
REM ------------------------------------------------------------
ECHO Installing Python %PY_VER% for current user...
START /WAIT "" "%INSTALLER%" /quiet InstallAllUsers=0 Include_pip=1 Include_test=0 Include_launcher=1 PrependPath=0 Shortcuts=0 TargetDir="%PY_BASE%"

REM ------------------------------------------------------------
REM 6) Verify installation
REM ------------------------------------------------------------
IF EXIST "%PY_BASE%\python.exe" (
    SET "PYTHON_PATH=%PY_BASE%\python.exe"
) ELSE (
    REM Fallback search in case installer used versioned path
    FOR %%P IN (
        "%LOCALAPPDATA%\Programs\Python\Python3\python.exe"
        "%LOCALAPPDATA%\Programs\Python\Python314\python.exe"
        "%LOCALAPPDATA%\Programs\Python\Python313\python.exe"
        "%LOCALAPPDATA%\Programs\Python\Python312\python.exe"
        "%ProgramFiles%\Python314\python.exe"
        "%ProgramFiles%\Python313\python.exe"
        "%ProgramFiles%\Python312\python.exe"
    ) DO (
        IF NOT EXIST "%PYTHON_PATH%" IF EXIST %%~P SET "PYTHON_PATH=%%~P"
    )
)

IF NOT EXIST "%PYTHON_PATH%" (
    ECHO [ERROR] Python installation completed, but python.exe was not found.
    ECHO Expected location:
    ECHO   %PY_BASE%\python.exe
    ECHO.
    ECHO Checked common fallback locations too.
    PAUSE
    EXIT /B 1
)

REM ------------------------------------------------------------
REM 7) Ensure PATH for both future sessions and current session
REM ------------------------------------------------------------
:ADDPATH
ECHO Ensuring Python is on your user PATH...
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$py='%PY_BASE%';" ^
  "$scripts='%PY_SCRIPTS%';" ^
  "$current=[Environment]::GetEnvironmentVariable('Path','User');" ^
  "if (-not $current) { $current='' }" ^
  "$parts=@($current -split ';' | Where-Object { $_ -and $_.Trim() -ne '' });" ^
  "if ($parts -notcontains $py) { $parts += $py }" ^
  "if ($parts -notcontains $scripts) { $parts += $scripts }" ^
  "[Environment]::SetEnvironmentVariable('Path', ($parts -join ';'), 'User')"

REM Update current CMD session too
SET "PATH=%PY_BASE%;%PY_SCRIPTS%;%PATH%"

REM ------------------------------------------------------------
REM 8) Verify python / pip / launcher
REM ------------------------------------------------------------
ECHO.
ECHO Verifying Python...
"%PYTHON_PATH%" -V
IF ERRORLEVEL 1 (
    ECHO [ERROR] Python executable exists but failed to run.
    PAUSE
    EXIT /B 1
)

ECHO Verifying pip...
"%PYTHON_PATH%" -m pip --version
IF ERRORLEVEL 1 (
    ECHO [ERROR] pip is not working correctly.
    PAUSE
    EXIT /B 1
)

ECHO Verifying PATH access...
python --version >NUL 2>&1
IF ERRORLEVEL 1 (
    ECHO [WARN] python is still not available by command name in this shell.
    ECHO       Full path works, and future sessions should pick up PATH.
) ELSE (
    ECHO PATH check passed: python command works.
)

py -3 --version >NUL 2>&1
IF ERRORLEVEL 1 (
    ECHO [WARN] py launcher not available in this shell.
) ELSE (
    ECHO Launcher check passed: py -3 works.
)

ECHO.
ECHO Python installation is complete.
ECHO Installed path:
ECHO   %PYTHON_PATH%
ECHO.
PAUSE
ENDLOCAL
