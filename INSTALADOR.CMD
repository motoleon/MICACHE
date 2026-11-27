@echo off
setlocal EnableExtensions
chcp 65001 >nul
title Instalador de MiCache
cd /d "%~dp0"

rem ==================================================
rem Instalador de MiCache: cache.exe y monitor.exe, sin Python.
rem Copia a C:\micache: cache.exe, _internal_cache, monitor.exe,
rem _internal_monitor y reglas.json. Crea la tarea MiCache y un
rem acceso directo al monitor en el escritorio.
rem La tarea arranca al iniciar sesion cualquier usuario, con privilegios elevados (no como SYSTEM).
rem ==================================================

rem Opciones: 1 = si, 0 = no
set "CREAR_ACCESO=1"
set "MONITOR_ADMIN=0"

net session >nul 2>&1
if errorlevel 1 (
echo Se necesitan permisos de administrador. Solicitando elevacion...
powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs -WorkingDirectory '%~dp0'"
exit /b
)

set "DEST=C:\micache"
set "SRC=%~dp0"
if "%SRC:~-1%"=="\" set "SRC=%SRC:~0,-1%"
set "PKG="
set "MPKG="

echo ==================================================
echo Instalador de MiCache
echo Origen : %SRC%
echo Destino: %DEST%
echo ==================================================
echo.

rem --- 1. Localizar cache.exe y monitor.exe ---
if exist "%SRC%\cache.exe" set "PKG=%SRC%"
if not defined PKG if exist "%SRC%\dist\cache\cache.exe" set "PKG=%SRC%\dist\cache"
if not defined PKG (
echo [ERROR] No se encuentra cache.exe junto al instalador ni en dist\cache.
echo Ejecuta antes compilar.cmd o copia aqui cache.exe y la carpeta _internal_cache.
goto :fin_error
)
if not exist "%PKG%\_internal_cache" (
echo [ERROR] Falta la carpeta _internal_cache junto a cache.exe: el programa no arrancaria.
goto :fin_error
)
echo [OK] cache.exe encontrado en %PKG%

if exist "%SRC%\monitor.exe" set "MPKG=%SRC%"
if not defined MPKG if exist "%SRC%\dist\monitor\monitor.exe" set "MPKG=%SRC%\dist\monitor"
if defined MPKG (
echo [OK] monitor.exe encontrado en %MPKG%
) else (
echo [INFO] monitor.exe no esta disponible ^- se omite
)

rem --- 2. Parar instancia anterior ---
echo [..] Deteniendo instancia anterior si existe...
schtasks /end /tn MiCache >nul 2>&1
taskkill /im cache.exe /f >nul 2>&1
taskkill /im monitor.exe /f >nul 2>&1
logman stop CachePrecargaETW -ets >nul 2>&1

rem --- 3. Crear carpeta y copiar ficheros ---
if not exist "%DEST%" mkdir "%DEST%"
if not exist "%DEST%" (
echo [ERROR] No se pudo crear %DEST%
goto :fin_error
)

rem Carpeta _internal de compilaciones antiguas, ya no se usa
if exist "%DEST%\_internal" rmdir /s /q "%DEST%\_internal"

if /I "%PKG%"=="%DEST%" goto :sin_copia
if exist "%DEST%\_internal_cache" rmdir /s /q "%DEST%\_internal_cache"
robocopy "%PKG%\_internal_cache" "%DEST%\_internal_cache" /E /NFL /NDL /NJH /NJS /NP
if errorlevel 8 (
echo [ERROR] Fallo al copiar _internal_cache
goto :fin_error
)
copy /y "%PKG%\cache.exe" "%DEST%\cache.exe" >nul
if errorlevel 1 (
echo [ERROR] Fallo al copiar cache.exe
goto :fin_error
)
echo [OK] cache.exe y _internal_cache copiados a %DEST%
goto :monitor

:sin_copia
echo [OK] cache.exe y _internal_cache ya estan en %DEST%

rem --- 4. monitor.exe ---
:monitor
if not defined MPKG goto :json
if /I "%MPKG%"=="%DEST%" goto :json
if not exist "%MPKG%\_internal_monitor" (
echo [AVISO] Falta _internal_monitor junto a monitor.exe ^- se omite el monitor
goto :json
)
if exist "%DEST%\_internal_monitor" rmdir /s /q "%DEST%\_internal_monitor"
robocopy "%MPKG%\_internal_monitor" "%DEST%\_internal_monitor" /E /NFL /NDL /NJH /NJS /NP
if errorlevel 8 (
echo [ERROR] Fallo al copiar _internal_monitor
goto :fin_error
)
copy /y "%MPKG%\monitor.exe" "%DEST%\monitor.exe" >nul
if errorlevel 1 (
echo [ERROR] Fallo al copiar monitor.exe
goto :fin_error
)
echo [OK] monitor.exe y _internal_monitor copiados a %DEST%

