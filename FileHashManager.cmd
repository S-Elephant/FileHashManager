@echo off
REM =====================================================================
REM              ENHANCED FILE HASH MANAGER
REM =====================================================================
REM Description: Professional-grade SHA-256 hash generator and verifier.
REM Version:     1.00.
REM Features:    Auto-naming, drag-drop support, color-coded results,
REM              overwrites existing sha256 files.
REM =====================================================================

setlocal enabledelayedexpansion
title File Hash Manager - SHA-256 Professional
color 0A

:: =====================================================================
:: MAIN MENU MODULE
:: =====================================================================
:MAIN_MENU
color 0A
call :ClearScreen
call :ShowHeader
call :ShowMenu

:: Get and validate user input.
set /p choice="Select operation [1-3]: "
if "%choice%"=="1" goto GENERATE_HASH
if "%choice%"=="2" goto VERIFY_HASH  
if "%choice%"=="3" exit /b

call :ShowError "Invalid selection. Please choose 1, 2, or 3."
goto MAIN_MENU

:: =====================================================================
:: HASH GENERATION MODULE
:: =====================================================================
:GENERATE_HASH
call :ClearScreen
call :ShowHeader "GENERATE SHA-256 HASH FILE"

:: Get target file from user.
set /p target_file="File to hash (drag-drop or enter path): "
set target_file=%target_file:"=%

:: Validate file existence.
if not exist "%target_file%" (
    call :ShowError "File not found: %target_file%"
    goto MAIN_MENU
)

:: Extract file components and construct hash filename.
for %%F in ("%target_file%") do (
    set "base_name=%%~nF"
    set "file_ext=%%~xF" 
    set "file_path=%%~dpF"
    set "hash_file=%%~dpF%%~nF.sha256"
)

echo.
echo Generating SHA-256 hash for: !base_name!!file_ext!

:: Generate hash using PowerShell. Extract ONLY the hash string on a single line.
for /f "tokens=1" %%i in ('powershell -command "Get-FileHash -Path '!target_file!' -Algorithm SHA256 | Select-Object -ExpandProperty Hash"') do (
    <nul set /p "=%%i" > "!hash_file!"
)

:: Verify hash generation succeeded.
if not exist "!hash_file!" (
    call :ShowError "Hash file creation failed"
    goto MAIN_MENU
)

:: Display success results.
call :ShowSuccess "Hash successfully generated:"
echo File: !hash_file!
echo Hash: 
type "!hash_file!"
call :WaitForUser
goto MAIN_MENU

:: =====================================================================
:: HASH VERIFICATION MODULE  
:: =====================================================================
:VERIFY_HASH
call :ClearScreen
call :ShowHeader "VERIFY FILE WITH HASH FILE"

:: Get verification file from user.
set /p verify_file="File to verify (drag-drop or enter path): "
set verify_file=%verify_file:"=%

:: Validate verification file exists.
if not exist "%verify_file%" (
    call :ShowError "Target file not found: %verify_file%"
    goto MAIN_MENU
)

:: Construct expected hash filename from verification file.
for %%F in ("%verify_file%") do (
    set "verify_base=%%~nF"
    set "verify_ext=%%~xF"
    set "expected_hash_file=%%~dpF%%~nF.sha256"
)

:: Validate hash file exists.
if not exist "!expected_hash_file!" (
    call :ShowError "Hash file not found: !expected_hash_file!"
    echo.
    echo Ensure hash file exists with same name and .sha256 extension
    call :WaitForUser
    goto MAIN_MENU
)

echo.
echo Verifying: !verify_base!!verify_ext!
echo Against:   !expected_hash_file!

:: Read stored hash from file (first token only).
set "stored_hash="
for /f "usebackq tokens=1" %%i in ("!expected_hash_file!") do set "stored_hash=%%i"

:: Generate current file hash.
set "current_hash="
for /f "tokens=1" %%i in ('powershell -command "Get-FileHash -Path '!verify_file!' -Algorithm SHA256 | Select-Object -ExpandProperty Hash"') do set "current_hash=%%i"

:: Validate hashes were retrieved.
if "!stored_hash!"=="" (
    call :ShowError "Could not read hash from hash file"
    goto MAIN_MENU
)

if "!current_hash!"=="" (
    call :ShowError "Could not generate hash for verification file" 
    goto MAIN_MENU
)

:: Display comparison and perform verification.
echo.
echo Stored hash:  !stored_hash!
echo Current hash: !current_hash!
echo.

:: Case-insensitive comparison since hash case doesn't matter.
if /i "!stored_hash!"=="!current_hash!" (
    call :ShowVerificationResult PASS "File verification PASSED - file is authentic and intact"
) else (
    call :ShowVerificationResult FAIL "File verification FAILED - file has been modified or corrupted"
)

call :WaitForUser
goto MAIN_MENU

:: =====================================================================
:: SUBROUTINE LIBRARY
:: =====================================================================

:: Display main header with optional subtitle.
:ShowHeader
echo ================================
echo     FILE HASH MANAGER
if not "%~1"=="" echo     %~1
echo ================================
echo.
goto :eof

:: Display main menu options.
:ShowMenu
echo 1. Generate SHA-256 Hash File
echo 2. Verify File with Hash File  
echo 3. Exit Program
echo.
goto :eof

:: Clear screen consistently across Windows versions.
:ClearScreen
cls
goto :eof

:: Display error message in red.
:ShowError
color 0C
echo.
echo ERROR: %~1
echo.
pause
goto :eof

:: Display success message in green.
:ShowSuccess
color 0A
echo.
echo SUCCESS: %~1
echo.
goto :eof

:: Display verification result with appropriate coloring.
:ShowVerificationResult
if /i "%~1"=="PASS" (
    color 0A
    echo ================================
    echo     VERIFICATION PASSED
    echo ================================
) else (
    color 0C
    echo ================================
    echo     VERIFICATION FAILED  
    echo ================================
)
echo %~2
echo.
goto :eof

:: Standardized user wait prompt.
:WaitForUser
echo.
echo Press any key to continue...
pause >nul
goto :eof

:: =====================================================================
:: END OF SCRIPT
:: =====================================================================