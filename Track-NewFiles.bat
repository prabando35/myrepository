@echo off
setlocal

title Git LFS - Track New Repository Files

echo ==========================================
echo          GIT LFS FILE TRACKER
echo ==========================================
echo.

where git >nul 2>nul
if errorlevel 1 (
    echo ERROR: Git was not found in PATH.
    echo Install Git for Windows, then try again.
    pause
    exit /b 1
)

for /f "delims=" %%R in ('git rev-parse --show-toplevel 2^>nul') do set "REPO_ROOT=%%R"

if not defined REPO_ROOT (
    echo ERROR: This batch file must be run from inside a Git repository.
    echo Put it in your repository folder and run it there.
    pause
    exit /b 1
)

cd /d "%REPO_ROOT%"
echo Repository: %REPO_ROOT%
echo.

echo Initializing Git LFS...
git lfs install
if errorlevel 1 (
    echo ERROR: Git LFS initialization failed.
    pause
    exit /b 1
)

echo.
echo Looking for new, untracked files...
echo.

set "FOUND=0"
set "SELECTED=0"

for /f "usebackq delims=" %%F in (`git ls-files --others --exclude-standard`) do (
    set "FOUND=1"
    call :PROCESS_FILE "%%F"
)

if "%FOUND%"=="0" (
    echo No new untracked files were found.
    echo.
    pause
    exit /b 0
)

if "%SELECTED%"=="1" (
    echo.
    echo Staging .gitattributes...
    git add -- .gitattributes
)

echo.
echo ==========================================
echo               FINISHED
echo ==========================================
echo.
echo LFS-tracked files currently in this repository:
git lfs ls-files
echo.
echo Return to GitHub Desktop to review and commit.
echo Then click Push origin to upload.
pause
exit /b 0


:PROCESS_FILE
set "FILE=%~1"

rem Do not process this batch file when it is stored in the repository root.
if /I "%FILE%"=="%~nx0" (
    echo Skipping this tracking script: %FILE%
    exit /b 0
)

echo New file: "%FILE%"
choice /C YN /N /M "Track this file with Git LFS? [Y/N] "
if errorlevel 2 (
    echo Skipped.
    echo.
    exit /b 0
)

git lfs track --filename "%FILE%"
if errorlevel 1 (
    echo ERROR: Could not add this LFS tracking rule.
    echo.
    exit /b 0
)

git add -- "%FILE%"
if errorlevel 1 (
    echo ERROR: Could not stage this file.
    echo.
    exit /b 0
)

set "SELECTED=1"
echo Tracked and staged.
echo.
exit /b 0
