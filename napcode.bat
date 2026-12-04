@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion
title Nap Code AT89S52 - Chon Phien Ban (Ver 1 / Ver 2 / Ver 3 / Ver 4)

set "ROOT=%~dp0"
set "HEX_DIR=%ROOT%03_HEX_NAP_MACH"
set "AT89_CONF=%ROOT%04_TOOLS_NAP_CODE\at89s52_avrdude.conf"

:: ============================================================================
:: TU DONG TIM PROGISP.EXE VA AVRDUDE.EXE TREN MAY
:: ============================================================================
set "PROGISP_EXE="
for %%P in (
    "D:\dowloands\Progisp 1.72\Progisp 1.72\progisp.exe"
    "%ROOT%04_TOOLS_NAP_CODE\progisp\progisp.exe"
    "%ROOT%04_TOOLS_NAP_CODE\progisp172\progisp.exe"
    "%ROOT%progisp\progisp.exe"
    "%ROOT%progisp172\progisp.exe"
    "%ROOT%progisp.exe"
    "C:\progisp172\progisp.exe"
    "C:\ProgISP\progisp.exe"
    "D:\progisp172\progisp.exe"
    "D:\ProgISP\progisp.exe"
) do (
    if not defined PROGISP_EXE if exist %%~P set "PROGISP_EXE=%%~P"
)

set "AVRDUDE_EXE="
set "AVRDUDE_CONF="
for %%A in (
    "%USERPROFILE%\.platformio\packages\tool-avrdude\avrdude.exe"
    "C:\Program Files (x86)\Labcenter Electronics\Proteus 8 Professional\Tools\AVRDUDE\avrdude.exe"
    "C:\Program Files\Labcenter Electronics\Proteus 8 Professional\Tools\AVRDUDE\avrdude.exe"
) do (
    if not defined AVRDUDE_EXE if exist %%~A (
        set "AVRDUDE_EXE=%%~A"
        set "AVRDUDE_CONF=%%~dpAavrdude.conf"
    )
)

:MENU_VER
cls
set "S1=[CHUA CO FILE]"
set "S2=[CHUA CO FILE]"
set "S3=[CHUA CO FILE]"
set "S4=[CHUA CO FILE]"
set "ST=[CHUA CO FILE]"
set "S0=[CHUA CO FILE]"
set "SF=[CHUA CO FILE]"
set "S2D=[CHUA CO FILE]"
set "S19=[CHUA CO FILE]"
set "S78=[CHUA CO FILE]"
set "S99F=[CHUA CO FILE]"
set "SV5=[CHUA CO FILE]"
set "SV6L=[CHUA CO FILE]"
set "SV6H=[CHUA CO FILE]"
set "SV7=[CHUA CO FILE]"
set "SBLK=[CHUA CO FILE]"
set "SP25=[CHUA CO FILE]"
set "SP36=[CHUA CO FILE]"
set "SP47=[CHUA CO FILE]"
set "SV8=[CHUA CO FILE]"
set "SV9=[CHUA CO FILE]"
if exist "%HEX_DIR%\Ver1.hex" set "S1=[SAN SANG]"
if exist "%HEX_DIR%\Ver2.hex" set "S2=[SAN SANG]"
if exist "%HEX_DIR%\Ver3.hex" set "S3=[SAN SANG]"
if exist "%HEX_DIR%\Ver4.hex" set "S4=[SAN SANG]"
if exist "%HEX_DIR%\Test_0_9.hex" set "ST=[SAN SANG]"
if exist "%HEX_DIR%\Test_So_0.hex" set "S0=[SAN SANG]"
if exist "%HEX_DIR%\Test_1_0_Nhanh.hex" set "SF=[SAN SANG]"
if exist "%HEX_DIR%\Test_2So_C1815.hex" set "S2D=[SAN SANG]"
if exist "%HEX_DIR%\Test_So_19.hex" set "S19=[SAN SANG]"
if exist "%HEX_DIR%\Test_So_78.hex" set "S78=[SAN SANG]"
if exist "%HEX_DIR%\Test_00_99_Nhanh.hex" set "S99F=[SAN SANG]"
if exist "%HEX_DIR%\Ver5_Den1Huong.hex" set "SV5=[SAN SANG]"
if exist "%HEX_DIR%\Ver6_FixNhieu_ActiveLow.hex" set "SV6L=[SAN SANG]"
if exist "%HEX_DIR%\Ver6_FixNhieu_ActiveHigh.hex" set "SV6H=[SAN SANG]"
if exist "%HEX_DIR%\Ver7_Nga4_6Den.hex" set "SV7=[SAN SANG]"
if exist "%HEX_DIR%\Test_Blink_All.hex" set "SBLK=[SAN SANG]"
if exist "%HEX_DIR%\Test_P22_P25.hex" set "SP25=[SAN SANG]"
if exist "%HEX_DIR%\Test_P23_P26.hex" set "SP36=[SAN SANG]"
if exist "%HEX_DIR%\Test_P24_P27.hex" set "SP47=[SAN SANG]"
if exist "%HEX_DIR%\Ver8_Nga4.hex" set "SV8=[SAN SANG]"
if exist "%HEX_DIR%\Ver9.0.hex" set "SV9=[SAN SANG]"

