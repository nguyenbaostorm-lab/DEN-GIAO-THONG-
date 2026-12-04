;==============================================================================
; CODE TEST QUET 2 SO (00 -> 99) DUNG P1.0-P1.6 + 2 TRANSISTOR C1815 (NPN)
; Vi dieu khien : AT89S52 (8051) - Thach anh 12 MHz
; LED 7 doan    : 3642BS-1 (Duong chung / Common Anode)
; File HEX      : hex/Test_2So_C1815.hex
;==============================================================================
; PHAN BO CHAN:
;   P1.0 - P1.6 : 7 doan a..g (Anode chung, muc 0 = SANG, tro han dong 68-100R)
;   P2.0        : Quet HANG DON VI -> tin hieu HIGH (1) = BAT
;   P2.1        : Quet HANG CHUC   -> tin hieu HIGH (1) = BAT
;   Toc do      : 500 ms / so (50 vong x 2 LED x 5 ms = 500 ms)
;==============================================================================

DIG_DONVI   BIT P2.0            ; Muc 1 (HIGH) = BAT -> hang don vi
DIG_CHUC    BIT P2.1            ; Muc 1 (HIGH) = BAT -> hang chuc

            ORG 0000H
            LJMP MAIN

MAIN:
            MOV     SP, #60H
            MOV     P1, #0FFH           ; Tat het cac doan tren P1.0 - P1.6
            CLR     DIG_CHUC            ; Tat ca 2 LED (C1815 muc 0 = TAT)
            CLR     DIG_DONVI
            MOV     TMOD, #01H          ; Timer 0 Mode 1 (16-bit)

LOOP_00_99:
            MOV     R0, #0              ; Bat dau dem tu 00
            MOV     R3, #100            ; 100 so: 00, 01, 02, ..., 99
NEXT_NUM:
            LCALL   DISPLAY_500MS       ; Quet 2 so trong 0.5 giay
            INC     R0
            DJNZ    R3, NEXT_NUM
            LJMP    LOOP_00_99

;==============================================================================
; QUET 2 LED HIEN THI SO R0 (00..99) TRONG 500 ms (50 vong x 10 ms = 500 ms)
;==============================================================================
DISPLAY_500MS:
            ; Tach hang chuc (R4) va hang don vi (R5)
            MOV     A, R0
            MOV     B, #10
            DIV     AB
            MOV     R4, A               ; Hang chuc
            MOV     R5, B               ; Hang don vi

            MOV     DPTR, #MA_7DOAN
            MOV     R2, #50             ; 50 x (5 ms + 5 ms) = 500 ms

SCAN_LOOP:
            ; --- Quet HANG CHUC (DIG1 - P2.0) trong 5 ms ---
            CLR     DIG_CHUC            ; Tat ca 2 so truoc (chong lem)
            CLR     DIG_DONVI
            MOV     A, R4
            MOVC    A, @A+DPTR
            MOV     P1, A               ; Xuat ma hang chuc ra P1.0 - P1.6
            SETB    DIG_CHUC            ; Bat C1815 hang chuc (muc 1 = BAT)
            LCALL   DELAY_5MS

            ; --- Quet HANG DON VI (DIG2 - P2.1) trong 5 ms ---
            CLR     DIG_CHUC            ; Tat ca 2 so truoc (chong lem)
            CLR     DIG_DONVI
            MOV     A, R5
            MOVC    A, @A+DPTR
            MOV     P1, A               ; Xuat ma hang don vi ra P1.0 - P1.6
            SETB    DIG_DONVI           ; Bat C1815 hang don vi (muc 1 = BAT)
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
