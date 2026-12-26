@echo off
rem Ejecuta el toolchain Swift de Windows con el entorno de MSVC (link.exe + SDK de Windows).
rem Uso (desde core\):  ..\scripts\swift.cmd test
setlocal

for /f "tokens=2,*" %%A in ('reg query "HKCU\Environment" /v SDKROOT 2^>nul ^| findstr /i "SDKROOT"') do set "SDKROOT=%%B"
if not defined SDKROOT set "SDKROOT=%LOCALAPPDATA%\Programs\Swift\Platforms\6.4.4\Windows.platform\Developer\SDKs\Windows.sdk\"

if not exist "D:\VSBuildTools2022\VC\Auxiliary\Build\vcvars64.bat" (
  echo No se encuentra vcvars64.bat de Visual Studio Build Tools en D:\VSBuildTools2022 1>&2
  exit /b 1
)
call "D:\VSBuildTools2022\VC\Auxiliary\Build\vcvars64.bat" >nul

set "PATH=%LOCALAPPDATA%\Programs\Swift\Toolchains\6.4.4+Asserts\usr\bin;%LOCALAPPDATA%\Programs\Swift\Runtimes\6.4.4\usr\bin;%PATH%"
swift %*
exit /b %ERRORLEVEL%
