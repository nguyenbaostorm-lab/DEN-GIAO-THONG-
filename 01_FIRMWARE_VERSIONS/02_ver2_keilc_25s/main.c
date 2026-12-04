/*=============================================================================
 * DO AN MON HOC: DEN GIAO THONG NGA 4 - VI DIEU KHIEN AT89S52 (8051)
 * Phien ban   : Ver 2 - Keil C chuan theo bao cao Muc 2 - 5.2 (KHUYEN DUNG)
 * Thach anh   : 12 MHz (1 chu ky may = 1 us)
 * Trinh dich  : Keil C51 (uVision 4 / 5) - tuong thich chuan C89
 *=============================================================================
 * PHAN BO CHAN (DA SUA DUT DIEM LOI TRUNG CHAN P2.2/P2.3 O MUC 4.3):
 *   P0.0 - P0.7 : Bus ma 7 doan chung (a-g, dp) cho 4 LED Anode chung
 *                 (BAT BUOC co thanh tro keo len 10 kOhm cho Port 0)
 *   P1.0        : Quet LED hang CHUC Huong A   (PNP A1015/2N3906, muc 0 bat)
 *   P1.1        : Quet LED hang DON VI Huong A (PNP A1015/2N3906, muc 0 bat)
 *   P1.2        : Quet LED hang CHUC Huong B   (PNP A1015/2N3906, muc 0 bat)
 *   P1.3        : Quet LED hang DON VI Huong B (PNP A1015/2N3906, muc 0 bat)
 *   P2.2        : Den DO Huong A   (Dong - Tay, tich cuc muc 0, tro 330 Ohm)
 *   P2.3        : Den VANG Huong A (Dong - Tay, tich cuc muc 0, tro 330 Ohm)
 *   P2.4        : Den XANH Huong A (Dong - Tay, tich cuc muc 0, tro 330 Ohm)
 *   P2.5        : Den DO Huong B   (Bac - Nam,  tich cuc muc 0, tro 330 Ohm)
 *   P2.6        : Den VANG Huong B (Bac - Nam,  tich cuc muc 0, tro 330 Ohm)
 *   P2.7        : Den XANH Huong B (Bac - Nam,  tich cuc muc 0, tro 330 Ohm)
 *=============================================================================
 * NGUYEN LY DINH THOI & QUET LED:
 *   - Timer 0 Mode 1 (16-bit), ngat moi 5 ms @ 12 MHz:
 *     65536 - 5000 = 60536 = 0xEC78 (TH0 = 0xEC, TL0 = 0x78).
 *   - 200 ngat x 5 ms = 1000 ms = 1 giay.
 *   - Moi lan ngat 5 ms quet 1 trong 4 LED -> tan so quet 50 Hz, khong nhap nhay.
 *   - May trang thai 4 pha: 25s Xanh - 3s Vang - 28s Do (chu ky tong 56s).
 *=============================================================================*/

#include <reg52.h>

/*--- Cau hinh muc tich cuc phan cung ---*/
#define LED_ON      0       /* LED don: Anode len +5V, Cathode ve VDK */
#define LED_OFF     1

#define DIGIT_ON    0       /* Quet LED qua transistor PNP: muc 0 dan */
#define DIGIT_OFF   1       /* (Neu mo phong Proteus noi truc tiep khong PNP: doi thanh 1 / 0) */

/*--- Hang so dinh thoi Timer 0 = 5 ms @ 12 MHz ---*/
#define T0_RELOAD_H 0xEC    /* 0xEC78 = 60536 = 65536 - 5000 */
#define T0_RELOAD_L 0x78
#define TICKS_PER_S 200     /* 200 x 5 ms = 1000 ms = 1s */

/*--- Thoi gian cac pha den (giay) ---*/
#define TIME_GREEN  25
#define TIME_YELLOW 3
#define TIME_RED    (TIME_GREEN + TIME_YELLOW)  /* 28 giay */

/*--- Cac trang thai cua may trang thai 4 pha ---*/
#define PHASE_A_GREEN   0
#define PHASE_A_YELLOW  1
#define PHASE_B_GREEN   2
#define PHASE_B_YELLOW  3

/*--- Khai bao chan dieu khien ---*/
sbit DIG_A_CHUC  = P1^0;
sbit DIG_A_DONVI = P1^1;
sbit DIG_B_CHUC  = P1^2;
sbit DIG_B_DONVI = P1^3;