echo ============================================================================
echo          NAP CODE AT89S52 - DEN GIAO THONG NGA 4 (CHON PHIEN BAN)
echo ============================================================================
echo.
echo   [1] Ver 1 - ASM 15s/3s/18s  (2 port P0 & P1)            %S1%
echo   [2] Ver 2 - Keil C 25s/3s/28s (Quet 4 LED P0 + P1.0-3)  %S2%
echo   [3] Ver 3 - Keil C nang cao (Dem & Khan cap P3.2/P3.3)  %S3%
echo   [4] Ver 4 - ASM 25s/3s/28s  (Quet 4 LED P0 + P1.0-3)    %S4%
echo   [5] Test LED 7 doan: Dem 0 -^> 9 tren ca 4 so (1s/so)    %ST%
echo   [6] Test LED 7 doan: Sang co dinh so 0 (0000)           %S0%
echo   [7] Test LED 7 doan: Chay 1 -^> 0 tren P1.0-P1.6 (500ms) %SF%
echo   [8] Test 2 so 00 -^> 99 (P2.1 chuc, P2.0 donvi, HIGH=BAT) %S2D%
echo   [9] Test 2 so co dinh: 19 (P2.0=so 1, P2.1=so 9)        %S19%
echo   [B] Test 2 so co dinh: 78 (P2.1 chuc=7, P2.0 donvi=8)   %S78%
echo   [C] Test 2 so 00 -^> 99 NHANH (0.1s/so, HIGH=BAT)        %S99F%
echo   [D] Ver 5 - Den GT 1 huong (Do 15s / Xanh 15s / Vang 3s)%SV5%
echo   [E] Ver 6 - FIX NHIEU (3 den mac +5V / muc 0 = SANG)    %SV6L%
echo   [F] Ver 6 - FIX NHIEU (3 den mac GND / muc 1 = SANG)    %SV6H%
echo   [G] Ver 7 - NGA 4 DU 6 DEN (P2.2-P2.7, muc 1 = SANG)    %SV7%
echo   [H] Test nhap nhay TAT CA 6 den P2.2-P2.7 + so 88 (0.5s)%SBLK%
echo   [I] Test chi sang 2 chan P2.2 va P2.5 (2 den Do)        %SP25%
echo   [J] Test chi sang 2 chan P2.3 va P2.6 (2 den Vang)      %SP36%
echo   [K] Test chi sang 2 chan P2.4 va P2.7 (2 den Xanh)      %SP47%
echo   [L] Ver 8 - NGA 4 (2.2+2.7 15s -^> 2.3+2.6 3s -^> 2.5+2.4) %SV8%
echo   [M] Ver 9.0 - NGA 4 xuat DONG THOI P0 & P1 (chung P2.0/1)%SV9%
echo   [A] Liet ke va chon file .hex khac trong thu muc hex\
echo   [0] Thoat
echo.
echo ============================================================================
set "VER_CHOICE="
set /p "VER_CHOICE=Chon phien ban muon nap [1-9, A-M, 0 de thoat]: "

