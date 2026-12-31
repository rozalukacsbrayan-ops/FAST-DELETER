@echo off
title Fast Deleter v1.2
color 0b
mode con: cols=85 lines=28

:MENU
cls
echo ====================================================================================
echo                                  FAST DELETER v1.2
echo ====================================================================================
echo.
echo   Selecciona una opcion:
echo.
echo   [1] Crear archivos
echo   [2] Eliminar archivos
echo   [3] Salir
echo.
echo ====================================================================================
set /p opcion="> Elige una opcion (1-3): "

if "%opcion%"=="1" goto CREAR
if "%opcion%"=="2" goto ELIMINAR
if "%opcion%"=="3" exit
goto MENU

:: ====================================================================================
:: SECCION 1: CREAR ARCHIVOS
:: ====================================================================================
:CREAR
cls
echo ====================================================================================
echo                             FAST DELETER - CREAR ARCHIVO
echo ====================================================================================
echo.
set /p nombre="1. Nombre del archivo (sin extension): "
set /p formato="2. Formato del archivo (ej: txt, bat, html, log): "
echo.
echo 3. Ruta donde se guardara (ej: %USERPROFILE%\Desktop):
echo    (Deja en blanco y presiona Enter para guardar en el Escritorio por defecto)
set /p ruta="> Ruta: "

if "%ruta%"=="" set "ruta=%USERPROFILE%\Desktop"
set "formato=%formato:.=%"

if not exist "%ruta%" (
    echo.
    echo [!] La carpeta no existe. Creandola...
    mkdir "%ruta%"
)

set "archivoFinal=%ruta%\%nombre%.%formato%"

:: Crear el archivo vacio inicialmente
type nul > "%archivoFinal%"

:ELEGIR_CONTENIDO
cls
echo ====================================================================================
echo                             CONTENIDO DEL ARCHIVO
echo ====================================================================================
echo.
echo   Como deseas crear "%nombre%.%formato%"?
echo.
echo   [1] Con contenido (Escribir texto o codigo dentro)
echo   [2] Sin contenido (Dejar el archivo completamente vacio)
echo.
echo ====================================================================================
set /p opCont="> Elige una opcion (1-2): "

if "%opCont%"=="1" goto EDITOR_MULTILINEA
if "%opCont%"=="2" goto ARCHIVO_LISTO
goto ELEGIR_CONTENIDO

:EDITOR_MULTILINEA
cls
echo ====================================================================================
echo                    ESCRIBIENDO CONTENIDO EN: %nombre%.%formato%
echo ====================================================================================
echo.
echo   Escribe el texto que ira dentro del archivo (puedes usar varias lineas).
echo   Cuando termines, escribe la palabra   FIN   en una linea nueva y pulsa Enter.
echo.
echo ------------------------------------------------------------------------------------

:ESCRIBIR_LINEA
set "linea="
set /p "linea=> "
if /i "%linea%"=="FIN" goto ARCHIVO_LISTO

setlocal enabledelayedexpansion
echo(!linea!>> "%archivoFinal%"
endlocal
goto ESCRIBIR_LINEA

:ARCHIVO_LISTO
echo.
echo ====================================================================================
echo [OK] Archivo creado y guardado exitosamente en:
echo      "%archivoFinal%"
echo ====================================================================================
echo.
pause
goto MENU

:: ====================================================================================
:: SECCION 2: ELIMINAR ARCHIVOS
:: ====================================================================================
:ELIMINAR
cls
echo ====================================================================================
echo                            FAST DELETER - ELIMINAR ARCHIVO
echo ====================================================================================
echo.
echo   Como deseas seleccionar el archivo a eliminar?
echo.
echo   [1] Escribir nombre y formato (en el Escritorio o ruta manual)
echo   [2] Elegir desde el Explorador de Archivos (Ventana grafica)
echo   [3] Volver al menu principal
echo.
echo ====================================================================================
set /p opElim="> Elige una opcion (1-3): "

if "%opElim%"=="1" goto ELIM_MANUAL
if "%opElim%"=="2" goto ELIM_EXPLORADOR
if "%opElim%"=="3" goto MENU
goto ELIMINAR

:ELIM_MANUAL
cls
echo ====================================================================================
echo                         ELIMINAR POR NOMBRE Y FORMATO
echo ====================================================================================
echo.
set /p delNombre="1. Nombre del archivo (sin extension): "
set /p delFormato="2. Formato del archivo (ej: txt, png, bat): "
echo.
echo 3. Carpeta donde esta el archivo (deja en blanco para buscar en el Escritorio):
set /p delRuta="> Ruta: "

if "%delRuta%"=="" set "delRuta=%USERPROFILE%\Desktop"
set "delFormato=%delFormato:.=%"
set "objetivo=%delRuta%\%delNombre%.%delFormato%"

if not exist "%objetivo%" (
    echo.
    echo [ERROR] No se encontro el archivo:
    echo         "%objetivo%"
    echo.
    pause
    goto ELIMINAR
)

goto CONFIRMAR_BORRADO

:ELIM_EXPLORADOR
cls
echo ====================================================================================
echo                      SELECCIONANDO DESDE EXPLORADOR DE ARCHIVOS
echo ====================================================================================
echo.
echo Abriendo ventana de seleccion... Por favor elige el archivo en la ventana emergente.

set "objetivo="
for /f "delims=" %%I in ('powershell -NoProfile -Command "Add-Type -AssemblyName System.Windows.Forms; $f = New-Object System.Windows.Forms.OpenFileDialog; $f.Title = 'Fast Deleter - Selecciona el archivo a eliminar'; $f.InitialDirectory = [Environment]::GetFolderPath('Desktop'); if($f.ShowDialog() -eq 'OK'){ Write-Output $f.FileName }"') do set "objetivo=%%I"

if "%objetivo%"=="" (
    echo.
    echo [!] No seleccionaste ningun archivo.
    timeout /t 2 >nul
    goto ELIMINAR
)

:CONFIRMAR_BORRADO
cls
echo ====================================================================================
echo                             CONFIRMACION DE SEGURIDAD
echo ====================================================================================
echo.
echo   Estas seguro de que deseas eliminar permanentemente este archivo?
echo.
echo   ARCHIVO: "%objetivo%"
echo.
echo   [S] Si, eliminar ahora
echo   [N] No, cancelar
echo.
set /p confirmar="> Confirmar (S/N): "

if /i "%confirmar%"=="S" (
    del /f /q "%objetivo%"
    if not exist "%objetivo%" (
        echo.
        echo [OK] Archivo eliminado correctamente.
    ) else (
        echo.
        echo [ERROR] No se pudo eliminar. Puede que este en uso o requiera permisos.
    )
) else (
    echo.
    echo [!] Operacion cancelada. El archivo esta a salvo.
)

echo.
pause
goto MENU