sbit LED_A_DO    = P2^2;
sbit LED_A_VANG  = P2^3;
sbit LED_A_XANH  = P2^4;

sbit LED_B_DO    = P2^5;
sbit LED_B_VANG  = P2^6;
sbit LED_B_XANH  = P2^7;

/*--- Bang ma LED 7 doan Anode chung (a=bit0..g=bit6, dp=bit7=1) luu trong ROM ---*/
static const unsigned char code SEG_CODE[10] = {
    0xC0,   /* 0 */
    0xF9,   /* 1 */
    0xA4,   /* 2 */
    0xB0,   /* 3 */
    0x99,   /* 4 */
    0x92,   /* 5 */
    0x82,   /* 6 */
    0xF8,   /* 7 */
    0x80,   /* 8 */
    0x90    /* 9 */
};

/*--- Bien dung chung giua ngat Timer 0 va chuong trinh chinh ---*/
static volatile unsigned char disp_buf[4] = { 0xFF, 0xFF, 0xFF, 0xFF };
static volatile unsigned char scan_idx    = 0;
static volatile unsigned char tick_5ms    = 0;
static volatile bit           flag_1s     = 0;

/*--- Bien trang thai den giao thong ---*/
static unsigned char current_phase = PHASE_A_GREEN;
static unsigned char cnt_a         = TIME_GREEN;
static unsigned char cnt_b         = TIME_RED;

/*=============================================================================
 * MACRO TAT TOAN BO 4 CHAN QUET LED 7 DOAN (CHONG LEM & TRANH WARNING L15)
 *=============================================================================*/
#define DIGITS_ALL_OFF()    do { \
    DIG_A_CHUC  = DIGIT_OFF;     \
    DIG_A_DONVI = DIGIT_OFF;     \
    DIG_B_CHUC  = DIGIT_OFF;     \
    DIG_B_DONVI = DIGIT_OFF;     \
} while (0)

/*=============================================================================
 * TAT TOAN BO 6 DEN GIAO THONG (DAM BAO AN TOAN TRUOC KHI CHUYEN PHA)
 *=============================================================================*/
static void lights_all_off(void)
{
    LED_A_DO   = LED_OFF;
    LED_A_VANG = LED_OFF;
    LED_A_XANH = LED_OFF;
    LED_B_DO   = LED_OFF;
    LED_B_VANG = LED_OFF;
    LED_B_XANH = LED_OFF;
}

/*=============================================================================
 * CAP NHAT BO DEM HIEN THI 4 LED 7 DOAN (AN TOAN VOI NGAT TIMER 0)
 *=============================================================================*/
static void update_display_buffer(unsigned char sec_a, unsigned char sec_b)
{
    unsigned char d0, d1, d2, d3;
    bit et0_save;

    if (sec_a > 99) {
        sec_a = 99;
    }
    if (sec_b > 99) {
        sec_b = 99;
    }

    d0 = SEG_CODE[sec_a / 10];
    d1 = SEG_CODE[sec_a % 10];
    d2 = SEG_CODE[sec_b / 10];
    d3 = SEG_CODE[sec_b % 10];

    /* Tam khoa ngat Timer 0 trong vai chu ky may de cap nhat dong bo 4 byte */
    et0_save = ET0;
    ET0 = 0;
    disp_buf[0] = d0;
    disp_buf[1] = d1;
    disp_buf[2] = d2;
    disp_buf[3] = d3;
    ET0 = et0_save;
}

/*=============================================================================
 * CHUYEN PHA DEN AN TOAN (KHONG BAO GIO CHO PHEP 2 HUONG CUNG XANH)
 *=============================================================================*/
static void enter_phase(unsigned char phase)
{
    lights_all_off();
    current_phase = phase;

    switch (phase) {
        case PHASE_A_GREEN:
            LED_A_XANH = LED_ON;
            LED_B_DO   = LED_ON;
            cnt_a = TIME_GREEN;
            cnt_b = TIME_RED;
            break;

        case PHASE_A_YELLOW:
            LED_A_VANG = LED_ON;
            LED_B_DO   = LED_ON;
            cnt_a = TIME_YELLOW;
            cnt_b = TIME_YELLOW;
            break;

        case PHASE_B_GREEN:
            LED_A_DO   = LED_ON;
            LED_B_XANH = LED_ON;
            cnt_a = TIME_RED;
            cnt_b = TIME_GREEN;
            break;

        case PHASE_B_YELLOW:
            LED_A_DO   = LED_ON;
            LED_B_VANG = LED_ON;
            cnt_a = TIME_YELLOW;
            cnt_b = TIME_YELLOW;
            break;

        default:
            /* Trang thai an toan: DO ca 2 huong neu xay ra loi bat thuong */
            LED_A_DO = LED_ON;
            LED_B_DO = LED_ON;
            cnt_a = TIME_YELLOW;
            cnt_b = TIME_YELLOW;
            current_phase = PHASE_A_GREEN;
            break;
    }

    update_display_buffer(cnt_a, cnt_b);
}

