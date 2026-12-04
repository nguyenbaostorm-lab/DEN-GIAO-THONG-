/*=============================================================================
 * DO AN MON HOC: DEN GIAO THONG NGA 4 - VI DIEU KHIEN AT89S52 (8051)
 * Phien ban   : Ver 3 - Keil C nang cao (Tu dong + Che do Dem + Khan cap)
 * Thach anh   : 12 MHz (1 chu ky may = 1 us)
 * Trinh dich  : Keil C51 (uVision 4 / 5) - tuong thich chuan C89
 *=============================================================================
 * PHAN BO CHAN (TUONG THICH 100% PHAN CUNG VER 2 + THEM 2 NUT NHAN TUY CHON):
 *   P0.0 - P0.7 : Bus ma 7 doan chung (a-g, dp) cho 4 LED Anode chung (tro keo 10k)
 *   P1.0 - P1.3 : Quet 4 LED 7 doan (A chuc, A don vi, B chuc, B don vi - PNP muc 0)
 *   P2.2 - P2.4 : Den DO / VANG / XANH Huong A (Dong - Tay, tich cuc muc 0)
 *   P2.5 - P2.7 : Den DO / VANG / XANH Huong B (Bac - Nam,  tich cuc muc 0)
 *   P3.2        : Nut chuyen che do TU DONG <-> DEM NHAP NHAY VANG (noi GND, tuy chon)
 *   P3.3        : Nut KHAN CAP / DO CA 2 HUONG <-> TU DONG         (noi GND, tuy chon)
 *
 * LUU Y: Neu khong lap 2 nut nhan o P3.2 / P3.3, tro keo len noi cua Port 3
 *        giu muc 1 nen mach van chay binh thuong o che do TU DONG (25s/3s/28s).
 *=============================================================================*/

#include <reg52.h>

/*--- Cau hinh muc tich cuc phan cung ---*/
#define LED_ON          0       /* LED don: Anode +5V, Cathode ve VDK */
#define LED_OFF         1

#define DIGIT_ON        0       /* Quet LED qua PNP: muc 0 dan */
#define DIGIT_OFF       1

#define SEG_BLANK       0xFF    /* Tat het cac doan */
#define SEG_DASH        0xBF    /* Ky tu '-' (chi sang doan g = bit6 = 0) */

/*--- Hang so dinh thoi Timer 0 = 5 ms @ 12 MHz ---*/
#define T0_RELOAD_H     0xEC    /* 65536 - 5000 = 60536 = 0xEC78 */
#define T0_RELOAD_L     0x78
#define TICKS_500MS     100     /* 100 x 5 ms = 500 ms */
#define DEBOUNCE_TICKS  5       /* 5 x 5 ms = 25 ms chong doi phim */

/*--- Thoi gian cac pha den (giay) ---*/
#define TIME_GREEN      25
#define TIME_YELLOW     3
#define TIME_RED        (TIME_GREEN + TIME_YELLOW)  /* 28 giay */

/*--- Che do hoat dong ---*/
#define MODE_AUTO        0      /* Chu ky 4 pha binh thuong */
#define MODE_NIGHT_BLINK 1      /* Nhap nhay den Vang ca 2 huong (0.5s/0.5s) */
#define MODE_ALL_RED     2      /* Khan cap: Do ca 2 huong */

/*--- Cac pha cua che do TU DONG ---*/
#define PHASE_A_GREEN    0
#define PHASE_A_YELLOW   1
#define PHASE_B_GREEN    2
#define PHASE_B_YELLOW   3

/*--- Khai bao chan ---*/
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

sbit BTN_NIGHT   = P3^2;        /* Nhan = 0 (noi GND) */
sbit BTN_ALL_RED = P3^3;        /* Nhan = 0 (noi GND) */

#define DIGITS_ALL_OFF()    do { \
    DIG_A_CHUC  = DIGIT_OFF;     \
    DIG_A_DONVI = DIGIT_OFF;     \
    DIG_B_CHUC  = DIGIT_OFF;     \
    DIG_B_DONVI = DIGIT_OFF;     \
} while (0)

/*--- Bang ma LED 7 doan Anode chung (luu ROM) ---*/
static const unsigned char code SEG_CODE[10] = {
    0xC0, 0xF9, 0xA4, 0xB0, 0x99,
    0x92, 0x82, 0xF8, 0x80, 0x90
};

