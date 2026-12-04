;==============================================================================
; VER 9.0: DEN GIAO THONG NGA 4 - XUAT DONG THOI 2 BO LED 7 DOAN (P0 VA P1)
; Vi dieu khien : AT89S52 (8051) - Thach anh 12 MHz
; File HEX      : hex/Ver9.0.hex
;==============================================================================
; PHAN BO CHAN:
;   P0.0 - P0.6 : Bo LED 7 doan so 2 (a..g, Anode chung, muc 0 = SANG)
;                 * LUU Y: Port 0 BAT BUOC co thanh tro keo len 10 kOhm len +5V
;   P1.0 - P1.6 : Bo LED 7 doan so 1 (a..g, Anode chung, muc 0 = SANG)
;                 -> P0 va P1 hien thi CUNG 1 SO dem nguoc giong het nhau!
;   P2.0        : Quet chung HANG DON VI cho ca 2 bo (HIGH = 1 -> BAT)
;   P2.1        : Quet chung HANG CHUC   cho ca 2 bo (HIGH = 1 -> BAT)
;   P2.2        : Den DO   Huong A (Active-HIGH: 1 = SANG)
;   P2.3        : Den VANG Huong A (Active-HIGH: 1 = SANG)
;   P2.4        : Den XANH Huong A (Active-HIGH: 1 = SANG)
;   P2.5        : Den DO   Huong B (Active-HIGH: 1 = SANG)
;   P2.6        : Den VANG Huong B (Active-HIGH: 1 = SANG)
;   P2.7        : Den XANH Huong B (Active-HIGH: 1 = SANG)
;==============================================================================
; VONG LAP 4 PHA AN TOAN (KHONG BAO GIO 2 HUONG CUNG XANH):
;   Pha 1 (15s) : P2.2 (Do A)   + P2.7 (Xanh B) -> dem nguoc 15 -> 01
;   Pha 2 (3s)  : P2.3 (Vang A) + P2.6 (Vang B) -> dem nguoc 03 -> 01
;   Pha 3 (15s) : P2.5 (Do B)   + P2.4 (Xanh A) -> dem nguoc 15 -> 01
;   Pha 4 (3s)  : P2.3 (Vang A) + P2.6 (Vang B) -> dem nguoc 03 -> 01
;   Co Dead-Time 200 us chong lem bong tren ca P0 va P1.
;==============================================================================

TIME_15S    EQU 15
TIME_3S     EQU 3

DIG_DONVI   BIT P2.0            ; Muc 1 (HIGH) = BAT -> hang don vi (chung 2 bo)
DIG_CHUC    BIT P2.1            ; Muc 1 (HIGH) = BAT -> hang chuc   (chung 2 bo)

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
            MOV     P0, #0FFH           ; Tat het 7 doan tren Port 0
            MOV     P1, #0FFH           ; Tat het 7 doan tren Port 1
            MOV     P2, #00H            ; Tat het 2 chan quet va 6 den
            MOV     TMOD, #01H          ; Timer 0 Mode 1 (16-bit)

LOOP_VER9:
            ;------------------------------------------------------------------
            ; PHA 1 (15s): P2.2 (Do A) + P2.7 (Xanh B) -> dem nguoc 15 -> 01
            ;------------------------------------------------------------------
            LCALL   ALL_LIGHTS_OFF
            SETB    LED_DO_A            ; P2.2 = 1
            SETB    LED_XANH_B          ; P2.7 = 1
            MOV     R0, #TIME_15S
            MOV     R3, #TIME_15S
PHA1_LOOP:
            LCALL   DISPLAY_1S
            DEC     R0
            DJNZ    R3, PHA1_LOOP

            ;------------------------------------------------------------------
            ; PHA 2 (3s): P2.3 (Vang A) + P2.6 (Vang B) -> dem nguoc 03 -> 01
            ;------------------------------------------------------------------
            LCALL   ALL_LIGHTS_OFF
            SETB    LED_VANG_A          ; P2.3 = 1
            SETB    LED_VANG_B          ; P2.6 = 1
            MOV     R0, #TIME_3S
            MOV     R3, #TIME_3S
PHA2_LOOP:
            LCALL   DISPLAY_1S
            DEC     R0
            DJNZ    R3, PHA2_LOOP

            ;------------------------------------------------------------------
            ; PHA 3 (15s): P2.5 (Do B) + P2.4 (Xanh A) -> dem nguoc 15 -> 01
            ;------------------------------------------------------------------
            LCALL   ALL_LIGHTS_OFF
            SETB    LED_DO_B            ; P2.5 = 1
            SETB    LED_XANH_A          ; P2.4 = 1
            MOV     R0, #TIME_15S
            MOV     R3, #TIME_15S
PHA3_LOOP:
            LCALL   DISPLAY_1S
            DEC     R0
            DJNZ    R3, PHA3_LOOP

            ;------------------------------------------------------------------
            ; PHA 4 (3s): P2.3 (Vang A) + P2.6 (Vang B) -> dem nguoc 03 -> 01
            ;------------------------------------------------------------------
            LCALL   ALL_LIGHTS_OFF
            SETB    LED_VANG_A          ; P2.3 = 1
            SETB    LED_VANG_B          ; P2.6 = 1
            MOV     R0, #TIME_3S
            MOV     R3, #TIME_3S
PHA4_LOOP:
            LCALL   DISPLAY_1S
            DEC     R0
            DJNZ    R3, PHA4_LOOP

            LJMP    LOOP_VER9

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
; QUET DONG THOI P0 & P1 CO DEAD-TIME 200 us (100 vong x 10 ms = 1 giay)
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
            ; --- KHUNG 1: HANG CHUC (P2.1 = HIGH) tren ca P0 va P1 ---
            CLR     DIG_CHUC
            CLR     DIG_DONVI
            MOV     P0, #0FFH           ; Tat sach 7 doan P0
            MOV     P1, #0FFH           ; Tat sach 7 doan P1
            LCALL   DELAY_200US
            MOV     A, R4
            MOVC    A, @A+DPTR
            MOV     P0, A               ; Xuat hang chuc ra P0.0 - P0.6
            MOV     P1, A               ; Xuat hang chuc ra P1.0 - P1.6
            SETB    DIG_CHUC            ; Bat chung hang chuc (P2.1 = 1)
            LCALL   DELAY_4800US

            ; --- KHUNG 2: HANG DON VI (P2.0 = HIGH) tren ca P0 va P1 ---
            CLR     DIG_CHUC
            CLR     DIG_DONVI
            MOV     P0, #0FFH           ; Tat sach 7 doan P0
            MOV     P1, #0FFH           ; Tat sach 7 doan P1
            LCALL   DELAY_200US
            MOV     A, R5
            MOVC    A, @A+DPTR
            MOV     P0, A               ; Xuat hang don vi ra P0.0 - P0.6
            MOV     P1, A               ; Xuat hang don vi ra P1.0 - P1.6
            SETB    DIG_DONVI           ; Bat chung hang don vi (P2.0 = 1)
            LCALL   DELAY_4800US

            DJNZ    R2, SCAN_LOOP

            CLR     DIG_CHUC
            CLR     DIG_DONVI
            MOV     P0, #0FFH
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
; BANG MA LED 7 DOAN ANODE CHUNG (a=bit0 ... g=bit6, bit7=1)
;==============================================================================
MA_7DOAN:
            DB      0C0H, 0F9H, 0A4H, 0B0H, 99H ; 0, 1, 2, 3, 4
            DB      92H,  82H,  0F8H, 80H,  90H ; 5, 6, 7, 8, 9

            END
