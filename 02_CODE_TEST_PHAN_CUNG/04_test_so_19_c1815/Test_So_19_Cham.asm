;==============================================================================
; CODE DEBUG CHAM: 1 GIAY P2.0 HIEN SO 1 -> 0.5s TAT HET -> 1 GIAY P2.1 HIEN SO 9
; Dung de nhin bang mat thuong xem P2.0 va P2.1 co bat/tat doc lap khong
;==============================================================================

DIG_1       BIT P2.0            ; C1815: 1 = BAT, 0 = TAT
DIG_2       BIT P2.1            ; C1815: 1 = BAT, 0 = TAT

            ORG 0000H
            LJMP MAIN

MAIN:
            MOV     SP, #60H
            MOV     P1, #0FFH
            CLR     DIG_1
            CLR     DIG_2
            MOV     TMOD, #01H

LOOP_DEBUG:
            ; --- 1 GIAY: Chi bat P2.0 -> hien SO 1 ---
            CLR     DIG_2
            MOV     P1, #0F9H           ; Ma so 1
            SETB    DIG_1
            LCALL   DELAY_1S

            ; --- 0.5 GIAY: Tat ca 2 so ---
            CLR     DIG_1
            CLR     DIG_2
            MOV     P1, #0FFH
            LCALL   DELAY_500MS

            ; --- 1 GIAY: Chi bat P2.1 -> hien SO 9 ---
            CLR     DIG_1
            MOV     P1, #90H            ; Ma so 9
            SETB    DIG_2
            LCALL   DELAY_1S

            ; --- 0.5 GIAY: Tat ca 2 so ---
            CLR     DIG_1
            CLR     DIG_2
            MOV     P1, #0FFH
            LCALL   DELAY_500MS

            LJMP    LOOP_DEBUG

DELAY_1S:
            LCALL   DELAY_500MS
            LCALL   DELAY_500MS
            RET

DELAY_500MS:
            MOV     R2, #100            ; 100 x 5 ms = 500 ms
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