/*--- Bien dung chung voi ngat Timer 0 ---*/
static volatile unsigned char disp_buf[4]    = { 0xFF, 0xFF, 0xFF, 0xFF };
static volatile unsigned char scan_idx       = 0;
static volatile unsigned char tick_5ms       = 0;
static volatile bit           half_sec_odd   = 0;
static volatile bit           flag_500ms     = 0;
static volatile bit           flag_1s        = 0;

/*--- Bien chong doi 2 nut nhan (xu ly trong ngat 5 ms) ---*/
static volatile unsigned char btn1_cnt       = 0;
static volatile unsigned char btn2_cnt       = 0;
static volatile bit           btn1_latched   = 0;
static volatile bit           btn2_latched   = 0;
static volatile bit           evt_btn_night  = 0;
static volatile bit           evt_btn_red    = 0;

/*--- Bien trang thai he thong ---*/
static unsigned char sys_mode      = MODE_AUTO;
static unsigned char current_phase = PHASE_A_GREEN;
static unsigned char cnt_a         = TIME_GREEN;
static unsigned char cnt_b         = TIME_RED;
static bit           blink_state   = 0;

/*=============================================================================
 * TAT TOAN BO 6 DEN GIAO THONG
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
 * GHI DONG BO 4 BYTE MA 7 DOAN VAO BO DEM HIEN THI
 *=============================================================================*/
static void set_display_raw(unsigned char d0, unsigned char d1,
                            unsigned char d2, unsigned char d3)
{
    bit et0_save;

    et0_save = ET0;
    ET0 = 0;
    disp_buf[0] = d0;
    disp_buf[1] = d1;
    disp_buf[2] = d2;
    disp_buf[3] = d3;
    ET0 = et0_save;
}

static void update_display_numbers(unsigned char sec_a, unsigned char sec_b)
{
    if (sec_a > 99) {
        sec_a = 99;
    }
    if (sec_b > 99) {
        sec_b = 99;
    }

    set_display_raw(SEG_CODE[sec_a / 10], SEG_CODE[sec_a % 10],
                    SEG_CODE[sec_b / 10], SEG_CODE[sec_b % 10]);
}

/*=============================================================================
 * RESET BO DEM THOI GIAN AN TOAN KHI DOI CHE DO
 *=============================================================================*/
static void reset_timebase(void)
{
    bit et0_save;

    et0_save = ET0;
    ET0 = 0;
    tick_5ms     = 0;
    half_sec_odd = 0;
    flag_500ms   = 0;
    flag_1s      = 0;
    ET0 = et0_save;
}

/*=============================================================================
 * CHUYEN PHA CHE DO TU DONG (KHONG BAO GIO 2 HUONG CUNG XANH)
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
            LED_A_DO = LED_ON;
            LED_B_DO = LED_ON;
            cnt_a = TIME_YELLOW;
            cnt_b = TIME_YELLOW;
            current_phase = PHASE_A_GREEN;
            break;
    }

    update_display_numbers(cnt_a, cnt_b);
}

/*=============================================================================
 * CHUYEN CHE DO HE THONG (AUTO / NIGHT_BLINK / ALL_RED)
 *=============================================================================*/
static void enter_mode(unsigned char new_mode)
{
    sys_mode = new_mode;
    reset_timebase();
    lights_all_off();

    if (sys_mode == MODE_AUTO) {
        enter_phase(PHASE_A_GREEN);
    } else if (sys_mode == MODE_NIGHT_BLINK) {
        blink_state = 1;
        LED_A_VANG  = LED_ON;
        LED_B_VANG  = LED_ON;
        set_display_raw(SEG_DASH, SEG_DASH, SEG_DASH, SEG_DASH);
    } else {
        /* MODE_ALL_RED: khoa an toan Do ca 2 huong */
        LED_A_DO = LED_ON;
        LED_B_DO = LED_ON;
        update_display_numbers(0, 0);
    }
}

/*=============================================================================
 * CAP NHAT LOGIC CHE DO TU DONG MOI 1 GIAY
 *=============================================================================*/