if "%VER_CHOICE%"=="0" exit /b 0
if "%VER_CHOICE%"=="1" set "HEX_FILE=%HEX_DIR%\Ver1.hex" & set "VER_NAME=Ver 1 (ASM 15s/3s/18s)" & goto :CHECK_HEX
if "%VER_CHOICE%"=="2" set "HEX_FILE=%HEX_DIR%\Ver2.hex" & set "VER_NAME=Ver 2 (Keil C 25s/3s/28s)" & goto :CHECK_HEX
if "%VER_CHOICE%"=="3" set "HEX_FILE=%HEX_DIR%\Ver3.hex" & set "VER_NAME=Ver 3 (Keil C nang cao)" & goto :CHECK_HEX
if "%VER_CHOICE%"=="4" set "HEX_FILE=%HEX_DIR%\Ver4.hex" & set "VER_NAME=Ver 4 (ASM Quet 4 LED)" & goto :CHECK_HEX
if "%VER_CHOICE%"=="5" set "HEX_FILE=%HEX_DIR%\Test_0_9.hex" & set "VER_NAME=Test LED 0 -> 9 (1s/so)" & goto :CHECK_HEX
if "%VER_CHOICE%"=="6" set "HEX_FILE=%HEX_DIR%\Test_So_0.hex" & set "VER_NAME=Test Sang So 0 (0000)" & goto :CHECK_HEX
if "%VER_CHOICE%"=="7" set "HEX_FILE=%HEX_DIR%\Test_1_0_Nhanh.hex" & set "VER_NAME=Test 1 -> 0 tren P1.0-P1.6 (500ms)" & goto :CHECK_HEX
if "%VER_CHOICE%"=="8" set "HEX_FILE=%HEX_DIR%\Test_2So_C1815.hex" & set "VER_NAME=Test 2 So 00 -> 99 (C1815)" & goto :CHECK_HEX
if "%VER_CHOICE%"=="9" set "HEX_FILE=%HEX_DIR%\Test_So_19.hex" & set "VER_NAME=Test Co Dinh 19 (P2.0=1, P2.1=9)" & goto :CHECK_HEX
if /i "%VER_CHOICE%"=="B" set "HEX_FILE=%HEX_DIR%\Test_So_78.hex" & set "VER_NAME=Test Co Dinh 78 (P2.1=7, P2.0=8)" & goto :CHECK_HEX
if /i "%VER_CHOICE%"=="C" set "HEX_FILE=%HEX_DIR%\Test_00_99_Nhanh.hex" & set "VER_NAME=Test 2 So 00 -> 99 NHANH (0.1s/so)" & goto :CHECK_HEX
if /i "%VER_CHOICE%"=="D" set "HEX_FILE=%HEX_DIR%\Ver5_Den1Huong.hex" & set "VER_NAME=Ver 5 - Den GT 1 huong (Do 15s / Xanh 15s / Vang 3s)" & goto :CHECK_HEX
if /i "%VER_CHOICE%"=="E" set "HEX_FILE=%HEX_DIR%\Ver6_FixNhieu_ActiveLow.hex" & set "VER_NAME=Ver 6 - FIX NHIEU (3 den muc 0 = SANG)" & goto :CHECK_HEX
if /i "%VER_CHOICE%"=="F" set "HEX_FILE=%HEX_DIR%\Ver6_FixNhieu_ActiveHigh.hex" & set "VER_NAME=Ver 6 - FIX NHIEU (3 den muc 1 = SANG)" & goto :CHECK_HEX
if /i "%VER_CHOICE%"=="G" set "HEX_FILE=%HEX_DIR%\Ver7_Nga4_6Den.hex" & set "VER_NAME=Ver 7 - NGA 4 DU 6 DEN (P2.2-P2.7, HIGH=SANG)" & goto :CHECK_HEX
if /i "%VER_CHOICE%"=="H" set "HEX_FILE=%HEX_DIR%\Test_Blink_All.hex" & set "VER_NAME=Test Nhap Nhay 6 Den P2.2-P2.7 + So 88 (0.5s)" & goto :CHECK_HEX
if /i "%VER_CHOICE%"=="I" set "HEX_FILE=%HEX_DIR%\Test_P22_P25.hex" & set "VER_NAME=Test Chi Sang P2.2 va P2.5 (2 den Do)" & goto :CHECK_HEX
if /i "%VER_CHOICE%"=="J" set "HEX_FILE=%HEX_DIR%\Test_P23_P26.hex" & set "VER_NAME=Test Chi Sang P2.3 va P2.6 (2 den Vang)" & goto :CHECK_HEX
if /i "%VER_CHOICE%"=="K" set "HEX_FILE=%HEX_DIR%\Test_P24_P27.hex" & set "VER_NAME=Test Chi Sang P2.4 va P2.7 (2 den Xanh)" & goto :CHECK_HEX
if /i "%VER_CHOICE%"=="L" set "HEX_FILE=%HEX_DIR%\Ver8_Nga4.hex" & set "VER_NAME=Ver 8 - NGA 4 VONG LAP (P2.2+2.7 -> 2.3+2.6 -> 2.5+2.4)" & goto :CHECK_HEX
if /i "%VER_CHOICE%"=="M" set "HEX_FILE=%HEX_DIR%\Ver9.0.hex" & set "VER_NAME=Ver 9.0 - NGA 4 xuat dong thoi P0 va P1" & goto :CHECK_HEX
if /i "%VER_CHOICE%"=="A" goto :CUSTOM_HEX
goto :MENU_VER

:CUSTOM_HEX
echo.
echo Danh sach file .hex hien co trong "%HEX_DIR%":
echo ----------------------------------------------------------------------------
dir /b "%HEX_DIR%\*.hex" 2>nul
echo ----------------------------------------------------------------------------
set "CUSTOM_NAME="
set /p "CUSTOM_NAME=Nhap ten file .hex (vi du Ver4.hex) hoac Enter de quay lai: "
if "%CUSTOM_NAME%"=="" goto :MENU_VER
set "HEX_FILE=%HEX_DIR%\%CUSTOM_NAME%"
set "VER_NAME=%CUSTOM_NAME%"
goto :CHECK_HEX

