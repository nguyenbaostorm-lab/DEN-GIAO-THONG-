;==============================================================================
; CODE QUET 2 LED DEM NHANH 00 -> 99 (100 ms / SO = 0.1 GIAY / SO)
; Vi dieu khien : AT89S52 (8051) - Thach anh 12 MHz
; LED 7 doan    : YH-3942S-18 (Duong chung / Common Anode) + S8050 / C1815
; File HEX      : hex/Test_00_99_Nhanh.hex
;==============================================================================
;   P1.0 - P1.6 : 7 doan a..g (Anode chung, muc 0 = SANG)
;   P2.0        : Quet HANG DON VI -> tin hieu HIGH (1) = BAT
;   P2.1        : Quet HANG CHUC   -> tin hieu HIGH (1) = BAT
;   Toc do      : 100 ms / so (10 vong x 2 LED x 5 ms = 100 ms)
;==============================================================================

DIG_DONVI   BIT P2.0            ; Muc 1 (HIGH) = BAT -> hang don vi
DIG_CHUC    BIT P2.1            ; Muc 1 (HIGH) = BAT -> hang chuc

            ORG 0000H
            LJMP MAIN

MAIN:
            MOV     SP, #60H
            MOV     P1, #0FFH           ; Tat het 7 doan
            CLR     DIG_DONVI           ; Tat ca 2 LED
            CLR     DIG_CHUC
            MOV     TMOD, #01H          ; Timer 0 Mode 1 (16-bit)

LOOP_00_99:
            MOV     R0, #0              ; Dem tu 00
            MOV     R3, #100            ; 100 so: 00 .. 99
NEXT_NUM:
            LCALL   DISPLAY_100MS       ; Quet nhanh 0.1 giay / so
            INC     R0
            DJNZ    R3, NEXT_NUM
            LJMP    LOOP_00_99

;==============================================================================
; QUET 2 LED HIEN THI SO R0 (00..99) TRONG 100 ms (10 vong x 10 ms = 100 ms)
;==============================================================================
DISPLAY_100MS:
            MOV     A, R0
            MOV     B, #10
            DIV     AB
            MOV     R4, A               ; Hang chuc
            MOV     R5, B               ; Hang don vi

            MOV     DPTR, #MA_7DOAN
            MOV     R2, #10             ; 10 x (5 ms + 5 ms) = 100 ms = 0.1 giay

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
; TAO TRE 5 ms BANG TIMER 0 (12 MHz -> 0xEC78)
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
