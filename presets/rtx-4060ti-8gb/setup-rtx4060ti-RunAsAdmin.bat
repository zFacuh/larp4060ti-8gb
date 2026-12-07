@echo off
setlocal
title LarpCity - Configuracion Unica RTX 4060 Ti 8GB (Run as Administrator)
set "LARP_ROOT=%~dp0"
if "%LARP_ROOT:~-1%"=="\" set "LARP_ROOT=%LARP_ROOT:~0,-1%"
set "PIPELINES=%LARP_ROOT%\cache\pipelines"
if not "%LARP_PIPELINE_CACHE_DIR%"=="" set "PIPELINES=%LARP_PIPELINE_CACHE_DIR%"

net session >nul 2>&1
if errorlevel 1 (
    echo ====================================================================
    echo  ERROR: Ejecuta este archivo haciendo clic derecho y eligiendo:
    echo         "Ejecutar como administrador"
    echo ====================================================================
    echo.
    pause
    exit /b 1
)

echo ====================================================================
echo  LarpCity v1.2.4 - Configuracion de Sistema para RTX 4060 Ti 8GB
echo ====================================================================
echo.
echo [1/3] Subiendo NVIDIA Shader Heap a 1024 MiB para larp.exe...
"%LARP_ROOT%\bin\larp.exe" nv-profile --mb 1024
"%LARP_ROOT%\bin\larp.exe" nv-profile
echo.

echo [2/3] Agregando exclusion de Windows Defender para cache\pipelines...
powershell -NoProfile -Command "Add-MpPreference -ExclusionPath '%PIPELINES%'"
echo Exclusion aplicada en: %PIPELINES%
echo.

echo [3/3] Configuracion de Archivo de Paginacion (Pagefile) de Windows:
echo  Tu sistema tiene AutomaticManagedPagefile desactivado. GTA VI + Larp
echo  reservan mucha memoria virtual y pueden crashear con -1073740791 si el
echo  pagefile es chico.
echo.
choice /c SN /n /m "Cambiar Pagefile de Windows a Administrado por el sistema? [S/N]: "
if errorlevel 2 (
    echo Pagefile sin cambios.
) else (
    powershell -NoProfile -Command "Set-CimInstance -Query 'SELECT * FROM Win32_ComputerSystem' -Property @{ AutomaticManagedPagefile = $true }"
    echo Pagefile configurado como Administrado por el sistema. Reinicia Windows para aplicarlo.
)
echo.
echo ====================================================================
echo  Listo. Si cambiaste el Pagefile, reinicia Windows antes de jugar.
echo ====================================================================
pause
