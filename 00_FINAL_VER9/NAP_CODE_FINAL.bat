@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion
title NAP CODE FINAL - VER 9.0 (AT89S52 - DEN GIAO THONG NGA 4)

set "FINAL_DIR=%~dp0"
set "HEX_FILE=%FINAL_DIR%Ver9.0.hex"
set "AT89_CONF=%FINAL_DIR%..\04_TOOLS_NAP_CODE\at89s52_avrdude.conf"

set "PROGISP_EXE="
for %%P in (
    "D:\dowloands\Progisp 1.72\Progisp 1.72\progisp.exe"
    "%FINAL_DIR%..\04_TOOLS_NAP_CODE\progisp\progisp.exe"
    "C:\progisp172\progisp.exe"
    "D:\progisp172\progisp.exe"
) do (
    if not defined PROGISP_EXE if exist %%~P set "PROGISP_EXE=%%~P"
)

set "AVRDUDE_EXE="
set "AVRDUDE_CONF="
for %%A in (
    "%USERPROFILE%\.platformio\packages\tool-avrdude\avrdude.exe"
    "C:\Program Files (x86)\Labcenter Electronics\Proteus 8 Professional\Tools\AVRDUDE\avrdude.exe"
) do (
    if not defined AVRDUDE_EXE if exist %%~A (
        set "AVRDUDE_EXE=%%~A"
        set "AVRDUDE_CONF=%%~dpAavrdude.conf"
    )
)

echo ============================================================================
echo          NAP CODE FINAL: VER 9.0 - DEN GIAO THONG NGA 4 (AT89S52)
echo ============================================================================
echo   File HEX : "%HEX_FILE%"
echo.

if not exist "%HEX_FILE%" (
    echo [LOI] Khong tim thay "%HEX_FILE%"
    pause
    exit /b 1
)

set "USB_TYPE=NONE"
powershell -NoProfile -Command "if (Get-PnpDevice -PresentOnly -ErrorAction SilentlyContinue | Where-Object { $_.InstanceId -match 'VID_03EB&PID_C8B4' }) { exit 10 } elseif (Get-PnpDevice -PresentOnly -ErrorAction SilentlyContinue | Where-Object { $_.InstanceId -match 'VID_16C0&PID_05DC' }) { exit 20 } else { exit 0 }"
if "%ERRORLEVEL%"=="10" set "USB_TYPE=USBISP_HID"
if "%ERRORLEVEL%"=="20" set "USB_TYPE=USBASP"

if "%USB_TYPE%"=="USBASP" if defined AVRDUDE_EXE (
    echo [PHAT HIEN] USBasp - Dang nap tu dong Ver9.0.hex...
    "%AVRDUDE_EXE%" -C "%AVRDUDE_CONF%" -C "+%AT89_CONF%" -c usbasp -p at89s52 -B 10 -U flash:w:"%HEX_FILE%":i
    pause
    exit /b %ERRORLEVEL%
)

echo|set /p="%HEX_FILE%"|clip
echo [OK] Da copy san duong dan Ver9.0.hex vao Clipboard:
echo      %HEX_FILE%
echo.
if defined PROGISP_EXE (
    echo [INFO] Dang mo ProgISP 1.72...
    echo   Trong ProgISP: Chon AT89S52 -^> Load Flash -^> Ctrl+V -^> Enter -^> Auto
    for %%F in ("%PROGISP_EXE%") do start "" /D "%%~dpF" "%%~fF"
) else (
    echo [LUU Y] Hay mo ProgISP thu cong -^> Load Flash -^> Ctrl+V -^> Auto.
    pause
)
exit /b 0
