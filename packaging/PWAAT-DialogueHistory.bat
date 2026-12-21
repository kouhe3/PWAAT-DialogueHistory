@echo off
setlocal EnableExtensions EnableDelayedExpansion

set "ROOT=%~dp0"
set "MANIFEST_DIR=%ROOT%.pwaat-dialogue-history"
set "MANIFEST=%MANIFEST_DIR%\manifest.txt"
set "PAYLOAD=%ROOT%payload"
set "FILES_LIST=%PAYLOAD%\files.txt"
set "PLUGIN_REL=BepInEx\plugins\PWAATDialogueHistory.dll"
set "PLUGIN_DST=%ROOT%%PLUGIN_REL%"
set "MOD_CFG=%ROOT%BepInEx\config\com.pwaat.dialoguehistory.cfg"
set "MODE=install"
if /i "%~1"=="--uninstall" set "MODE=uninstall"

if not exist "%ROOT%PWAAT.exe" (
  echo ERROR: Put this file in the game folder next to PWAAT.exe.
  exit /b 1
)

if exist "%MANIFEST%" goto :do_uninstall
if /i "%MODE%"=="uninstall" goto :fallback_uninstall
goto :install

:install
if not exist "%FILES_LIST%" (
  echo ERROR: payload folder is missing or incomplete.
  exit /b 1
)
if exist "%PLUGIN_DST%" (
  echo ERROR: PWAATDialogueHistory.dll already exists without an install manifest.
  echo Remove it manually before installing.
  exit /b 1
)

set "LOADER_OWNED=1"
set "SHARED_INSTALL=0"
if exist "%ROOT%winhttp.dll" if exist "%ROOT%BepInEx\core\BepInEx.Preloader.dll" set "SHARED_INSTALL=1"
if "%SHARED_INSTALL%"=="1" (
  set "LOADER_OWNED=0"
) else (
  if exist "%ROOT%winhttp.dll" (
    echo ERROR: winhttp.dll exists without a compatible BepInEx core. No files changed.
    exit /b 1
  )
  if exist "%ROOT%doorstop_config.ini" (
    echo ERROR: doorstop_config.ini exists without a compatible BepInEx core. No files changed.
    exit /b 1
  )
  if exist "%ROOT%BepInEx" (
    echo ERROR: BepInEx folder exists without winhttp.dll. No files changed.
    exit /b 1
  )
)

mkdir "%MANIFEST_DIR%" >nul 2>nul
>"%MANIFEST%" echo format=1
>>"%MANIFEST%" echo mod_version=0.2.0
>>"%MANIFEST%" echo loader_owned=%LOADER_OWNED%

for /f "usebackq delims=" %%F in ("%FILES_LIST%") do (
  call :install_one "%%F"
  if errorlevel 1 goto :install_error
)

if "%LOADER_OWNED%"=="1" (
  >>"%MANIFEST%" echo created_dir=BepInEx
  >>"%MANIFEST%" echo created_dir=BepInEx\core
  >>"%MANIFEST%" echo created_dir=BepInEx\plugins
)

call :get_sha256 "%ROOT%README.txt" README_HASH
if defined README_HASH >>"%MANIFEST%" echo owned_hash=README.txt^|!README_HASH!
call :get_sha256 "%ROOT%SHA256SUMS.txt" SUM_HASH
if defined SUM_HASH >>"%MANIFEST%" echo owned_hash=SHA256SUMS.txt^|!SUM_HASH!
call :get_sha256 "%ROOT%LICENSE" LICENSE_HASH
if defined LICENSE_HASH >>"%MANIFEST%" echo owned_hash=LICENSE^|!LICENSE_HASH!

if exist "%PAYLOAD%" rmdir /s /q "%PAYLOAD%" >nul 2>nul
echo Installed PWAAT Dialogue History.
if "%SHARED_INSTALL%"=="1" echo Existing BepInEx detected: installed plugin only.
echo Press F1 or gamepad L3 in the game to open dialogue history.
exit /b 0

:install_one
set "REL=%~1"
if "%SHARED_INSTALL%"=="1" if /i not "%REL%"=="%PLUGIN_REL%" exit /b 0
set "SRC=%PAYLOAD%\%REL%"
set "DST=%ROOT%%REL%"
if not exist "%SRC%" (
  echo ERROR: payload file missing: %REL%
  exit /b 1
)
for %%P in ("%DST%") do (
  if not exist "%%~dpP" mkdir "%%~dpP" >nul 2>nul
)
copy /Y "%SRC%" "%DST%" >nul
if errorlevel 1 (
  echo ERROR: failed to copy %REL%
  exit /b 1
)
>>"%MANIFEST%" echo owned_file=%REL%
exit /b 0

:install_error
echo Installation failed. Run this file again to uninstall the partial files.
exit /b 1

:do_uninstall
if /i not "%MODE%"=="uninstall" (
  echo.
  echo Uninstall PWAAT Dialogue History?
  set /p "CONFIRM=Type Y to uninstall, anything else to cancel: "
  if /i not "!CONFIRM!"=="Y" (
    echo Cancelled.
    exit /b 0
  )
)

set "LOADER_OWNED=0"
set "KEEP_LOADER=0"
for /f "usebackq tokens=1,* delims==" %%A in ("%MANIFEST%") do (
  if /i "%%A"=="loader_owned" set "LOADER_OWNED=%%B"
)
if "%LOADER_OWNED%"=="1" (
  call :has_third_party
  if errorlevel 1 set "KEEP_LOADER=1"
)

