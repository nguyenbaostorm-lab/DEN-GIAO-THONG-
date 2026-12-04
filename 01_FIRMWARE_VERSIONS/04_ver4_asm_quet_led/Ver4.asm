;==============================================================================
; DO AN MON HOC: DEN GIAO THONG NGA 4 - VI DIEU KHIEN AT89S52 (8051)
; Phien ban   : Ver 4 - Assembly 8051 QUET 4 LED 7 DOAN DUNG CHUNG PORT 0
; Thach anh   : 12 MHz (1 chu ky may = 1 us)
; File HEX    : hex/Ver4.hex
;==============================================================================
; SO DO PHAN BO CHAN (KHONG TRUNG CHAN, CHUAN BAO CAO):
;   P0.0 - P0.7 : Bus du lieu 7 doan chung (a-g, dp) cho 4 LED Anode chung
;                 (BAT BUOC mac thanh tro keo len 10 kOhm len +5V cho Port 0)
;   P1.0        : Quet LED hang CHUC Huong A   (qua PNP A1015/2N3906, muc 0 bat)
;   P1.1        : Quet LED hang DON VI Huong A (qua PNP A1015/2N3906, muc 0 bat)
;   P1.2        : Quet LED hang CHUC Huong B   (qua PNP A1015/2N3906, muc 0 bat)
;   P1.3        : Quet LED hang DON VI Huong B (qua PNP A1015/2N3906, muc 0 bat)
;   P2.2        : Den DO Huong A   (Dong - Tay, tich cuc muc 0, tro 330 Ohm)
;   P2.3        : Den VANG Huong A (Dong - Tay, tich cuc muc 0, tro 330 Ohm)
;   P2.4        : Den XANH Huong A (Dong - Tay, tich cuc muc 0, tro 330 Ohm)
;   P2.5        : Den DO Huong B   (Bac - Nam,  tich cuc muc 0, tro 330 Ohm)
;   P2.6        : Den VANG Huong B (Bac - Nam,  tich cuc muc 0, tro 330 Ohm)
;   P2.7        : Den XANH Huong B (Bac - Nam,  tich cuc muc 0, tro 330 Ohm)
;==============================================================================
; NGUYEN LY QUET LED & CHU KY DEN:
;   - Timer 0 Mode 1 (16-bit), tao tre 5 ms @ 12 MHz:
;     65536 - 5000 = 60536 = 0EC78H (TH0 = 0ECH, TL0 = 78H).
;   - 1 vong quet du 4 LED = 4 x 5 ms = 20 ms (tan so quet 50 Hz, khong nhay).
;   - Lap 50 vong quet = 50 x 20 ms = 1000 ms = 1 giay.
;   - Chu ky 4 pha an toan: 25s Xanh - 3s Vang - 28s Do (tong 56s).
;   - Luon tat het 6 den truoc khi chuyen pha -> khong bao gio 2 huong cung xanh.
;==============================================================================

;--- Hang so thoi gian (giay) ---
TIME_GREEN  EQU 25
TIME_YELLOW EQU 3
TIME_RED    EQU 28          ; TIME_GREEN + TIME_YELLOW = 25 + 3 = 28 giay

;--- 4 chan quet LED 7 doan (qua transistor PNP, muc 0 = BAT, muc 1 = TAT) ---
DIG_A_CHUC  BIT P1.0
DIG_A_DONVI BIT P1.1
DIG_B_CHUC  BIT P1.2
DIG_B_DONVI BIT P1.3

;--- 6 chan den giao thông (Anode +5V, Cathode ve VDK -> muc 0 = SANG) ---
LED_DO_A    BIT P2.2
LED_VANG_A  BIT P2.3
LED_XANH_A  BIT P2.4

LED_DO_B    BIT P2.5
LED_VANG_B  BIT P2.6
LED_XANH_B  BIT P2.7

