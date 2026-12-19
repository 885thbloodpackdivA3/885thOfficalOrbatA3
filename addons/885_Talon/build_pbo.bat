@echo off
rem Rebuilds the faction PBOs from their source with Addon Builder (Steam: Arma 3 Tools).
setlocal
set "HERE=%~dp0"
set "AB="
for /f "tokens=2*" %%a in ('reg query "HKCU\Software\Bohemia Interactive\arma 3 tools" /v path 2^>nul') do set "TOOLS=%%b"
if defined TOOLS if exist "%TOOLS%\AddonBuilder\AddonBuilder.exe" set "AB=%TOOLS%\AddonBuilder\AddonBuilder.exe"
if not defined AB if exist "%ProgramFiles(x86)%\Steam\steamapps\common\Arma 3 Tools\AddonBuilder\AddonBuilder.exe" set "AB=%ProgramFiles(x86)%\Steam\steamapps\common\Arma 3 Tools\AddonBuilder\AddonBuilder.exe"
if not defined AB (
  echo Addon Builder not found. Install Arma 3 Tools from Steam: Library, Tools.
  pause
  exit /b 1
)
echo Building ff_tsi_faction.pbo ...
"%AB%" "%HERE%ff_tsi_faction" "%HERE%@885th_Talon\addons" -clear -packonly -prefix=ff_tsi_faction
if errorlevel 1 (echo Build failed: ff_tsi_faction) else (echo Done: @885th_Talon\addons\ff_tsi_faction.pbo)
pause