/*=============================================================================
 * CAP NHAT LOGIC DEM LUI MOI 1 GIAY
 *=============================================================================*/
static void traffic_step_1s(void)
{
    switch (current_phase) {
        case PHASE_A_GREEN:
            if (cnt_a > 1) {
                cnt_a--;
                cnt_b--;
                update_display_buffer(cnt_a, cnt_b);
            } else {
                enter_phase(PHASE_A_YELLOW);
            }
            break;

        case PHASE_A_YELLOW:
            if (cnt_a > 1) {
                cnt_a--;
                cnt_b--;
                update_display_buffer(cnt_a, cnt_b);
            } else {
                enter_phase(PHASE_B_GREEN);
            }
            break;

        case PHASE_B_GREEN:
            if (cnt_b > 1) {
                cnt_a--;
                cnt_b--;
                update_display_buffer(cnt_a, cnt_b);
            } else {
                enter_phase(PHASE_B_YELLOW);
            }
            break;

        case PHASE_B_YELLOW:
            if (cnt_b > 1) {
                cnt_a--;
                cnt_b--;
                update_display_buffer(cnt_a, cnt_b);
            } else {
                enter_phase(PHASE_A_GREEN);
            }
            break;

        default:
            enter_phase(PHASE_A_GREEN);
            break;
    }
}

/*=============================================================================
 * KHOI TAO TIMER 0 CHE DO 1 (16-BIT) NGAT 5 ms
 *=============================================================================*/
static void timer0_init(void)
{
    TMOD &= 0xF0;           /* Xoa 4 bit cau hinh Timer 0, giu nguyen Timer 1 */
    TMOD |= 0x01;           /* Timer 0 Mode 1: 16-bit */
    TH0   = T0_RELOAD_H;    /* 0xEC */
    TL0   = T0_RELOAD_L;    /* 0x78 -> 5 ms @ 12 MHz */
    TF0   = 0;
    ET0   = 1;              /* Cho phep ngat Timer 0 */
    EA    = 1;              /* Cho phep ngat toan cuc */
    TR0   = 1;              /* Khoi chay Timer 0 */
}

/*=============================================================================
 * TRINH PHUC VU NGAT TIMER 0 (VECTOR 1 - 0x000B) - CHAY MOI 5 ms
 *=============================================================================*/
void timer0_isr(void) interrupt 1
{
    /* Nap lai gia tri Timer 0 ngay dau ngat de giam sai so thoi gian */
    TH0 = T0_RELOAD_H;
    TL0 = T0_RELOAD_L;

    /* 1. Quet 1 trong 4 LED 7 doan (chong lem bang cach tat het truoc) */
    DIGITS_ALL_OFF();
    P0 = disp_buf[scan_idx];

    switch (scan_idx) {
        case 0: DIG_A_CHUC  = DIGIT_ON; break;
        case 1: DIG_A_DONVI = DIGIT_ON; break;
        case 2: DIG_B_CHUC  = DIGIT_ON; break;
        default: DIG_B_DONVI = DIGIT_ON; break;
    }

    scan_idx++;
    if (scan_idx >= 4) {
        scan_idx = 0;
    }

    /* 2. Dem 200 ngat x 5 ms = 1 giay */
    tick_5ms++;
    if (tick_5ms >= TICKS_PER_S) {
        tick_5ms = 0;
        flag_1s  = 1;
    }
}

/*=============================================================================
 * CHUONG TRINH CHINH
 *=============================================================================*/
void main(void)
{
    P0 = 0xFF;
    DIGITS_ALL_OFF();
    lights_all_off();

    enter_phase(PHASE_A_GREEN);
    timer0_init();

    while (1) {
        if (flag_1s) {
            flag_1s = 0;
            traffic_step_1s();
        }
    }
}
