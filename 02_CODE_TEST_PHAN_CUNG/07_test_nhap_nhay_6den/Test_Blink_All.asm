;==============================================================================
; CODE TEST NHAP NHAY LIEN TUC TAT CA 6 DEN (P2.2 - P2.7) VA LED 7 DOAN
; Vi dieu khien : AT89S52 (8051) - Thach anh 12 MHz
; File HEX      : hex/Test_Blink_All.hex
;==============================================================================
;   P2.2 - P2.7 : 6 den giao thong (Do/Vang/Xanh 2 huong) nhap nhay 0.5s/0.5s
;   P2.0, P2.1  : 2 chan quet LED 7 doan (nhay so 88 dong bo 0.5s/0.5s)
;   P1.0 - P1.6 : 7 doan a..g (0x80 = sang tat ca 7 thanh so 8)
;==============================================================================

            ORG 0000H
            LJMP MAIN

MAIN:
            MOV     SP, #60H
            MOV     TMOD, #01H          ; Timer 0 Mode 1 (16-bit)

BLINK_LOOP:
            ; --- BAT TAT CA 6 DEN (P2.2..P2.7 = 1) + SANG SO 88 (0.5 giay) ---
            MOV     P1, #80H            ; Sang ca 7 doan a..g (so 8)
            MOV     P2, #0FFH           ; Bat P2.0..P2.7 = 1 (ca 2 so + 6 den)
            LCALL   DELAY_500MS

            ; --- TAT TAT CA 6 DEN + TAT LED 7 DOAN (0.5 giay) ---
            MOV     P2, #00H            ; Tat P2.0..P2.7 = 0
            MOV     P1, #0FFH           ; Tat het 7 doan
            LCALL   DELAY_500MS

            LJMP    BLINK_LOOP

;==============================================================================
; TAO TRE 500 ms = 100 x 5 ms (TIMER 0 @ 12 MHz -> 0xEC78)
;==============================================================================
DELAY_500MS:
            MOV     R2, #100
D500_LOOP:
            MOV     TH0, #0ECH
            MOV     TL0, #78H
            CLR     TF0
            SETB    TR0
WAIT_TF0:
            JNB     TF0, WAIT_TF0
            CLR     TR0
            CLR     TF0
            DJNZ    R2, D500_LOOP
            RET

            END
