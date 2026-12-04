;==============================================================================
; VER 7: DEN GIAO THONG NGA 4 DU 6 DEN (P2.2 - P2.7, MUC HIGH = SANG)
; Vi dieu khien : AT89S52 (8051) - Thach anh 12 MHz
; LED 7 doan    : YH-3942S-18 (Duong chung) + 2 transistor S8050 / C1815
; File HEX      : hex/Ver7_Nga4_6Den.hex
;==============================================================================
; SO DO PHAN BO CHAN:
;   P1.0 - P1.6 : 7 doan a..g (Anode chung, muc 0 = SANG)
;   P2.0        : Quet HANG DON VI -> muc HIGH (1) = BAT
;   P2.1        : Quet HANG CHUC   -> muc HIGH (1) = BAT
;   P2.2        : Den DO   Huong A (Active-HIGH: 1 = SANG, 0 = TAT)
;   P2.3        : Den VANG Huong A (Active-HIGH: 1 = SANG, 0 = TAT)
;   P2.4        : Den XANH Huong A (Active-HIGH: 1 = SANG, 0 = TAT)
;   P2.5        : Den DO   Huong B (Active-HIGH: 1 = SANG, 0 = TAT)
;   P2.6        : Den VANG Huong B (Active-HIGH: 1 = SANG, 0 = TAT)
;   P2.7        : Den XANH Huong B (Active-HIGH: 1 = SANG, 0 = TAT)
;==============================================================================
; CHU KY 4 PHA AN TOAN (KHONG BAO GIO 2 HUONG CUNG XANH):
;   Pha 1 (15s) : Xanh A (P2.4) + Do B (P2.5)   -> dem nguoc 15 -> 01
;   Pha 2 (3s)  : Vang A (P2.3) + Do B (P2.5)   -> dem nguoc 03 -> 01
;   Pha 3 (15s) : Do A   (P2.2) + Xanh B (P2.7) -> dem nguoc 15 -> 01
;   Pha 4 (3s)  : Do A   (P2.2) + Vang B (P2.6) -> dem nguoc 03 -> 01
;   Co Dead-Time 200 us chong lem bong giua 2 chu so LED 7 doan.
;==============================================================================

TIME_XANH   EQU 15
TIME_VANG   EQU 3

DIG_DONVI   BIT P2.0            ; Muc 1 (HIGH) = BAT -> hang don vi
DIG_CHUC    BIT P2.1            ; Muc 1 (HIGH) = BAT -> hang chuc

LED_DO_A    BIT P2.2            ; Active-HIGH: SETB (1) = SANG, CLR (0) = TAT
LED_VANG_A  BIT P2.3
LED_XANH_A  BIT P2.4

LED_DO_B    BIT P2.5
LED_VANG_B  BIT P2.6
LED_XANH_B  BIT P2.7

            ORG 0000H
            LJMP MAIN

MAIN:
            MOV     SP, #60H
            MOV     P1, #0FFH           ; Tat het 7 doan
            MOV     P2, #00H            ; Tat het 2 chan quet va 6 den (muc 0 = TAT)
            MOV     TMOD, #01H          ; Timer 0 Mode 1 (16-bit)

LOOP_NGA4:
            ;------------------------------------------------------------------
            ; PHA 1 (15s): Huong A XANH (P2.4=1), Huong B DO (P2.5=1)
            ;------------------------------------------------------------------
            LCALL   ALL_LIGHTS_OFF
            SETB    LED_XANH_A
            SETB    LED_DO_B
            MOV     R0, #TIME_XANH
            MOV     R3, #TIME_XANH
PHA1_LOOP:
            LCALL   DISPLAY_1S
            DEC     R0
            DJNZ    R3, PHA1_LOOP

            ;------------------------------------------------------------------
            ; PHA 2 (3s): Huong A VANG (P2.3=1), Huong B DO (P2.5=1)
            ;------------------------------------------------------------------
            LCALL   ALL_LIGHTS_OFF
            SETB    LED_VANG_A
            SETB    LED_DO_B
            MOV     R0, #TIME_VANG
            MOV     R3, #TIME_VANG