;--- Quy uoc thanh ghi ---
;   R0 : Bo dem giay Huong A (CNT_A)
;   R1 : Bo dem giay Huong B (CNT_B)
;   R2 : Bo dem 50 vong quet (= 1 giay)
;   R3 : Bo dem so giay cua pha hien tai
;   R4 : Chu so hang chuc Huong A
;   R5 : Chu so hang don vi Huong A
;   R6 : Chu so hang chuc Huong B
;   R7 : Chu so hang don vi Huong B

            ORG 0000H
            LJMP MAIN

;==============================================================================
; CHUONG TRINH CHINH
;==============================================================================
MAIN:
            MOV     SP, #60H            ; Dat ngan xep o vung RAM an toan
            MOV     P0, #0FFH           ; Tat toan bo cac doan LED
            MOV     P1, #0FFH           ; Tat toan bo 4 chan quet LED
            MOV     P2, #0FFH           ; Tat toan bo 6 den giao thong

            ; Cau hinh Timer 0 Mode 1 (16-bit), bo dem noi
            MOV     TMOD, #01H

LOOP_CHU_KY:
            ;------------------------------------------------------------------
            ; PHA 1: Huong A XANH (25s -> 1s), Huong B DO (28s -> 4s)
            ;------------------------------------------------------------------
            LCALL   SET_A_XANH_B_DO
            MOV     R0, #TIME_GREEN
            MOV     R1, #TIME_RED
            MOV     R3, #TIME_GREEN
PHA1_LOOP:
            LCALL   DISPLAY_1S
            DEC     R0
            DEC     R1
            DJNZ    R3, PHA1_LOOP

            ;------------------------------------------------------------------
            ; PHA 2: Huong A VANG (3s -> 1s), Huong B DO (3s -> 1s)
            ;------------------------------------------------------------------
            LCALL   SET_A_VANG_B_DO
            MOV     R0, #TIME_YELLOW
            MOV     R1, #TIME_YELLOW
            MOV     R3, #TIME_YELLOW
PHA2_LOOP:
            LCALL   DISPLAY_1S
            DEC     R0
            DEC     R1
            DJNZ    R3, PHA2_LOOP

            ;------------------------------------------------------------------
            ; PHA 3: Huong A DO (28s -> 4s), Huong B XANH (25s -> 1s)
            ;------------------------------------------------------------------
            LCALL   SET_A_DO_B_XANH
            MOV     R0, #TIME_RED
            MOV     R1, #TIME_GREEN
            MOV     R3, #TIME_GREEN
PHA3_LOOP:
            LCALL   DISPLAY_1S
            DEC     R0
            DEC     R1
            DJNZ    R3, PHA3_LOOP

            ;------------------------------------------------------------------
            ; PHA 4: Huong A DO (3s -> 1s), Huong B VANG (3s -> 1s)
            ;------------------------------------------------------------------
            LCALL   SET_A_DO_B_VANG
            MOV     R0, #TIME_YELLOW
            MOV     R1, #TIME_YELLOW
            MOV     R3, #TIME_YELLOW
PHA4_LOOP:
            LCALL   DISPLAY_1S
            DEC     R0
            DEC     R1
            DJNZ    R3, PHA4_LOOP

            LJMP    LOOP_CHU_KY

;==============================================================================
; DIEU KHIEN DEN TIN HIEU (LUON TAT HET TRUOC KHI BAT PHA MOI)
;==============================================================================
ALL_LIGHTS_OFF:
            SETB    LED_DO_A
            SETB    LED_VANG_A
            SETB    LED_XANH_A
            SETB    LED_DO_B
            SETB    LED_VANG_B
            SETB    LED_XANH_B
            RET

SET_A_XANH_B_DO:
            LCALL   ALL_LIGHTS_OFF
            CLR     LED_XANH_A
            CLR     LED_DO_B
            RET

SET_A_VANG_B_DO:
            LCALL   ALL_LIGHTS_OFF
            CLR     LED_VANG_A
            CLR     LED_DO_B
            RET

