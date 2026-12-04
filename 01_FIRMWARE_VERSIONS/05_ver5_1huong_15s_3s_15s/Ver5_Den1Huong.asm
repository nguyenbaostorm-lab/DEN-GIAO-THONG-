;==============================================================================
; DEN GIAO THONG 1 HUONG DEM NGUOC: DO 15s -> XANH 15s -> VANG 3s
; Vi dieu khien : AT89S52 (8051) - Thach anh 12 MHz
; LED 7 doan    : YH-3942S-18 (Duong chung) + 2 transistor S8050 / C1815
; File HEX      : hex/Ver5_Den1Huong.hex
;==============================================================================
; SO DO PHAN BO CHAN (KHOP 100% MACH BAN DANG CHAY):
;   P1.0 - P1.6 : 7 doan a..g (Anode chung, muc 0 = SANG, tro 68-150 Ohm)
;   P2.0        : Quet HANG DON VI (qua S8050/C1815 -> muc HIGH (1) = BAT)
;   P2.1        : Quet HANG CHUC   (qua S8050/C1815 -> muc HIGH (1) = BAT)
;   P2.3        : Den DO   (15s, Anode +5V qua tro 330R, Cathode ve P2.3 -> 0 = SANG)
;   P2.4        : Den VANG (3s,  Anode +5V qua tro 330R, Cathode ve P2.4 -> 0 = SANG)
;   P2.5        : Den XANH (15s, Anode +5V qua tro 330R, Cathode ve P2.5 -> 0 = SANG)
;==============================================================================

TIME_DO     EQU 15
TIME_XANH   EQU 15
TIME_VANG   EQU 3

DIG_DONVI   BIT P2.0            ; Muc 1 (HIGH) = BAT -> hang don vi
DIG_CHUC    BIT P2.1            ; Muc 1 (HIGH) = BAT -> hang chuc

LED_DO      BIT P2.3            ; Muc 0 (LOW)  = SANG (chan 24)
LED_VANG    BIT P2.4            ; Muc 0 (LOW)  = SANG (chan 25)
LED_XANH    BIT P2.5            ; Muc 0 (LOW)  = SANG (chan 26)

            ORG 0000H
            LJMP MAIN

MAIN:
            MOV     SP, #60H
            MOV     P1, #0FFH           ; Tat het 7 doan
            CLR     DIG_DONVI           ; Tat ca 2 LED 7 doan
            CLR     DIG_CHUC
            LCALL   ALL_LIGHTS_OFF      ; Tat het 3 den giao thong
            MOV     TMOD, #01H          ; Timer 0 Mode 1 (16-bit)

LOOP_GT:
            ;------------------------------------------------------------------
            ; PHA 1: DEN DO (15 giay dem nguoc: 15 -> 01)
            ;------------------------------------------------------------------
            LCALL   ALL_LIGHTS_OFF
            CLR     LED_DO              ; Bat den DO
            MOV     R0, #TIME_DO
            MOV     R3, #TIME_DO
PHA_DO:
            LCALL   DISPLAY_1S
            DEC     R0
            DJNZ    R3, PHA_DO

            ;------------------------------------------------------------------
            ; PHA 2: DEN XANH (15 giay dem nguoc: 15 -> 01)
            ;------------------------------------------------------------------
            LCALL   ALL_LIGHTS_OFF
            CLR     LED_XANH            ; Bat den XANH
            MOV     R0, #TIME_XANH
            MOV     R3, #TIME_XANH
PHA_XANH:
            LCALL   DISPLAY_1S
            DEC     R0
            DJNZ    R3, PHA_XANH

            ;------------------------------------------------------------------
            ; PHA 3: DEN VANG (3 giay dem nguoc: 03 -> 01)
            ;------------------------------------------------------------------
            LCALL   ALL_LIGHTS_OFF
            CLR     LED_VANG            ; Bat den VANG
            MOV     R0, #TIME_VANG
            MOV     R3, #TIME_VANG
PHA_VANG:
            LCALL   DISPLAY_1S
            DEC     R0
            DJNZ    R3, PHA_VANG

            LJMP    LOOP_GT

;==============================================================================
; TAT CA 3 DEN GIAO THONG (AN TOAN TRUOC KHI CHUYEN PHA)
;==============================================================================
ALL_LIGHTS_OFF:
            SETB    LED_DO
            SETB    LED_VANG
            SETB    LED_XANH
            RET

;==============================================================================
; QUET 2 LED HIEN THI SO R0 (00..99) TRONG 1 GIAY (100 vong x 10 ms = 1000 ms)
;==============================================================================
DISPLAY_1S:
            MOV     A, R0
            MOV     B, #10
            DIV     AB
            MOV     R4, A               ; Hang chuc
            MOV     R5, B               ; Hang don vi

            MOV     DPTR, #MA_7DOAN
            MOV     R2, #100            ; 100 x (5 ms + 5 ms) = 1000 ms = 1 giay

SCAN_LOOP:
            ; --- Quet HANG CHUC (P2.1 = HIGH) trong 5 ms ---
            CLR     DIG_CHUC
            CLR     DIG_DONVI
            MOV     A, R4
            MOVC    A, @A+DPTR
            MOV     P1, A
            SETB    DIG_CHUC
            LCALL   DELAY_5MS

            ; --- Quet HANG DON VI (P2.0 = HIGH) trong 5 ms ---
            CLR     DIG_CHUC
            CLR     DIG_DONVI
            MOV     A, R5
            MOVC    A, @A+DPTR
            MOV     P1, A
            SETB    DIG_DONVI
            LCALL   DELAY_5MS

            DJNZ    R2, SCAN_LOOP

            CLR     DIG_CHUC
            CLR     DIG_DONVI
            RET

;==============================================================================
; TAO TRE 5 ms BANG TIMER 0 (12 MHz -> 0xEC78 = 65536 - 5000)
;==============================================================================
DELAY_5MS:
            MOV     TH0, #0ECH
            MOV     TL0, #78H
            CLR     TF0
            SETB    TR0
WAIT_TF0:
            JNB     TF0, WAIT_TF0
            CLR     TR0
            CLR     TF0
            RET

;==============================================================================
; BANG MA LED 7 DOAN ANODE CHUNG (a=P1.0 ... g=P1.6, P1.7=1)
;==============================================================================
MA_7DOAN:
            DB      0C0H, 0F9H, 0A4H, 0B0H, 99H ; 0, 1, 2, 3, 4
            DB      92H,  82H,  0F8H, 80H,  90H ; 5, 6, 7, 8, 9

            END