if exist "%PLUGIN_DST%" del /f /q "%PLUGIN_DST%" >nul 2>nul
if exist "%MOD_CFG%" del /f /q "%MOD_CFG%" >nul 2>nul

for /f "usebackq tokens=1,* delims==" %%A in ("%MANIFEST%") do (
  if /i "%%A"=="owned_file" call :remove_owned_file "%%B"
  if /i "%%A"=="created_dir" call :remove_created_dir "%%B"
  if /i "%%A"=="owned_hash" call :remove_owned_doc "%%B"
)

if "%LOADER_OWNED%"=="1" if "%KEEP_LOADER%"=="0" (
  if exist "%ROOT%BepInEx" rmdir /s /q "%ROOT%BepInEx" >nul 2>nul
)

if exist "%MANIFEST%" del /f /q "%MANIFEST%" >nul 2>nul
if exist "%MANIFEST_DIR%" rmdir "%MANIFEST_DIR%" >nul 2>nul

echo Uninstalled PWAAT Dialogue History.
if "%KEEP_LOADER%"=="1" echo Shared BepInEx or other plugins found: loader and core kept.
echo Game saves were not touched.
goto :self_delete

:fallback_uninstall
echo Install manifest not found. Running safe fallback cleanup.
if exist "%PLUGIN_DST%" del /f /q "%PLUGIN_DST%" >nul 2>nul
if exist "%MOD_CFG%" del /f /q "%MOD_CFG%" >nul 2>nul
if exist "%MANIFEST_DIR%" rmdir "%MANIFEST_DIR%" >nul 2>nul
echo Removed plugin and MOD config only. Shared BepInEx and game saves were kept.
goto :self_delete

:remove_owned_file
if "%LOADER_OWNED%"=="1" if "%KEEP_LOADER%"=="1" exit /b 0
call :safe_delete "%~1"
exit /b 0

:remove_created_dir
if "%LOADER_OWNED%"=="1" if "%KEEP_LOADER%"=="1" exit /b 0
set "DIRREL=%~1"
if "%DIRREL%"=="" exit /b 0
echo(%DIRREL%| findstr /i /c:".." >nul && exit /b 0
echo(%DIRREL%| findstr /r /c:"^[A-Za-z]:" >nul && exit /b 0
if exist "%ROOT%%DIRREL%" rmdir "%ROOT%%DIRREL%" >nul 2>nul
exit /b 0

:safe_delete
set "REL=%~1"
if "%REL%"=="" exit /b 0
echo(%REL%| findstr /i /c:".." >nul && exit /b 0
echo(%REL%| findstr /r /c:"^[A-Za-z]:" >nul && exit /b 0
if "%REL:~0,1%"=="\" exit /b 0
if "%REL:~0,1%"=="/" exit /b 0
if exist "%ROOT%%REL%" del /f /q "%ROOT%%REL%" >nul 2>nul
exit /b 0

:remove_owned_doc
for /f "tokens=1,2 delims=|" %%X in ("%~1") do call :check_doc "%%X" "%%Y"
exit /b 0

:check_doc
set "DOCREL=%~1"
set "EXPECTED=%~2"
if "%DOCREL%"=="" exit /b 0
if "%EXPECTED%"=="" exit /b 0
echo(%DOCREL%| findstr /i /c:".." >nul && exit /b 0
echo(%DOCREL%| findstr /r /c:"^[A-Za-z]:" >nul && exit /b 0
set "CUR_HASH="
call :get_sha256 "%ROOT%%DOCREL%" CUR_HASH
if /i "!CUR_HASH!"=="%EXPECTED%" if exist "%ROOT%%DOCREL%" del /f /q "%ROOT%%DOCREL%" >nul 2>nul
exit /b 0

:has_third_party
set "FOUND=0"
if exist "%ROOT%BepInEx\plugins" (
  for /f "delims=" %%F in ('dir /b /s /a-d "%ROOT%BepInEx\plugins" 2^>nul') do (
    if /i not "%%~nxF"=="PWAATDialogueHistory.dll" set "FOUND=1"
  )
)
if exist "%ROOT%BepInEx\config" (
  for /f "delims=" %%F in ('dir /b /a-d "%ROOT%BepInEx\config" 2^>nul') do (
    if /i not "%%~nxF"=="BepInEx.cfg" if /i not "%%~nxF"=="com.pwaat.dialoguehistory.cfg" set "FOUND=1"
  )
)
if exist "%ROOT%BepInEx\patchers" (
  for /f "delims=" %%F in ('dir /b /a-d "%ROOT%BepInEx\patchers" 2^>nul') do set "FOUND=1"
)
if "%FOUND%"=="1" exit /b 1
exit /b 0

:get_sha256
set "HASHFILE=%~1"
set "HASHVAR=%~2"
if not exist "%HASHFILE%" exit /b 0
set "HASHRESULT="
for /f "skip=1 delims=" %%H in ('certutil -hashfile "%HASHFILE%" SHA256 2^>nul') do (
  if not defined HASHRESULT set "HASHRESULT=%%H"
)
if defined HASHRESULT set "HASHRESULT=!HASHRESULT: =!"
set "%HASHVAR%=%HASHRESULT%"
exit /b 0

:self_delete
start "" /b cmd /c "%SystemRoot%\System32\ping.exe -n 3 127.0.0.1 >nul & del /f /q "%~f0""
exit /b 0
