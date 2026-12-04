;==============================================================================
; CODE TEST LED 7 DOAN: DEM TU 0 DEN 9 TREN CA 4 LED (0000 -> 1111 -> ... -> 9999)
; Vi dieu khien : AT89S52 (8051) - Thach anh 12 MHz
; File HEX      : hex/Test_0_9.hex
;==============================================================================
; PHAN BO CHAN (GIONG 100% VER 4 & 3642BS-1 ANODE CHUNG):
;   P0.0 - P0.7 : Bus 7 doan (a-g, dp) - tich cuc muc 0 (co tro keo len 10k)
;   P1.0        : Quet DIG 1 (qua PNP, muc 0 = BAT)
;   P1.1        : Quet DIG 2 (qua PNP, muc 0 = BAT)
;   P1.2        : Quet DIG 3 (qua PNP, muc 0 = BAT)
;   P1.3        : Quet DIG 4 (qua PNP, muc 0 = BAT)
;   Moi so giu 1 giay (50 vong x 4 LED x 5 ms = 1000 ms), lap lai 0 -> 9 -> 0.
;==============================================================================

DIG1        BIT P1.0
DIG2        BIT P1.1
DIG3        BIT P1.2
DIG4        BIT P1.3

            ORG 0000H
            LJMP MAIN

MAIN:
            MOV     SP, #60H
            MOV     P0, #0FFH           ; Tat het cac doan
            MOV     P1, #0FFH           ; Tat het 4 chan quet
            MOV     P2, #0FFH           ; Tat het den giao thong (neu dang cam)
            MOV     TMOD, #01H          ; Timer 0 Mode 1 (16-bit)

LOOP_0_9:
            MOV     R0, #0              ; Bat dau tu so 0
            MOV     R3, #10             ; Chay 10 so: 0, 1, 2, ..., 9
NEXT_NUM:
            LCALL   DISPLAY_1S          ; Quet hien thi so R0 tren ca 4 LED trong 1s
            INC     R0                  ; Tang len so tiep theo
            DJNZ    R3, NEXT_NUM
            LJMP    LOOP_0_9

;==============================================================================
; TAT CA 4 CHAN QUET (CHONG LEM BONG)
;==============================================================================
DIGITS_ALL_OFF:
            SETB    DIG1
            SETB    DIG2
            SETB    DIG3
            SETB    DIG4
            RET

;==============================================================================
; QUET HIEN THI SO R0 (0..9) TREN CA 4 LED TRONG 1 GIAY (50 x 4 x 5ms = 1s)
;==============================================================================
DISPLAY_1S:
            MOV     DPTR, #MA_7DOAN
            MOV     A, R0
            MOVC    A, @A+DPTR
            MOV     R4, A               ; Luu ma 7 doan cua so hien tai vao R4
            MOV     R2, #50             ; 50 vong x 20 ms = 1000 ms

SCAN_LOOP:
            ; --- LED 1 (5 ms) ---
            LCALL   DIGITS_ALL_OFF
            MOV     A, R4
            MOV     P0, A
            CLR     DIG1
            LCALL   DELAY_5MS

            ; --- LED 2 (5 ms) ---
            LCALL   DIGITS_ALL_OFF
            MOV     A, R4
            MOV     P0, A
            CLR     DIG2
            LCALL   DELAY_5MS

            ; --- LED 3 (5 ms) ---
            LCALL   DIGITS_ALL_OFF
            MOV     A, R4
            MOV     P0, A
            CLR     DIG3
            LCALL   DELAY_5MS

            ; --- LED 4 (5 ms) ---
            LCALL   DIGITS_ALL_OFF
            MOV     A, R4
            MOV     P0, A
            CLR     DIG4
            LCALL   DELAY_5MS

            DJNZ    R2, SCAN_LOOP

            LCALL   DIGITS_ALL_OFF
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
; BANG MA LED 7 DOAN ANODE CHUNG (a=bit0 ... g=bit6, dp=bit7=1)
;==============================================================================
MA_7DOAN:
            DB      0C0H, 0F9H, 0A4H, 0B0H, 99H ; 0, 1, 2, 3, 4
            DB      92H,  82H,  0F8H, 80H,  90H ; 5, 6, 7, 8, 9

            END
