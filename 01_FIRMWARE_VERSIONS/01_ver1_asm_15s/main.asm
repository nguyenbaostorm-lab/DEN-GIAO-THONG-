;==============================================================================
; DO AN MON HOC: DEN GIAO THONG NGA 4 - VI DIEU KHIEN AT89S52 (8051)
; Phien ban   : Ver 1 - Assembly 8051 (tuong ung Muc 5.3 bao cao)
; Thach anh   : 12 MHz (1 chu ky may = 1 us)
; Trinh dich  : Keil A51 (uVision 4 / 5)
;==============================================================================
; PHAN BO CHAN (KHONG TRUNG CHAN):
;   P0.0 - P0.7 : Ma LED 7 doan (a-g, dp) Huong A (Anode chung, tro keo len 10k)
;   P1.0 - P1.7 : Ma LED 7 doan (a-g, dp) Huong B (Anode chung)
;   P2.0        : Quet hang CHUC chung cho ca 2 huong (PNP A1015/2N3906, muc 0 bat)
;   P2.1        : Quet hang DON VI chung cho ca 2 huong (PNP A1015/2N3906, muc 0 bat)
;   P2.2        : Den DO Huong A   (Dong - Tay, tich cuc muc 0)
;   P2.3        : Den VANG Huong A (Dong - Tay, tich cuc muc 0)
;   P2.4        : Den XANH Huong A (Dong - Tay, tich cuc muc 0)
;   P2.5        : Den DO Huong B   (Bac - Nam,  tich cuc muc 0)
;   P2.6        : Den VANG Huong B (Bac - Nam,  tich cuc muc 0)
;   P2.7        : Den XANH Huong B (Bac - Nam,  tich cuc muc 0)
;==============================================================================
; LUU Y AN TOAN THOI GIAN PHA:
;   - Xanh = 15s, Vang = 3s => Do BAT BUOC = Xanh + Vang = 18s de tuyet doi
;     khong bao gio xay ra tinh trang hai huong cung sang den xanh.
;   - Timer 0 che do 1 (16-bit), polling co TF0 tao tre 10 ms:
;     65536 - 10000 = 55536 = 0D8F0H.
;   - 1 vong quet (Chuc 10 ms + Don vi 10 ms) = 20 ms -> lap 50 lan = 1 giay.
;==============================================================================

;--- Hang so thoi gian (giay) ---
TIME_GREEN  EQU 15
TIME_YELLOW EQU 3
TIME_RED    EQU (TIME_GREEN + TIME_YELLOW)  ; 18 giay

;--- Dinh nghia chan dieu khien ---
DIG_CHUC    BIT P2.0        ; Muc 0: Bat LED hang chuc (qua PNP)
DIG_DONVI   BIT P2.1        ; Muc 0: Bat LED hang don vi (qua PNP)

LED_DO_A    BIT P2.2        ; Muc 0: Sang den
LED_VANG_A  BIT P2.3
LED_XANH_A  BIT P2.4

LED_DO_B    BIT P2.5
LED_VANG_B  BIT P2.6
LED_XANH_B  BIT P2.7

;--- Thanh ghi su dung ---
;   R0 : Bo dem giay Huong A (CNT_A)
;   R1 : Bo dem giay Huong B (CNT_B)
;   R2 : Bo dem vong lap quet 50 lan = 1s
;   R3 : Bo dem so giay con lai cua pha hien tai
;   R4 : Hang chuc Huong A
;   R5 : Hang don vi Huong A
;   R6 : Hang chuc Huong B
;   R7 : Hang don vi Huong B

            ORG 0000H
            LJMP MAIN

;==============================================================================
; CHUONG TRINH CHINH
;==============================================================================
MAIN:
            ; Khoi tao cong va tat toan bo den / LED 7 doan
            MOV     P0, #0FFH
            MOV     P1, #0FFH
            MOV     P2, #0FFH

            ; Cau hinh Timer 0: Mode 1 (16-bit), bo dem noi
            MOV     TMOD, #01H

LOOP_CHU_KY:
            ;------------------------------------------------------------------
            ; PHA 1: Huong A XANH (15s), Huong B DO (18s -> 4s)
            ;------------------------------------------------------------------
            LCALL   SET_A_XANH_B_DO
            MOV     R0, #TIME_GREEN     ; A dem 15 -> 1
            MOV     R1, #TIME_RED       ; B dem 18 -> 4
            MOV     R3, #TIME_GREEN
PHA1_LOOP:
            LCALL   DISPLAY_1S
            DEC     R0
            DEC     R1
            DJNZ    R3, PHA1_LOOP

            ;------------------------------------------------------------------
            ; PHA 2: Huong A VANG (3s), Huong B DO (3s -> 1s)
            ;------------------------------------------------------------------
            LCALL   SET_A_VANG_B_DO
            MOV     R0, #TIME_YELLOW    ; A dem 3 -> 1
            MOV     R1, #TIME_YELLOW    ; B dem 3 -> 1
            MOV     R3, #TIME_YELLOW
