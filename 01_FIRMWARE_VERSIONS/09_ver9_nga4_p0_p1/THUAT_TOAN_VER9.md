# Tài Liệu Thuật Toán — Đèn Giao Thông Ngã 4 (Ver 9.0 — AT89S52)

- **Mã nguồn:** [Ver9.0.asm](file:///d:/Den%20giao%20thong/firmware/ver9_nga4_p0_p1/Ver9.0.asm)
- **Tệp nạp HEX:** [Ver9.0.hex](file:///d:/Den%20giao%20thong/hex/Ver9.0.hex) (`222 byte`)
- **Vi điều khiển:** AT89S52 (họ 8051) — Thạch anh **12 MHz** (`1 chu kỳ máy = 1 µs`)
- **Ngôn ngữ:** Assembly 8051 (`A51`)

---

## 1. Mục tiêu & Đặc điểm nổi bật của Ver 9.0

1. Điều khiển đồng thời **6 đèn giao thông** cho ngã 4 (2 hướng vuông góc A và B) theo vòng lặp 4 pha đối xứng: **`15s → 3s → 15s → 3s`** (tổng chu kỳ `36s`), bảo đảm **tuyệt đối không bao giờ hai hướng cùng sáng đèn xanh**.
2. Xuất **đồng thời cùng một giá trị đếm ngược** ra **2 bộ LED 7 đoạn Anode chung** trên **Port 0 (`P0.0–P0.6`)** và **Port 1 (`P1.0–P1.6`)**, dùng chung 2 đường quét **`P2.0` (Hàng Đơn vị)** và **`P2.1` (Hàng Chục)** qua transistor NPN (`S8050`/`C1815`, mức `HIGH = 1` là bật).
3. Áp dụng kỹ thuật **Dead-Time (`200 µs`)** tắt sạch cả 2 transistor và cả 2 port `P0`, `P1` trước mỗi lần chuyển chữ số để **triệt tiêu hoàn toàn hiện tượng nhiễu/lem bóng (ghosting)**.

---

## 2. Phân bố chân phần cứng & Quy ước thanh ghi

### 2.1. Bảng phân bố chân AT89S52

| Chân / Port | Ký hiệu trong code | Chức năng | Mức tích cực |
| :--- | :--- | :--- | :--- |
| `P0.0 – P0.6` | `P0` | Bus 7 đoạn `a – g` cho **Bộ LED #2** *(cần thanh trở kéo lên `10 kΩ` lên `+5V`)* | **Mức `0` = Sáng** (Anode chung) |
| `P1.0 – P1.6` | `P1` | Bus 7 đoạn `a – g` cho **Bộ LED #1** | **Mức `0` = Sáng** (Anode chung) |
| `P2.0` | `DIG_DONVI` | Quét chung **Hàng Đơn vị** cho cả 2 bộ LED (qua `S8050`/`C1815`) | **Mức `1` (`HIGH`) = Bật** |
| `P2.1` | `DIG_CHUC` | Quét chung **Hàng Chục** cho cả 2 bộ LED (qua `S8050`/`C1815`) | **Mức `1` (`HIGH`) = Bật** |
| `P2.2` | `LED_DO_A` | Đèn **Đỏ** Hướng A | **Mức `1` (`HIGH`) = Sáng** |
| `P2.3` | `LED_VANG_A` | Đèn **Vàng** Hướng A | **Mức `1` (`HIGH`) = Sáng** |
| `P2.4` | `LED_XANH_A` | Đèn **Xanh** Hướng A | **Mức `1` (`HIGH`) = Sáng** |
| `P2.5` | `LED_DO_B` | Đèn **Đỏ** Hướng B | **Mức `1` (`HIGH`) = Sáng** |
| `P2.6` | `LED_VANG_B` | Đèn **Vàng** Hướng B | **Mức `1` (`HIGH`) = Sáng** |
| `P2.7` | `LED_XANH_B` | Đèn **Xanh** Hướng B | **Mức `1` (`HIGH`) = Sáng** |

### 2.2. Quy ước sử dụng thanh ghi 8051

| Thanh ghi | Vai trò trong chương trình |
| :---: | :--- |
| `SP` | Đặt về `0x60` (vùng RAM an toàn cho ngăn xếp khi gọi `LCALL` lồng nhau) |
| `R0` | Giá trị giây hiện tại đang hiển thị đếm ngược (`15 → 01` hoặc `03 → 01`) |
| `R3` | Bộ đếm số giây còn lại của pha hiện tại (dùng với `DJNZ R3`) |
| `R4` | Chữ số **Hàng Chục** sau khi tách (`R0 ÷ 10`, phần thương) |
| `R5` | Chữ số **Hàng Đơn vị** sau khi tách (`R0 % 10`, phần dư) |
| `R2` | Bộ đếm **100 vòng quét** trong `DISPLAY_1S` (`100 × 10 ms = 1000 ms = 1 s`) |
| `DPTR` | Con trỏ trỏ tới bảng mã LED 7 đoạn `MA_7DOAN` trong bộ nhớ ROM |
| `A`, `B` | Thanh ghi tính toán chia `DIV AB` và tra bảng `MOVC A, @A+DPTR` |

---

## 3. Lưu đồ thuật toán (chuẩn ISO: Start/End, Hình chữ nhật, Hình bình hành, Hàm con, Hình thoi)

### Quy ước ký hiệu lưu đồ
| Hình khối | Ký hiệu Mermaid | Ý nghĩa |
| :--- | :---: | :--- |
| **Hình bầu dục (Oval)** | `(["..."])` | **Start / End** (Bắt đầu / Kết thúc / Trở về `RET`) |
| **Hình chữ nhật (Vuông)** | `["..."]` | **Khối xử lý / tính toán / gán thanh ghi** (`SP, TMOD, R0, R3, DIV AB...`) |
| **Hình bình hành (Nghiêng)** | `[/"..."/]` | **Khối xuất dữ liệu ra Port** (`P0, P1, P2` điều khiển LED & đèn) |
| **Hình chữ nhật 2 vạch dọc** | `[["..."]]` | **Khối gọi chương trình con** (`DISPLAY_1S`, `DELAY_200US`, `DELAY_4800US`) |
| **Hình thoi (Diamond)** | `{"..."}` | **Khối kiểm tra điều kiện** phân nhánh **Đúng / Sai** (`R3 = 0?`, `R2 = 0?`, `TF0 = 1?`) |

### 3.1. Lưu đồ chương trình chính (`MAIN` & `LOOP_VER9`)

![Lưu đồ thuật toán chương trình chính Ver 9.0](luu_do_chinh_ver9.png)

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

### 3.2. Lưu đồ chương trình con quét LED 1 giây (`DISPLAY_1S`) & Timer 0 (`DELAY`)

![Lưu đồ hàm quét LED 1 giây và Timer 0 Ver 9.0](luu_do_quet_led_ver9.png)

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

```mermaid
flowchart TD
    T_IN(["BẮT ĐẦU (DELAY Timer 0)"]) --> T_LOAD["Nạp TH0, TL0 (0xFF38 = 200 us / 0xED40 = 4.8 ms)"]
    T_LOAD --> T_RUN["Xóa TF0 = 0; Khởi chạy TR0 = 1"]
    T_RUN --> T_CHK{"TF0 = 1 (Đã tràn)?"}
    T_CHK -- "Sai (Chờ tràn)" --> T_CHK
    T_CHK -- "Đúng" --> T_STOP["Dừng TR0 = 0; Xóa TF0 = 0"]
    T_STOP --> T_OUT(["TRỞ VỀ (RET)"])
```

---

## 4. Giải thích chi tiết từng khối thuật toán

### 4.1. Khởi tạo hệ thống (`MAIN`) & Cơ chế an toàn chuyển pha (`ALL_LIGHTS_OFF`)
- Tại `MAIN` (dòng 45–50):
  - `MOV SP, #60H`: dời con trỏ ngăn xếp lên địa chỉ `0x60` để không đè lên các thanh ghi làm việc `R0–R7` (`0x00–0x07`).
  - `MOV P0, #0FFH` và `MOV P1, #0FFH`: đưa tất cả 7 đoạn về mức `1` (tắt hoàn toàn do LED Anode chung).
  - `MOV P2, #00H`: đưa `P2.0–P2.7` về mức `0` (tắt cả 2 transistor quét lẫn 6 đèn tín hiệu ngay khi cấp nguồn).
  - `MOV TMOD, #01H`: chọn **Timer 0 hoạt động ở Mode 1 (bộ đếm 16-bit)**, nguồn xung nội.
- Trước khi vào mỗi pha mới, chương trình **luôn gọi `LCALL ALL_LIGHTS_OFF`** (dòng 110–117) để xóa sạch 6 bit `P2.2–P2.7` về `0`, sau đó mới bật đúng 2 đèn của pha mới → bảo đảm không bao giờ xảy ra xung đột 2 hướng cùng xanh.

### 4.2. Bảng trạng thái 4 pha đèn giao thông

| Pha | Thời gian | Đếm ngược | `P2.2` (Đỏ A) | `P2.3` (Vàng A) | `P2.4` (Xanh A) | `P2.5` (Đỏ B) | `P2.6` (Vàng B) | `P2.7` (Xanh B) | Ý nghĩa |
| :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :--- |
| **1** | `15s` | `15 → 01` | **`1`** | `0` | `0` | `0` | `0` | **`1`** | Hướng A dừng, Hướng B đi |
| **2** | `3s` | `03 → 01` | `0` | **`1`** | `0` | `0` | **`1`** | `0` | Cả 2 hướng chuyển pha Vàng |
| **3** | `15s` | `15 → 01` | `0` | `0` | **`1`** | **`1`** | `0` | `0` | Hướng A đi, Hướng B dừng |
| **4** | `3s` | `03 → 01` | `0` | **`1`** | `0` | `0` | **`1`** | `0` | Cả 2 hướng chuyển pha Vàng |

### 4.3. Thuật toán tách 2 chữ số (Hàng Chục & Hàng Đơn vị)
Trong hàm `DISPLAY_1S` (dòng 123–127):
```asm
MOV     A, R0       ; Đưa số giây hiện tại vào thanh ghi A
MOV     B, #10      ; Số chia = 10
DIV     AB          ; Chia nguyên: A = thương (Chục), B = số dư (Đơn vị)
MOV     R4, A       ; Lưu Hàng Chục vào R4
MOV     R5, B       ; Lưu Hàng Đơn vị vào R5
```
- **Ví dụ khi `R0 = 15`:** `15 ÷ 10` cho thương `A = 1` (`R4 = 1`) và số dư `B = 5` (`R5 = 5`).
- **Ví dụ khi `R0 = 03`:** `3 ÷ 10` cho thương `A = 0` (`R4 = 0`) và số dư `B = 3` (`R5 = 3`).

### 4.4. Thuật toán quét LED đồng thời 2 Port (`P0` & `P1`) có Dead-Time chống lem
Mắt người lưu ảnh khoảng `1/24` giây (~40 ms). Nếu ta quét luân phiên 2 chữ số với chu kỳ `10 ms` (tần số `100 Hz`), mắt người sẽ thấy cả 2 chữ số sáng đứng yên cùng lúc:
- **Khung 1 — Hiển thị Hàng Chục (`5.0 ms`):**
  1. Tắt cả 2 transistor (`CLR DIG_CHUC`, `CLR DIG_DONVI`) và tắt sạch 7 đoạn (`MOV P0, #0FFH`, `MOV P1, #0FFH`).
  2. Chờ **`200 µs` (`DELAY_200US`)** để transistor `S8050`/`C1815` khóa tắt hoàn toàn, xả hết điện tích cực B (tránh bóng mờ của số Đơn vị dính sang số Chục).
  3. Tra bảng `MA_7DOAN` theo chỉ số `R4` (`MOVC A, @A+DPTR`), rồi xuất đồng thời ra cả `P0` và `P1` (`MOV P0, A` và `MOV P1, A`).
  4. Bật chung Hàng Chục (`SETB DIG_CHUC` → `P2.1 = 1`) và giữ sáng **`4.8 ms` (`DELAY_4800US`)**.
- **Khung 2 — Hiển thị Hàng Đơn vị (`5.0 ms`):**
  - Thực hiện tương tự 4 bước trên với `R5` và bật `SETB DIG_DONVI` (`P2.0 = 1`).
- **Tạo đúng 1 giây:** Tổng thời gian 1 vòng quét là `5.0 ms + 5.0 ms = 10.0 ms`. Lặp lại `R2 = 100` lần (`DJNZ R2, SCAN_LOOP`) sẽ đạt chính xác:
  $$T = 100 \times (0.2\text{ ms} + 4.8\text{ ms} + 0.2\text{ ms} + 4.8\text{ ms}) = 100 \times 10\text{ ms} = 1000\text{ ms} = 1\text{ s}$$

### 4.5. Công thức tính giá trị nạp Timer 0 (Mode 1 — 16-bit, thạch anh 12 MHz)
Với thạch anh $f_{\text{osc}} = 12\text{ MHz}$, tần số xung đếm của Timer 0 là $f_{\text{osc}} / 12 = 1\text{ MHz}$ → **1 chu kỳ máy = `1 µs`**. Timer 16-bit tràn khi đếm qua `65536` (`0x10000`), do đó giá trị cần nạp trước là:
$$N = 65536 - t_{\mu\text{s}}$$

- **Trễ Dead-Time `200 µs` (`DELAY_200US`, dòng 170–179):**
  $$N_{200} = 65536 - 200 = 65336 = \texttt{0xFF38} \implies \texttt{TH0 = 0FFH},\ \texttt{TL0 = 38H}$$
- **Trễ giữ sáng `4800 µs = 4.8 ms` (`DELAY_4800US`, dòng 184–193):**
  $$N_{4800} = 65536 - 4800 = 60736 = \texttt{0xED40} \implies \texttt{TH0 = 0EDH},\ \texttt{TL0 = 40H}$$
- Cả 2 hàm đều dùng kỹ thuật **polling cờ tràn `TF0`** (`JNB TF0, WAIT_...`): khởi động `SETB TR0`, chờ `TF0 = 1` thì dừng `CLR TR0` và xóa cờ `CLR TF0`.

### 4.6. Bảng mã LED 7 đoạn Anode chung (`MA_7DOAN`)
Thứ tự bit từ thấp đến cao: `bit0 = a`, `bit1 = b`, `bit2 = c`, `bit3 = d`, `bit4 = e`, `bit5 = f`, `bit6 = g`, `bit7 = dp` (luôn để `1` để tắt dấu chấm). Đoạn sáng tương ứng bit **`0`**, đoạn tắt là bit **`1`**:

| Chữ số | Các đoạn sáng | Nhị phân (`dp g f e d c b a`) | Mã HEX trong `Ver9.0.asm` |
| :---: | :--- | :---: | :---: |
| **0** | `a, b, c, d, e, f` | `1100 0000` | `0C0H` |
| **1** | `b, c` | `1111 1001` | `0F9H` |
| **2** | `a, b, d, e, g` | `1010 0100` | `0A4H` |
| **3** | `a, b, c, d, g` | `1011 0000` | `0B0H` |
| **4** | `b, c, f, g` | `1001 1001` | `99H` |
| **5** | `a, c, d, f, g` | `1001 0010` | `92H` |
| **6** | `a, c, d, e, f, g` | `1000 0010` | `82H` |
| **7** | `a, b, c` | `1111 1000` | `0F8H` |
| **8** | `a, b, c, d, e, f, g` | `1000 0000` | `80H` |
| **9** | `a, b, c, d, f, g` | `1001 0000` | `90H` |

---

## 5. Tóm tắt ngắn gọn để thuyết trình / hỏi đáp

- **Hỏi: Tại sao phải có `DELAY_200US` trước khi bật mỗi chữ số?**
  - **Đáp:** Để tạo khoảng nghỉ (*dead-time*) cho transistor `S8050`/`C1815` khóa tắt hoàn toàn sau khi ngắt xung cực B, tránh hiện tượng mã của chữ số cũ còn lọt sang chữ số mới gây lem bóng (*ghosting*).
- **Hỏi: Tại sao chỉ dùng 2 chân `P2.0`, `P2.1` mà hiển thị được tới 4 chữ số (2 cụm LED)?**
  - **Đáp:** Nhờ xuất song song dữ liệu ra 2 port độc lập (`P0` và `P1`) và dùng chung 2 tín hiệu quét Hàng Chục (`P2.1`) và Hàng Đơn vị (`P2.0`). Cách này giữ nguyên chu kỳ làm việc **50%** (mỗi LED sáng 1/2 thời gian) nên đèn sáng gấp đôi so với quét 4 LED chung 1 port (25%).
- **Hỏi: Làm sao tính ra đúng 1 giây khi thạch anh là 12 MHz?**
  - **Đáp:** 1 chu kỳ máy = `1 µs`. Mỗi LED tốn `200 µs` tắt + `4800 µs` sáng = `5 ms`. Quét đủ 2 LED (Chục + Đơn vị) mất `10 ms` (tần số quét `100 Hz`, không nhấp nháy). Lặp lại `100` vòng (`R2 = 100`) thu được đúng `100 × 10 ms = 1000 ms = 1 giây`.

