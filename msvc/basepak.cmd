@echo off
rem Builds basepak.pk3 for one game directory under basev, the MSVC equivalent of
rem basev/<game>/CMakeLists.txt.
rem
rem usage: basepak.cmd <game> <tools dir> <output dir> <work dir>
rem   game       - subdirectory of basev (common, doom, doom1, ..., strife, tnt)
rem   tools dir  - directory containing vlumpy.exe (and acc.exe for strife)
rem   output dir - where basepak.pk3 is placed
rem   work dir   - scratch directory for basepak.ls and intermediate files
rem
rem Note: vlumpy scripts are whitespace separated, so the checkout path must not contain spaces.

setlocal
if "%~4"=="" (
	echo usage: basepak.cmd ^<game^> ^<tools dir^> ^<output dir^> ^<work dir^>
	exit /b 1
)
set "GAME=%~1"
set "TOOLS=%~f2"
set "OUTDIR=%~f3"
set "WORKDIR=%~f4"
for %%I in ("%~dp0..") do set "ROOT=%%~fI"
set "GAMEDIR=%ROOT%\basev\%GAME%"

if not exist "%GAMEDIR%\basepak.ls.in" (
	echo basepak.cmd: error: "%GAMEDIR%\basepak.ls.in" not found
	exit /b 1
)
if not exist "%WORKDIR%" md "%WORKDIR%" || exit /b 1

rem Generate basepak.ls the same way CMake's configure_file does.
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
	"$root = $env:ROOT.Replace('\', '/'); $game = $env:GAMEDIR.Replace('\', '/');" ^
	"(Get-Content -LiteralPath (Join-Path $env:GAMEDIR 'basepak.ls.in')).Replace('@CMAKE_CURRENT_SOURCE_DIR@', $game).Replace('@CMAKE_SOURCE_DIR@', $root) |" ^
	"Set-Content -LiteralPath (Join-Path $env:WORKDIR 'basepak.ls') -Encoding ASCII"
if errorlevel 1 exit /b 1

pushd "%WORKDIR%" || exit /b 1
if /i "%GAME%"=="strife" (
	"%TOOLS%\acc.exe" "%ROOT%\utils\editing\acs\strfhelp.acs" strfhelp.o
	if errorlevel 1 ( popd & exit /b 1 )
)
"%TOOLS%\vlumpy.exe" basepak.ls
if errorlevel 1 ( popd & exit /b 1 )
popd

if not exist "%OUTDIR%" md "%OUTDIR%" || exit /b 1
move /y "%WORKDIR%\basepak.pk3" "%OUTDIR%\basepak.pk3" >nul || exit /b 1
echo %GAME%: %OUTDIR%\basepak.pk3
exit /b 0