:CHECK_HEX
echo.
if not exist "%HEX_FILE%" (
    echo [LOI] Chua co file "%HEX_FILE%".
    echo       Voi Ver 2 / Ver 3 [Keil C], hay bien dich trong Keil uVision
    echo       va xuat file .hex vao thu muc: "%HEX_DIR%"
    echo.
    pause
    goto :MENU_VER
)

echo ============================================================================
echo   DA CHON : %VER_NAME%
echo   FILE    : "%HEX_FILE%"
echo ============================================================================
echo.

:: Tu dong nhan dien mach nap dang cam
set "USB_TYPE=NONE"
powershell -NoProfile -Command "if (Get-PnpDevice -PresentOnly -ErrorAction SilentlyContinue | Where-Object { $_.InstanceId -match 'VID_03EB&PID_C8B4' }) { exit 10 } elseif (Get-PnpDevice -PresentOnly -ErrorAction SilentlyContinue | Where-Object { $_.InstanceId -match 'VID_16C0&PID_05DC' }) { exit 20 } else { exit 0 }"
if "%ERRORLEVEL%"=="10" set "USB_TYPE=USBISP_HID"
if "%ERRORLEVEL%"=="20" set "USB_TYPE=USBASP"

if "%USB_TYPE%"=="USBISP_HID" (
    echo [PHAT HIEN] Mach nap USBISP HID [VID_03EB / PID_C8B4 - ProgISP]
    goto :OPEN_PROGISP
)
if "%USB_TYPE%"=="USBASP" (
    echo [PHAT HIEN] Mach nap USBasp [VID_16C0 / PID_05DC - avrdude]
    goto :FLASH_AVRDUDE
)

echo [CHUA THAY MACH NAP] Chon cach nap thu cong:
echo   [1] Nap qua avrdude + USBasp
echo   [2] Mo ProgISP 1.72 + copy san duong dan file HEX
echo   [0] Quay lai menu chon Ver
echo.
set "MODE_CHOICE="
set /p "MODE_CHOICE=Nhap lua chon [1/2/0]: "
if "%MODE_CHOICE%"=="1" goto :FLASH_AVRDUDE
if "%MODE_CHOICE%"=="2" goto :OPEN_PROGISP
goto :MENU_VER

:: ============================================================================
:: NAP QUA AVRDUDE + USBASP
:: ============================================================================
:FLASH_AVRDUDE
echo.
if not defined AVRDUDE_EXE (
    echo [LOI] Khong tim thay avrdude.exe tren may.
    pause
    goto :MENU_VER
)

echo [INFO] Dang nap %VER_NAME% vao AT89S52...
"%AVRDUDE_EXE%" -C "%AVRDUDE_CONF%" -C "+%AT89_CONF%" -c usbasp -p at89s52 -B 10 -U flash:w:"%HEX_FILE%":i

if errorlevel 1 (
    echo.
    echo [THAT BAI] Khong nap duoc qua avrdude.
    echo   - Kiem tra driver libusb-win32 [Zadig], 6 day ISP va thach anh 12MHz.
) else (
    echo.
    echo [THANH CONG] Da nap xong %VER_NAME% vao AT89S52!
)
echo.
pause
goto :MENU_VER

:: ============================================================================
:: MO PROGISP 1.72 + TU COPY DUONG DAN FILE HEX VAO CLIPBOARD
:: ============================================================================
:OPEN_PROGISP
echo.
echo|set /p="%HEX_FILE%"|clip
echo [OK] Da copy san duong dan file HEX vao Clipboard:
echo      %HEX_FILE%
echo.

if defined PROGISP_EXE (
    echo [INFO] Dang mo ProgISP: "%PROGISP_EXE%"
    echo.
    echo   Cac buoc nap trong ProgISP:
    echo     1. Select Chip : AT89S52
    echo     2. Tich chon   : Chip Erase + Program Flash + Verify Flash
    echo     3. Bam "Load Flash" -^> nhan Ctrl+V -^> Enter
    echo     4. Bam "Auto" de nap
    for %%F in ("%PROGISP_EXE%") do start "" /D "%%~dpF" "%%~fF"
) else (
    echo [LUU Y] Chua tim thay progisp.exe tren may.
    echo         Duong dan "%HEX_FILE%" da duoc copy san vao Clipboard!
    echo         Ban chi can mo ProgISP -^> Load Flash -^> Ctrl+V -^> Auto.
)
echo.
pause
goto :MENU_VER
