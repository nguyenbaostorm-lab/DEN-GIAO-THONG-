;==============================================================================
; CODE TEST CHI BAT SANG 2 CHAN P2.4 VA P2.7 (2 DEN XANH, MUC HIGH = 1)
; Vi dieu khien : AT89S52 (8051)
; File HEX      : hex/Test_P24_P27.hex
;==============================================================================
;   P2 = 90H (1001 0000b) -> Chi P2.4 = 1 va P2.7 = 1 SANG; cac chan khac = 0
;   P1 = 0FFH             -> Tat het LED 7 doan
;==============================================================================

            ORG 0000H
            LJMP MAIN

MAIN:
            MOV     P1, #0FFH       ; Tat het LED 7 doan
            MOV     P2, #90H        ; Chi bat P2.4 (bit 4) va P2.7 (bit 7) = HIGH

STOP:
            LJMP    STOP

            END