static void traffic_step_1s(void)
{
    switch (current_phase) {
        case PHASE_A_GREEN:
            if (cnt_a > 1) {
                cnt_a--;
                cnt_b--;
                update_display_numbers(cnt_a, cnt_b);
            } else {
                enter_phase(PHASE_A_YELLOW);
            }
            break;

        case PHASE_A_YELLOW:
            if (cnt_a > 1) {
                cnt_a--;
                cnt_b--;
                update_display_numbers(cnt_a, cnt_b);
            } else {
                enter_phase(PHASE_B_GREEN);
            }
            break;

        case PHASE_B_GREEN:
            if (cnt_b > 1) {
                cnt_a--;
                cnt_b--;
                update_display_numbers(cnt_a, cnt_b);
            } else {
                enter_phase(PHASE_B_YELLOW);
            }
            break;

        case PHASE_B_YELLOW:
            if (cnt_b > 1) {
                cnt_a--;
                cnt_b--;
                update_display_numbers(cnt_a, cnt_b);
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
    TMOD &= 0xF0;
    TMOD |= 0x01;
    TH0   = T0_RELOAD_H;
    TL0   = T0_RELOAD_L;
    TF0   = 0;
    ET0   = 1;
    EA    = 1;
    TR0   = 1;
}

/*=============================================================================
 * TRINH PHUC VU NGAT TIMER 0 (5 ms @ 12 MHz)
 * - Quet 4 LED 7 doan (50 Hz)
 * - Chong doi 2 nut nhan (25 ms)
 * - Tao co dinh thoi 500 ms va 1000 ms
 *=============================================================================*/
void timer0_isr(void) interrupt 1
{
    TH0 = T0_RELOAD_H;
    TL0 = T0_RELOAD_L;

    /* 1. Quet 1 trong 4 LED 7 doan */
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

    /* 2. Chong doi nut BTN_NIGHT (P3.2) */
    if (BTN_NIGHT == 0) {
        if (btn1_cnt < DEBOUNCE_TICKS) {
            btn1_cnt++;
        } else if (!btn1_latched) {
            btn1_latched  = 1;
            evt_btn_night = 1;
        }
    } else {
        btn1_cnt     = 0;
        btn1_latched = 0;
    }

    /* 3. Chong doi nut BTN_ALL_RED (P3.3) */
    if (BTN_ALL_RED == 0) {
        if (btn2_cnt < DEBOUNCE_TICKS) {
            btn2_cnt++;
        } else if (!btn2_latched) {
            btn2_latched = 1;
            evt_btn_red  = 1;
        }
    } else {
        btn2_cnt     = 0;
        btn2_latched = 0;
    }

    /* 4. Bo dem 500 ms (100 tick) va 1000 ms (200 tick) */
    tick_5ms++;
    if (tick_5ms >= TICKS_500MS) {
        tick_5ms   = 0;
        flag_500ms = 1;
        if (half_sec_odd) {
            half_sec_odd = 0;
            flag_1s      = 1;
        } else {
            half_sec_odd = 1;
        }
    }
}

/*=============================================================================
 * CHUONG TRINH CHINH
 *=============================================================================*/
void main(void)
{
    P0 = 0xFF;
    P3 = 0xFF;              /* Cau hinh Port 3 la ngo vao co tro keo len noi */
    DIGITS_ALL_OFF();
    lights_all_off();

    enter_mode(MODE_AUTO);
    timer0_init();

    while (1) {
        /* Xu ly nut chuyen che do Dem nhap nhay Vang */
        if (evt_btn_night) {
            evt_btn_night = 0;
            if (sys_mode == MODE_NIGHT_BLINK) {
                enter_mode(MODE_AUTO);
            } else {
                enter_mode(MODE_NIGHT_BLINK);
            }
        }

        /* Xu ly nut Khan cap Do ca 2 huong */
        if (evt_btn_red) {
            evt_btn_red = 0;
            if (sys_mode == MODE_ALL_RED) {
                enter_mode(MODE_AUTO);
            } else {
                enter_mode(MODE_ALL_RED);
            }
        }

        /* Xu ly dinh thoi theo che do hien tai */
        if (sys_mode == MODE_AUTO) {
            if (flag_1s) {
                flag_1s = 0;
                traffic_step_1s();
            }
        } else if (sys_mode == MODE_NIGHT_BLINK) {
            if (flag_500ms) {
                flag_500ms  = 0;
                blink_state = !blink_state;
                if (blink_state) {
                    LED_A_VANG = LED_ON;
                    LED_B_VANG = LED_ON;
                    set_display_raw(SEG_DASH, SEG_DASH, SEG_DASH, SEG_DASH);
                } else {
                    LED_A_VANG = LED_OFF;
                    LED_B_VANG = LED_OFF;
                    set_display_raw(SEG_BLANK, SEG_BLANK, SEG_BLANK, SEG_BLANK);
                }
            }
        }
    }
}
