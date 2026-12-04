;==============================================================================
; CODE TEST SANG CO DINH SO 0 TREN PORT 1 (P1.0 - P1.6)
; Vi dieu khien : AT89S52 (8051) - LED 7 doan Anode chung (3642BS-1)
; File HEX      : hex/Test_So_0.hex
;==============================================================================
;   P1 = 0C0H : Ma so 0 (P1.0..P1.5 = a..f = 0 -> SANG; P1.6=g=1, P1.7=1 -> TAT)
;==============================================================================

            ORG 0000H
            LJMP MAIN

MAIN:
            MOV     P1, #0C0H       ; Xuat ma so 0 (Anode chung) ra P1.0 - P1.6

STOP:
            LJMP    STOP            ; Giu sang so 0 lien tuc

            END