PHA2_LOOP:
            LCALL   DISPLAY_1S
            DEC     R0
            DEC     R1
            DJNZ    R3, PHA2_LOOP

            ;------------------------------------------------------------------
            ; PHA 3: Huong A DO (18s -> 4s), Huong B XANH (15s)
            ;------------------------------------------------------------------
            LCALL   SET_A_DO_B_XANH
            MOV     R0, #TIME_RED       ; A dem 18 -> 4
            MOV     R1, #TIME_GREEN     ; B dem 15 -> 1
            MOV     R3, #TIME_GREEN
PHA3_LOOP:
            LCALL   DISPLAY_1S
            DEC     R0
            DEC     R1
            DJNZ    R3, PHA3_LOOP

            ;------------------------------------------------------------------
            ; PHA 4: Huong A DO (3s -> 1s), Huong B VANG (3s)
            ;------------------------------------------------------------------
            LCALL   SET_A_DO_B_VANG
            MOV     R0, #TIME_YELLOW    ; A dem 3 -> 1
            MOV     R1, #TIME_YELLOW    ; B dem 3 -> 1
            MOV     R3, #TIME_YELLOW
PHA4_LOOP:
            LCALL   DISPLAY_1S
            DEC     R0
            DEC     R1
            DJNZ    R3, PHA4_LOOP

            LJMP    LOOP_CHU_KY

;==============================================================================
; CAC HAM DIEU KHIEN DEN TIN HIEU (LUON TAT HET TRUOC KHI BAT PHA MOI)
;==============================================================================
ALL_LIGHTS_OFF:
            SETB    LED_DO_A
            SETB    LED_VANG_A
            SETB    LED_XANH_A
            SETB    LED_DO_B
            SETB    LED_VANG_B
            SETB    LED_XANH_B
            RET

SET_A_XANH_B_DO:
            LCALL   ALL_LIGHTS_OFF
            CLR     LED_XANH_A
            CLR     LED_DO_B
            RET

SET_A_VANG_B_DO:
            LCALL   ALL_LIGHTS_OFF
            CLR     LED_VANG_A
            CLR     LED_DO_B
            RET

SET_A_DO_B_XANH:
            LCALL   ALL_LIGHTS_OFF
            CLR     LED_DO_A
            CLR     LED_XANH_B
            RET

SET_A_DO_B_VANG:
            LCALL   ALL_LIGHTS_OFF
            CLR     LED_DO_A
            CLR     LED_VANG_B
            RET

;==============================================================================
; HIEN THI QUET LED 7 DOAN TRONG 1 GIAY (50 x 20 ms = 1000 ms)
; Dau vao: R0 = so giay Huong A (0..99), R1 = so giay Huong B (0..99)
;==============================================================================
DISPLAY_1S:
            ; Tach hang chuc (R4) va don vi (R5) cho Huong A
            MOV     A, R0
            MOV     B, #10
            DIV     AB
            MOV     R4, A
            MOV     R5, B

            ; Tach hang chuc (R6) va don vi (R7) cho Huong B
            MOV     A, R1
            MOV     B, #10
            DIV     AB
            MOV     R6, A
            MOV     R7, B

            MOV     DPTR, #MA_7DOAN
            MOV     R2, #50             ; 50 vong x 20 ms = 1000 ms

SCAN_LOOP:
            ; --- Quet hang CHUC (10 ms) ---
            SETB    DIG_CHUC            ; Tat LED truoc khi nap ma (chong lem)
            SETB    DIG_DONVI

            MOV     A, R4
            MOVC    A, @A+DPTR
            MOV     P0, A               ; Xuat hang chuc Huong A

            MOV     A, R6
            MOVC    A, @A+DPTR
            MOV     P1, A               ; Xuat hang chuc Huong B

            CLR     DIG_CHUC            ; Bat hang chuc (PNP dan)
            LCALL   DELAY_10MS

            ; --- Quet hang DON VI (10 ms) ---
            SETB    DIG_CHUC            ; Tat LED truoc khi nap ma (chong lem)
            SETB    DIG_DONVI

            MOV     A, R5
            MOVC    A, @A+DPTR
            MOV     P0, A               ; Xuat hang don vi Huong A

            MOV     A, R7
            MOVC    A, @A+DPTR
            MOV     P1, A               ; Xuat hang don vi Huong B

            CLR     DIG_DONVI           ; Bat hang don vi (PNP dan)
            LCALL   DELAY_10MS

            DJNZ    R2, SCAN_LOOP

            ; Tat 2 chan quet truoc khi thoat
            SETB    DIG_CHUC
            SETB    DIG_DONVI
            RET

;==============================================================================
; TAO TRE 10 ms BANG TIMER 0 (POLLING TF0) - THACH ANH 12 MHz
;==============================================================================
DELAY_10MS:
            MOV     TH0, #0D8H          ; 0xD8F0 = 55536 -> dem 10000 us = 10 ms
            MOV     TL0, #0F0H
            CLR     TF0
            SETB    TR0
WAIT_TF0:
            JNB     TF0, WAIT_TF0
            CLR     TR0
            CLR     TF0
            RET

;==============================================================================
; BANG MA LED 7 DOAN ANODE CHUNG (a=bit0 ... g=bit6, dp=bit7=1)
;==============================================================================
MA_7DOAN:
            DB      0C0H, 0F9H, 0A4H, 0B0H, 99H ; 0, 1, 2, 3, 4
            DB      92H,  82H,  0F8H, 80H,  90H ; 5, 6, 7, 8, 9

            END
