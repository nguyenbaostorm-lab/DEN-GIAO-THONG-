;==============================================================================
; CODE QUET 2 LED HIEN SO 78 (HANG CHUC P2.1 = SO 7, HANG DON VI P2.0 = SO 8)
; Vi dieu khien : AT89S52 (8051) - Thach anh 12 MHz
; LED 7 doan    : YH-3942S-18 (Duong chung / Common Anode)
; File HEX      : hex/Test_So_78.hex
;==============================================================================
; PHAN BO CHAN:
;   P1.0 - P1.6 : 7 doan a..g (Anode chung, muc 0 = SANG)
;                 - Ma so 7 = 0F8H (sang a, b, c)
;                 - Ma so 8 = 80H  (sang a, b, c, d, e, f, g)
;   P2.0        : Quet HANG DON VI (hien so 8) -> tin hieu HIGH (1) = BAT
;   P2.1        : Quet HANG CHUC   (hien so 7) -> tin hieu HIGH (1) = BAT
;==============================================================================

DIG_DONVI   BIT P2.0            ; Muc 1 (HIGH) = BAT -> hang don vi (so 8)
DIG_CHUC    BIT P2.1            ; Muc 1 (HIGH) = BAT -> hang chuc   (so 7)

            ORG 0000H
            LJMP MAIN

MAIN:
            MOV     SP, #60H
            MOV     P1, #0FFH           ; Tat het 7 doan
            CLR     DIG_DONVI           ; Tat ca 2 LED (muc 0 = TAT)
            CLR     DIG_CHUC
            MOV     TMOD, #01H          ; Timer 0 Mode 1 (16-bit)

SCAN_78:
            ; --- Quet HANG DON VI (P2.0 = HIGH) -> hien SO 8 (5 ms) ---
            CLR     DIG_DONVI           ; Tat ca 2 truoc (chong lem)
            CLR     DIG_CHUC
            MOV     P1, #80H            ; Ma so 8 (Anode chung)
            SETB    DIG_DONVI           ; Xuat HIGH ra P2.0
            LCALL   DELAY_5MS

            ; --- Quet HANG CHUC (P2.1 = HIGH) -> hien SO 7 (5 ms) ---
            CLR     DIG_DONVI           ; Tat ca 2 truoc (chong lem)
            CLR     DIG_CHUC
            MOV     P1, #0F8H           ; Ma so 7 (Anode chung)
            SETB    DIG_CHUC            ; Xuat HIGH ra P2.1
            LCALL   DELAY_5MS

            LJMP    SCAN_78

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

            END
