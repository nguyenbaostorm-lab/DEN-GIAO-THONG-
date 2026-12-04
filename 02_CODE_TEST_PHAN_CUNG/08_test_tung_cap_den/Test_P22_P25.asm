;==============================================================================
; CODE TEST CHI BAT SANG 2 CHAN P2.2 VA P2.5 (MUC HIGH = 1), TAT TAT CA CON LAI
; Vi dieu khien : AT89S52 (8051)
; File HEX      : hex/Test_P22_P25.hex
;==============================================================================
;   P2 = 24H (0010 0100b) -> Chi P2.2 = 1 va P2.5 = 1 SANG; cac chan khac = 0
;   P1 = 0FFH             -> Tat het LED 7 doan
;==============================================================================

            ORG 0000H
            LJMP MAIN

MAIN:
            MOV     P1, #0FFH       ; Tat het LED 7 doan
            MOV     P2, #24H        ; Chi bat P2.2 (bit 2) va P2.5 (bit 5) = HIGH

STOP:
            LJMP    STOP            ; Giu nguyen trang thai sang mai mai

            END