rem --- 5. reglas.json ---
:json
if exist "%DEST%\reglas.json" (
echo [OK] reglas.json ya existe en %DEST% ^- no se modifica
goto :acceso
)
if exist "%SRC%\reglas.json" (
copy /y "%SRC%\reglas.json" "%DEST%\reglas.json" >nul
echo [OK] reglas.json copiado a %DEST%
goto :acceso
)
> "%DEST%\reglas.json" (
echo {
echo "total_budget_mb": 4096,
echo "intervalo_min": 5,
echo "retardo_inicio_s": 0,
echo "memoria": { "usar_solo_libre": true, "reserva_libre_mb": 128, "comprobar_cada_mb": 128 },
echo "refresco": { "no_releer_durante_min": 30, "max_refresco_mb_por_pasada": 256 },
echo "hot": {
echo "enabled": true,
echo "budget_mb": 4096,
echo "max_ficheros": 100000,
echo "min_score": 2,
echo "half_life_h": 24,
echo "min_size_mb": 0.01,
echo "max_size_mb": 512,
echo "ext": [],
echo "ext_exclude": [".log", ".tmp", ".json", ".db"],
echo "exclude": ["*c:\\windows\\*", "*c:\\programdata\\*", "*\\temp\\*"],
echo "gestionar_tipos": ["EXPLORER", "SESION"]
echo },
echo "rules": []
echo }
)
echo [OK] Creado reglas.json basico ^- editalo a tu gusto

rem --- 6. Acceso directo al monitor en el escritorio de todos los usuarios ---
:acceso
if not "%CREAR_ACCESO%"=="1" goto :tarea
if not exist "%DEST%\monitor.exe" (
echo [INFO] Sin monitor.exe en %DEST% ^- no se crea el acceso directo
goto :tarea
)
powershell -NoProfile -ExecutionPolicy Bypass -Command "try { $d=[Environment]::GetFolderPath('CommonDesktopDirectory'); $l=Join-Path $d 'MiCache Monitor.lnk'; $s=(New-Object -ComObject WScript.Shell).CreateShortcut($l); $s.TargetPath='%DEST%\monitor.exe'; $s.WorkingDirectory='%DEST%'; $s.Description='Estado de MiCache'; $s.IconLocation='%DEST%\monitor.exe,0'; $s.Save(); if ('%MONITOR_ADMIN%' -eq '1') { $b=[IO.File]::ReadAllBytes($l); $b[21]=$b[21] -bor 32; [IO.File]::WriteAllBytes($l,$b) }; exit 0 } catch { Write-Host $_.Exception.Message; exit 1 }"
if errorlevel 1 (
echo [AVISO] No se pudo crear el acceso directo del monitor.
) else (
echo [OK] Acceso directo "MiCache Monitor" creado en el escritorio
)

rem --- 7. Tarea programada: al iniciar sesion cualquier usuario, con privilegios elevados ---
rem Un solo disparador y una sola instancia a la vez (IgnoreNew). Al iniciar sesion tambien se dispara
rem tras un apagado con inicio rapido de Windows.
:tarea
echo [..] Creando la tarea programada "MiCache"...
powershell -NoProfile -ExecutionPolicy Bypass -Command "try { $a=New-ScheduledTaskAction -Execute '%DEST%\cache.exe' -WorkingDirectory '%DEST%'; $t=New-ScheduledTaskTrigger -AtLogOn; $g=(New-Object System.Security.Principal.SecurityIdentifier 'S-1-5-32-545').Translate([System.Security.Principal.NTAccount]).Value; $p=New-ScheduledTaskPrincipal -GroupId $g -RunLevel Highest; $s=New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit ([TimeSpan]::Zero) -MultipleInstances IgnoreNew -StartWhenAvailable; Register-ScheduledTask -TaskName 'MiCache' -Action $a -Trigger $t -Principal $p -Settings $s -Description 'Precarga de ficheros cache.exe' -Force | Out-Null; exit 0 } catch { Write-Host $_.Exception.Message; exit 1 }"
if errorlevel 1 (
echo [ERROR] No se pudo crear la tarea programada.
goto :fin_error
)
schtasks /query /tn MiCache >nul 2>&1
if errorlevel 1 (
echo [ERROR] La tarea MiCache no aparece tras crearla.
goto :fin_error
)
schtasks /query /tn MiCache /xml 2>nul | findstr /c:"LogonTrigger" >nul 2>&1
if errorlevel 1 echo [AVISO] La tarea no tiene el disparador de inicio de sesion.
schtasks /query /tn MiCache /xml 2>nul | findstr /c:"BootTrigger" >nul 2>&1
if not errorlevel 1 echo [AVISO] La tarea todavia tiene un disparador de arranque del sistema: puede arrancar dos instancias.
echo [OK] Tarea "MiCache" creada: ejecuta %DEST%\cache.exe al iniciar sesion cualquier usuario, con privilegios elevados

echo.
echo ==================================================
echo Instalacion terminada.
echo Carpeta : %DEST%
echo Iniciarla ya : schtasks /run /tn MiCache
echo Detenerla : schtasks /end /tn MiCache
echo Quitar la tarea : schtasks /delete /tn MiCache /f
echo Registro : %DEST%\cache.log
echo Ver estado : acceso directo "MiCache Monitor" o %DEST%\monitor.exe
echo ==================================================
echo.
choice /c SN /n /m "Iniciar MiCache ahora? [S/N] "
if errorlevel 2 goto :fin_ok
schtasks /run /tn MiCache >nul 2>&1
echo [..] Esperando 10 s para comprobar el arranque...
timeout /t 10 /nobreak >nul
findstr /c:"monitor ETW activo" "%DEST%\cache.log" >nul 2>&1
if errorlevel 1 (
echo [AVISO] Aun no aparece "monitor ETW activo" en cache.log. Revisalo en unos segundos.
) else (
echo [OK] Monitor ETW activo. MiCache esta funcionando.
)

:fin_ok
pause
exit /b 0

:fin_error
echo.
echo La instalacion no se ha completado.
pause
exit /b 1
