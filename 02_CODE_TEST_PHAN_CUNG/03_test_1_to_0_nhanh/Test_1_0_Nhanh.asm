;==============================================================================
; CODE TEST LED 7 DOAN: CHAY NHANH TU SO 1 DEN SO 0 (1->2->3->...->9->0)
; Vi dieu khien : AT89S52 (8051) - Thach anh 12 MHz
; File HEX      : hex/Test_1_0_Nhanh.hex
;==============================================================================
;   P1.0 - P1.6 : Xuat ma 7 doan a..g (Anode chung, muc 0 = SANG)
;   P1.7        : Muc 1 (tat dp)
;   Toc do      : 500 ms / so (100 x 5 ms = 500 ms = 0.5 giay)
;==============================================================================

            ORG 0000H
            LJMP MAIN

MAIN:
            MOV     SP, #60H
            MOV     P1, #0FFH           ; Tat het cac doan tren P1.0 - P1.6
            MOV     TMOD, #01H          ; Timer 0 Mode 1 (16-bit)

LOOP_1_0:
            MOV     DPTR, #MA_1_0
            MOV     R0, #0              ; Chi so 0..9 -> 1,2,3,4,5,6,7,8,9,0
            MOV     R3, #10
NEXT_NUM:
            MOV     A, R0
            MOVC    A, @A+DPTR
            MOV     P1, A               ; Xuat ma 7 doan ra P1.0 - P1.6
            LCALL   DELAY_500MS         ; Giu 500 ms (0.5 giay) roi doi so
            INC     R0
            DJNZ    R3, NEXT_NUM
            LJMP    LOOP_1_0

;==============================================================================
; TAO TRE 500 ms = 100 x 5 ms (TIMER 0 - THACH ANH 12 MHz)
;==============================================================================
DELAY_500MS:
            MOV     R2, #100            ; 100 x 5 ms = 500 ms = 0.5 giay
D500_LOOP:
            MOV     TH0, #0ECH          ; 0xEC78 = 65536 - 5000 = 5 ms
            MOV     TL0, #78H
            CLR     TF0
            SETB    TR0
WAIT_TF0:
            JNB     TF0, WAIT_TF0
            CLR     TR0
            CLR     TF0
            DJNZ    R2, D500_LOOP
            RET

;==============================================================================
; BANG MA LED 7 DOAN ANODE CHUNG (a=P1.0 ... g=P1.6, P1.7=1): 1..9, 0
;==============================================================================
MA_1_0:
            DB      0F9H, 0A4H, 0B0H, 99H,  92H  ; 1, 2, 3, 4, 5
            DB      82H,  0F8H, 80H,  90H,  0C0H ; 6, 7, 8, 9, 0

            END
