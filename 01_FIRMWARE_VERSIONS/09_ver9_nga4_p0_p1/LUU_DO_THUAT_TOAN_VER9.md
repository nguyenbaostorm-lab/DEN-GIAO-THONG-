# Lưu Đồ Thuật Toán — Đèn Giao Thông Ngã 4 (Ver 9.0 — AT89S52)

- **Mã nguồn:** [Ver9.0.asm](<file:///d:/Den%20giao%20thong/firmware/ver9_nga4_p0_p1/Ver9.0.asm>)
- **File nạp HEX:** [Ver9.0.hex](<file:///d:/Den%20giao%20thong/hex/Ver9.0.hex>)
- **Tài liệu giải thích chi tiết:** [THUAT_TOAN_VER9.md](<file:///d:/Den%20giao%20thong/firmware/ver9_nga4_p0_p1/THUAT_TOAN_VER9.md>)

---

## Lưu đồ tổng hợp (1 trang duy nhất — đủ Chương trình chính + Quét LED + Timer 0)

![Lưu đồ thuật toán tổng hợp Ver 9.0](LUU_DO_TONG_HOP_VER9.png)

---

## Quy ước 5 hình khối chuẩn ISO

| Hình khối                             | Ký hiệu Mermaid | Ý nghĩa                                                                                                           |
| :-------------------------------------- | :---------------: | :------------------------------------------------------------------------------------------------------------------ |
| **Hình bầu dục (Oval)**        |   `(["..."])`   | **Bắt đầu (`START`) / Kết thúc (`END`) / Trở về (`RET`)**                                        |
| **Hình chữ nhật (Vuông)**     |    `["..."]`    | **Khối xử lý / tính toán / gán thanh ghi** (`SP, TMOD, R0, R3, DIV AB...`)                            |
| **Hình bình hành (Nghiêng)**  |   `[/"..."/]`   | **Khối xuất dữ liệu ra Port** (`P0, P1, P2` điều khiển LED & đèn)                                  |
| **Hình chữ nhật 2 vạch dọc** |   `[["..."]]`   | **Khối gọi chương trình con** (`DISPLAY_1S`, `DELAY_200US`, `DELAY_4800US`)                        |
| **Hình thoi (Diamond)**          |    `{"..."}`    | **Khối kiểm tra điều kiện** phân nhánh **Đúng / Sai** (`R3 = 0?`, `R2 = 0?`, `TF0 = 1?`) |

---

## 1. Lưu đồ Chương trình chính (`MAIN` & `LOOP_VER9` — 4 pha 15s / 3s / 15s / 3s)

![Lưu đồ chương trình chính Ver 9.0](luu_do_chinh_ver9.png)

```mermaid
flowchart TD
    START(["BẮT ĐẦU (START)"]) --> INIT["Khởi tạo: SP = 60H, TMOD = 01H (Timer 0 Mode 1)"]
    INIT --> CLR_IO[/"Xuất tắt hết: P0 = FFH, P1 = FFH, P2 = 00H"/]
    CLR_IO --> P1_IO[/"PHA 1: Tắt 6 đèn; Bật P2.2 (Đỏ A) + P2.7 (Xanh B)"/]
    P1_IO --> P1_SET["Gán R0 = 15, R3 = 15"]
    P1_SET --> P1_SUB[["Gọi hàm DISPLAY_1S"]]
    P1_SUB --> P1_DEC["Giảm R0 = R0 - 1, R3 = R3 - 1"]
    P1_DEC --> P1_CHK{"R3 = 0?"}
    P1_CHK -- "Sai" --> P1_SUB
    P1_CHK -- "Đúng" --> P2_IO[/"PHA 2: Tắt 6 đèn; Bật P2.3 (Vàng A) + P2.6 (Vàng B)"/]
    P2_IO --> P2_SET["Gán R0 = 3, R3 = 3"]
    P2_SET --> P2_SUB[["Gọi hàm DISPLAY_1S"]]
    P2_SUB --> P2_DEC["Giảm R0 = R0 - 1, R3 = R3 - 1"]
    P2_DEC --> P2_CHK{"R3 = 0?"}
    P2_CHK -- "Sai" --> P2_SUB
    P2_CHK -- "Đúng" --> P3_IO[/"PHA 3: Tắt 6 đèn; Bật P2.5 (Đỏ B) + P2.4 (Xanh A)"/]
    P3_IO --> P3_SET["Gán R0 = 15, R3 = 15"]
    P3_SET --> P3_SUB[["Gọi hàm DISPLAY_1S"]]
    P3_SUB --> P3_DEC["Giảm R0 = R0 - 1, R3 = R3 - 1"]
    P3_DEC --> P3_CHK{"R3 = 0?"}
    P3_CHK -- "Sai" --> P3_SUB
    P3_CHK -- "Đúng" --> P4_IO[/"PHA 4: Tắt 6 đèn; Bật P2.3 (Vàng A) + P2.6 (Vàng B)"/]
    P4_IO --> P4_SET["Gán R0 = 3, R3 = 3"]
    P4_SET --> P4_SUB[["Gọi hàm DISPLAY_1S"]]
    P4_SUB --> P4_DEC["Giảm R0 = R0 - 1, R3 = R3 - 1"]
    P4_DEC --> P4_CHK{"R3 = 0?"}
    P4_CHK -- "Sai" --> P4_SUB
    P4_CHK -- "Đúng" --> PWR{"Còn cấp nguồn?"}
    PWR -- "Đúng (LJMP LOOP_VER9)" --> P1_IO
    PWR -- "Sai (Tắt nguồn)" --> STOP(["KẾT THÚC (END)"])
```

---

## 2. Lưu đồ Chương trình con Quét LED 1 giây (`DISPLAY_1S`) & Timer 0 (`DELAY`)

![Lưu đồ chương trình con Quét LED và Timer 0 Ver 9.0](luu_do_quet_led_ver9.png)

### 2.1. Hàm `DISPLAY_1S` (Quét đồng thời `P0` & `P1`, Dead-Time `200 µs`, `100 Hz`)

```mermaid
flowchart TD
    D_IN(["BẮT ĐẦU (DISPLAY_1S)"]) --> SPLIT["Tách số: A = R0, B = 10 -> DIV AB -> R4 = Chục, R5 = Đơn vị"]
    SPLIT --> SETUP["Gán DPTR = #MA_7DOAN, R2 = 100 (100 x 10 ms = 1s)"]
    SETUP --> F1_OFF[/"Tắt P2.1 = 0, P2.0 = 0; P0 = FFH, P1 = FFH"/]
    F1_OFF --> F1_DT[["Gọi DELAY_200US (Dead-Time)"]]
    F1_DT --> F1_ON[/"Tra mã R4 -> Xuất P0, P1; Bật Chục P2.1 = 1"/]
    F1_ON --> F1_T[["Gọi DELAY_4800US (Sáng 4.8 ms)"]]
    F1_T --> F2_OFF[/"Tắt P2.1 = 0, P2.0 = 0; P0 = FFH, P1 = FFH"/]
    F2_OFF --> F2_DT[["Gọi DELAY_200US (Dead-Time)"]]
    F2_DT --> F2_ON[/"Tra mã R5 -> Xuất P0, P1; Bật Đơn vị P2.0 = 1"/]
    F2_ON --> F2_T[["Gọi DELAY_4800US (Sáng 4.8 ms)"]]
    F2_T --> DEC_R2["Giảm R2 = R2 - 1"]
    DEC_R2 --> CHK_R2{"R2 = 0?"}
    CHK_R2 -- "Sai" --> F1_OFF
    CHK_R2 -- "Đúng" --> D_CLR[/"Tắt sạch P2.1, P2.0, P0, P1"/]
    D_CLR --> D_OUT(["TRỞ VỀ (RET)"])
```

### 2.2. Hàm `DELAY_200US` & `DELAY_4800US` (Timer 0 Mode 1 — 12 MHz)

```mermaid
flowchart TD
    T_IN(["BẮT ĐẦU (DELAY Timer 0)"]) --> T_LOAD["Nạp TH0, TL0 (0xFF38 = 200 us / 0xED40 = 4.8 ms)"]
    T_LOAD --> T_RUN["Xóa TF0 = 0; Khởi chạy TR0 = 1"]
    T_RUN --> T_CHK{"TF0 = 1 (Đã tràn)?"}
    T_CHK -- "Sai (Chờ tràn)" --> T_CHK
    T_CHK -- "Đúng" --> T_STOP["Dừng TR0 = 0; Xóa TF0 = 0"]
    T_STOP --> T_OUT(["TRỞ VỀ (RET)"])
```
