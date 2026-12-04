;==============================================================================
; CODE TEST CHI BAT SANG 2 CHAN P2.3 VA P2.6 (2 DEN VANG, MUC HIGH = 1)
; Vi dieu khien : AT89S52 (8051)
; File HEX      : hex/Test_P23_P26.hex
;==============================================================================
;   P2 = 48H (0100 1000b) -> Chi P2.3 = 1 va P2.6 = 1 SANG; cac chan khac = 0
;   P1 = 0FFH             -> Tat het LED 7 doan
;==============================================================================

            ORG 0000H
            LJMP MAIN

MAIN:
            MOV     P1, #0FFH       ; Tat het LED 7 doan
            MOV     P2, #48H        ; Chi bat P2.3 (bit 3) va P2.6 (bit 6) = HIGH

STOP:
            LJMP    STOP

            END
