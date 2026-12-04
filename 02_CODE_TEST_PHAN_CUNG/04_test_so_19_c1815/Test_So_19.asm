;==============================================================================
; CODE TEST HIEN CO DINH SO 19 (P2.0 -> SO 1, P2.1 -> SO 9)
; Vi dieu khien : AT89S52 (8051) - Thach anh 12 MHz
; LED 7 doan    : 3642BS-1 (Duong chung) + 2 transistor C1815 (NPN)
; File HEX      : hex/Test_So_19.hex
;==============================================================================
;   P1.0 - P1.6 : 7 doan a..g (Anode chung, muc 0 = SANG)
;                 - Ma so 1 = 0F9H (chi sang b, c)
;                 - Ma so 9 = 90H  (sang a, b, c, d, f, g)
;   P2.0        : Quet LED 1 (hien so 1) qua C1815 -> muc 1 = BAT
;   P2.1        : Quet LED 2 (hien so 9) qua C1815 -> muc 1 = BAT
;==============================================================================

DIG_1       BIT P2.0            ; C1815: muc 1 = BAT -> hien so 1
DIG_2       BIT P2.1            ; C1815: muc 1 = BAT -> hien so 9

            ORG 0000H
            LJMP MAIN

MAIN:
            MOV     SP, #60H
            MOV     P1, #0FFH           ; Tat het cac doan
            CLR     DIG_1               ; Tat ca 2 LED
            CLR     DIG_2
            MOV     TMOD, #01H          ; Timer 0 Mode 1 (16-bit)

SCAN_19:
            ; --- P2.0 kich hien SO 1 (5 ms) ---
            CLR     DIG_1               ; Tat ca 2 truoc (chong lem)
            CLR     DIG_2
            MOV     P1, #0F9H           ; Ma so 1 (Anode chung)
            SETB    DIG_1               ; Bat P2.0 (C1815)
            LCALL   DELAY_5MS

            ; --- P2.1 kich hien SO 9 (5 ms) ---
            CLR     DIG_1               ; Tat ca 2 truoc (chong lem)
            CLR     DIG_2
            MOV     P1, #90H            ; Ma so 9 (Anode chung)
            SETB    DIG_2               ; Bat P2.1 (C1815)
            LCALL   DELAY_5MS

            LJMP    SCAN_19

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

            END