PHA2_LOOP:
            LCALL   DISPLAY_1S
            DEC     R0
            DJNZ    R3, PHA2_LOOP

            ;------------------------------------------------------------------
            ; PHA 3 (15s): Huong A DO (P2.2=1), Huong B XANH (P2.7=1)
            ;------------------------------------------------------------------
            LCALL   ALL_LIGHTS_OFF
            SETB    LED_DO_A
            SETB    LED_XANH_B
            MOV     R0, #TIME_XANH
            MOV     R3, #TIME_XANH
PHA3_LOOP:
            LCALL   DISPLAY_1S
            DEC     R0
            DJNZ    R3, PHA3_LOOP

            ;------------------------------------------------------------------
            ; PHA 4 (3s): Huong A DO (P2.2=1), Huong B VANG (P2.6=1)
            ;------------------------------------------------------------------
            LCALL   ALL_LIGHTS_OFF
            SETB    LED_DO_A
            SETB    LED_VANG_B
            MOV     R0, #TIME_VANG
            MOV     R3, #TIME_VANG
PHA4_LOOP:
            LCALL   DISPLAY_1S
            DEC     R0
            DJNZ    R3, PHA4_LOOP

            LJMP    LOOP_NGA4

;==============================================================================
; TAT TOAN BO 6 DEN GIAO THONG (AN TOAN TRUOC KHI CHUYEN PHA)
;==============================================================================
ALL_LIGHTS_OFF:
            CLR     LED_DO_A
            CLR     LED_VANG_A
            CLR     LED_XANH_A
            CLR     LED_DO_B
            CLR     LED_VANG_B
            CLR     LED_XANH_B
            RET

;==============================================================================
; QUET 2 LED CO DEAD-TIME 200 us CHONG LEM BONG (100 vong x 10 ms = 1 giay)
;==============================================================================
DISPLAY_1S:
            MOV     A, R0
            MOV     B, #10
            DIV     AB
            MOV     R4, A               ; Hang chuc
            MOV     R5, B               ; Hang don vi

            MOV     DPTR, #MA_7DOAN
            MOV     R2, #100            ; 100 x (5 ms + 5 ms) = 1000 ms = 1s

SCAN_LOOP:
            ; --- KHUNG 1: HANG CHUC (P2.1 = HIGH) ---
            CLR     DIG_CHUC
            CLR     DIG_DONVI
            MOV     P1, #0FFH
            LCALL   DELAY_200US
            MOV     A, R4
            MOVC    A, @A+DPTR
            MOV     P1, A
            SETB    DIG_CHUC
            LCALL   DELAY_4800US

            ; --- KHUNG 2: HANG DON VI (P2.0 = HIGH) ---
            CLR     DIG_CHUC
            CLR     DIG_DONVI
            MOV     P1, #0FFH
            LCALL   DELAY_200US
            MOV     A, R5
            MOVC    A, @A+DPTR
            MOV     P1, A
            SETB    DIG_DONVI
            LCALL   DELAY_4800US

            DJNZ    R2, SCAN_LOOP

            CLR     DIG_CHUC
            CLR     DIG_DONVI
            MOV     P1, #0FFH
            RET

;==============================================================================
; DEAD-TIME 200 us (0xFF38 @ 12 MHz)
;==============================================================================
DELAY_200US:
            MOV     TH0, #0FFH
            MOV     TL0, #38H
            CLR     TF0
            SETB    TR0
WAIT_200:
            JNB     TF0, WAIT_200
            CLR     TR0
            CLR     TF0
            RET

;==============================================================================
; THOI GIAN SANG 4.8 ms (0xED40 @ 12 MHz)
;==============================================================================
DELAY_4800US:
            MOV     TH0, #0EDH
            MOV     TL0, #40H
            CLR     TF0
            SETB    TR0
WAIT_4800:
            JNB     TF0, WAIT_4800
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