SET_A_DO_B_XANH:
            LCALL   ALL_LIGHTS_OFF
            CLR     LED_DO_A
            CLR     LED_XANH_B
            RET

SET_A_DO_B_VANG:
            LCALL   ALL_LIGHTS_OFF
            CLR     LED_DO_A
            CLR     LED_VANG_B
            RET

;==============================================================================
; TAT TOAN BO 4 CHAN QUET LED 7 DOAN (CHONG LEM BONG / GHOSTING)
;==============================================================================
DIGITS_ALL_OFF:
            SETB    DIG_A_CHUC
            SETB    DIG_A_DONVI
            SETB    DIG_B_CHUC
            SETB    DIG_B_DONVI
            RET

;==============================================================================
; QUET LAN LUOT 4 LED 7 DOAN TRONG 1 GIAY (50 vong x 4 LED x 5 ms = 1000 ms)
; Dau vao: R0 = so giay Huong A (0..99), R1 = so giay Huong B (0..99)
;==============================================================================
DISPLAY_1S:
            ; Tach hang chuc (R4) va hang don vi (R5) cho Huong A
            MOV     A, R0
            MOV     B, #10
            DIV     AB
            MOV     R4, A
            MOV     R5, B

            ; Tach hang chuc (R6) va hang don vi (R7) cho Huong B
            MOV     A, R1
            MOV     B, #10
            DIV     AB
            MOV     R6, A
            MOV     R7, B

            MOV     DPTR, #MA_7DOAN
            MOV     R2, #50             ; 50 x 20 ms = 1000 ms = 1s

SCAN_LOOP:
            ; --- LED 1: Hang CHUC Huong A (5 ms) ---
            LCALL   DIGITS_ALL_OFF
            MOV     A, R4
            MOVC    A, @A+DPTR
            MOV     P0, A
            CLR     DIG_A_CHUC
            LCALL   DELAY_5MS

            ; --- LED 2: Hang DON VI Huong A (5 ms) ---
            LCALL   DIGITS_ALL_OFF
            MOV     A, R5
            MOVC    A, @A+DPTR
            MOV     P0, A
            CLR     DIG_A_DONVI
            LCALL   DELAY_5MS

            ; --- LED 3: Hang CHUC Huong B (5 ms) ---
            LCALL   DIGITS_ALL_OFF
            MOV     A, R6
            MOVC    A, @A+DPTR
            MOV     P0, A
            CLR     DIG_B_CHUC
            LCALL   DELAY_5MS

            ; --- LED 4: Hang DON VI Huong B (5 ms) ---
            LCALL   DIGITS_ALL_OFF
            MOV     A, R7
            MOVC    A, @A+DPTR
            MOV     P0, A
            CLR     DIG_B_DONVI
            LCALL   DELAY_5MS

            DJNZ    R2, SCAN_LOOP

            LCALL   DIGITS_ALL_OFF
            RET

;==============================================================================
; TAO TRE 5 ms BANG TIMER 0 (POLLING TF0) - THACH ANH 12 MHz
;==============================================================================
DELAY_5MS:
            MOV     TH0, #0ECH          ; 0xEC78 = 60536 -> dem 5000 us = 5 ms
            MOV     TL0, #78H
            CLR     TF0
            SETB    TR0
WAIT_TF0:
            JNB     TF0, WAIT_TF0
            CLR     TR0
            CLR     TF0
            RET

;==============================================================================
; BANG MA LED 7 DOAN ANODE CHUNG (a=bit0 ... g=bit6, dp=bit7=1)
;==============================================================================
MA_7DOAN:
            DB      0C0H, 0F9H, 0A4H, 0B0H, 99H ; 0, 1, 2, 3, 4
            DB      92H,  82H,  0F8H, 80H,  90H ; 5, 6, 7, 8, 9

            END
