;==============================================================================
; VER 6 (ACTIVE-HIGH): FIX TRIET DE NHIEU / LEM BONG LED 7 DOAN & DEN GIAO THONG
; Vi dieu khien : AT89S52 (8051) - Thach anh 12 MHz
; Chu ky den    : DO 15s (P2.3) -> XANH 15s (P2.5) -> VANG 3s (P2.4)
; File HEX      : hex/Ver6_FixNhieu_ActiveHigh.hex
;==============================================================================
; CAI TIEN CHONG NHIEU O VER 6:
;   1. Tat ca 2 chan quet + tat sach 7 doan (P1 = 0FFH) + cho DEAD-TIME 200 us
;      truoc moi lan doi chu so -> S8050/C1815 khoa han, HET 100% LEM BONG!
;   2. Chinh lai thoi gian quet: 4.8 ms sang + 0.2 ms tat = dung 5.0 ms / LED.
;   3. 3 den don kieu ACTIVE-HIGH (Anode ve P2.3/4/5, Cathode qua tro ve GND):
;      -> Muc 1 (HIGH) = SANG, Muc 0 (LOW) = TAT.
;==============================================================================

TIME_DO     EQU 15
TIME_XANH   EQU 15
TIME_VANG   EQU 3

DIG_DONVI   BIT P2.0            ; Muc 1 (HIGH) = BAT -> hang don vi
DIG_CHUC    BIT P2.1            ; Muc 1 (HIGH) = BAT -> hang chuc

LED_DO      BIT P2.3            ; Active-HIGH: SETB (1) = SANG, CLR (0) = TAT
LED_VANG    BIT P2.4
LED_XANH    BIT P2.5

            ORG 0000H
            LJMP MAIN

MAIN:
            MOV     SP, #60H
            MOV     P1, #0FFH           ; Tat het 7 doan
            MOV     P2, #00H            ; Tat het 2 chan quet va 3 den (muc 0 = TAT)
            MOV     TMOD, #01H          ; Timer 0 Mode 1 (16-bit)

LOOP_GT:
            ;------------------------------------------------------------------
            ; PHA 1: DEN DO (P2.3 = 1) - 15s dem nguoc: 15 -> 01
            ;------------------------------------------------------------------
            LCALL   ALL_LIGHTS_OFF
            SETB    LED_DO
            MOV     R0, #TIME_DO
            MOV     R3, #TIME_DO
PHA_DO:
            LCALL   DISPLAY_1S
            DEC     R0
            DJNZ    R3, PHA_DO

            ;------------------------------------------------------------------
            ; PHA 2: DEN VANG (P2.4 = 1) - 3s dem nguoc: 03 -> 01
            ;------------------------------------------------------------------
            LCALL   ALL_LIGHTS_OFF
            SETB    LED_VANG
            MOV     R0, #TIME_VANG
            MOV     R3, #TIME_VANG
PHA_VANG:
            LCALL   DISPLAY_1S
            DEC     R0
            DJNZ    R3, PHA_VANG

            ;------------------------------------------------------------------
            ; PHA 3: DEN XANH (P2.5 = 1) - 15s dem nguoc: 15 -> 01
            ;------------------------------------------------------------------
            LCALL   ALL_LIGHTS_OFF
            SETB    LED_XANH
            MOV     R0, #TIME_XANH
            MOV     R3, #TIME_XANH
PHA_XANH:
            LCALL   DISPLAY_1S
            DEC     R0
            DJNZ    R3, PHA_XANH

            LJMP    LOOP_GT

;==============================================================================
; TAT CA 3 DEN GIAO THONG (ACTIVE-HIGH: CLR = TAT)
;==============================================================================
ALL_LIGHTS_OFF:
            CLR     LED_DO
            CLR     LED_VANG
            CLR     LED_XANH
            RET

;==============================================================================
; QUET 2 LED CO DEAD-TIME 200 us CHONG LEM BONG (100 vong x 10 ms = 1 giay)
;==============================================================================
DISPLAY_1S:
            MOV     A, R0
            MOV     B, #10
            DIV     AB
            MOV     R4, A               ; Hang chuc
            MOV     R5, B               ; Hang don vi

            MOV     DPTR, #MA_7DOAN
            MOV     R2, #100            ; 100 x (5 ms + 5 ms) = 1000 ms = 1s

SCAN_LOOP:
            ; --- KHUNG 1: HANG CHUC (P2.1 = HIGH) ---
            CLR     DIG_CHUC            ; 1. Tat ca 2 transistor quet
            CLR     DIG_DONVI
            MOV     P1, #0FFH           ; 2. Tat sach 7 doan
            LCALL   DELAY_200US         ; 3. Cho 200 us cho transistor khoa han
            MOV     A, R4
            MOVC    A, @A+DPTR
            MOV     P1, A               ; 4. Nap ma hang chuc
            SETB    DIG_CHUC            ; 5. Bat hang chuc
            LCALL   DELAY_4800US        ; 6. Giu sang 4.8 ms

            ; --- KHUNG 2: HANG DON VI (P2.0 = HIGH) ---
            CLR     DIG_CHUC            ; 1. Tat ca 2 transistor quet
            CLR     DIG_DONVI
            MOV     P1, #0FFH           ; 2. Tat sach 7 doan
            LCALL   DELAY_200US         ; 3. Cho 200 us cho transistor khoa han
            MOV     A, R5
            MOVC    A, @A+DPTR
            MOV     P1, A               ; 4. Nap ma hang don vi
            SETB    DIG_DONVI           ; 5. Bat hang don vi
            LCALL   DELAY_4800US        ; 6. Giu sang 4.8 ms

            DJNZ    R2, SCAN_LOOP

            CLR     DIG_CHUC
            CLR     DIG_DONVI
            MOV     P1, #0FFH
            RET

;==============================================================================
; DEAD-TIME 200 us (65536 - 200 = 65336 = 0xFF38 @ 12 MHz)
;==============================================================================
DELAY_200US:
            MOV     TH0, #0FFH
            MOV     TL0, #38H
            CLR     TF0
            SETB    TR0
WAIT_200:
            JNB     TF0, WAIT_200
            CLR     TR0
            CLR     TF0
            RET

;==============================================================================
; THOI GIAN SANG 4.8 ms (65536 - 4800 = 60736 = 0xED40 @ 12 MHz)
;==============================================================================
DELAY_4800US:
            MOV     TH0, #0EDH
            MOV     TL0, #40H
            CLR     TF0
            SETB    TR0
WAIT_4800:
            JNB     TF0, WAIT_4800
            CLR     TR0
            CLR     TF0
            RET

;==============================================================================
; BANG MA LED 7 DOAN ANODE CHUNG (a=P1.0 ... g=P1.6, P1.7=1)
;==============================================================================
MA_7DOAN:
            DB      0C0H, 0F9H, 0A4H, 0B0H, 99H ; 0, 1, 2, 3, 4
            DB      92H,  82H,  0F8H, 80H,  90H ; 5, 6, 7, 8, 9

            END
