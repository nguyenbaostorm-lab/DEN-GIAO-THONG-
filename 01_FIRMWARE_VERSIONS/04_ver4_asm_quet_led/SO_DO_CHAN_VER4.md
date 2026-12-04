# Sơ đồ chân & Hướng dẫn đấu nối phần cứng — Ver 4 (AT89S52 Quét 4 LED 7 đoạn)

Áp dụng cho mã nguồn [Ver4.asm](file:///d:/Den%20giao%20thong/firmware/ver4_asm_quet_led/Ver4.asm) và tệp nạp [Ver4.hex](file:///d:/Den%20giao%20thong/hex/Ver4.hex) (tương thích 100% phần cứng với `Ver 2` và `Ver 3`).

---

## 1. Khối nguồn, xung nhịp và Reset (AT89S52 — DIP-40)

| Chân AT89S52 | Tên chân | Cách nối | Ghi chú |
| :--- | :--- | :--- | :--- |
| **40** | `VCC` | Nối nguồn **+5 V** | Ổn áp 7805 nếu chạy mạch thật |
| **20** | `GND` | Nối **GND (0 V)** | Mass chung toàn mạch |
| **31** | `EA/VPP` | Nối thẳng **+5 V** | Bắt buộc để chạy ROM nội AT89S52 |
| **18, 19** | `XTAL2`, `XTAL1` | Nối **thạch anh 12 MHz** + 2 tụ gốm **30 pF** xuống GND | 1 chu kỳ máy = 1 µs |
| **9** | `RST` | Tụ hóa **10 µF** lên +5 V, điện trở **10 kΩ** xuống GND | Có thể gắn thêm nút nhấn Reset song song tụ 10 µF |

---

## 2. Khối hiển thị 4 LED 7 đoạn Anode chung (Quét LED)

### 2.1. Bus dữ liệu 7 đoạn dùng chung (`Port 0`)
- **Bắt buộc** nối 1 thanh trở kéo lên **`RESPACK-8` giá trị 10 kΩ** (chân chung lên **+5 V**, 8 chân còn lại nối vào `P0.0 – P0.7`), vì Port 0 của 8051 là cực máng hở (*open-drain*).
- Nối song song các chân đoạn tương ứng (`a` nối chung với `a`, `b` với `b`... qua điện trở hạn dòng **220 Ω – 330 Ω** trên mỗi đường đoạn):

| Chân AT89S52 | Port | Đoạn LED 7 đoạn | Mức tích cực |
| :--- | :--- | :--- | :--- |
| **39** | `P0.0` | Đoạn **a** | Mức **0** = Sáng |
| **38** | `P0.1` | Đoạn **b** | Mức **0** = Sáng |
| **37** | `P0.2` | Đoạn **c** | Mức **0** = Sáng |
| **36** | `P0.3` | Đoạn **d** | Mức **0** = Sáng |
| **35** | `P0.4` | Đoạn **e** | Mức **0** = Sáng |
| **34** | `P0.5` | Đoạn **f** | Mức **0** = Sáng |
| **33** | `P0.6` | Đoạn **g** | Mức **0** = Sáng |
| **32** | `P0.7` | Dấu chấm **dp** | Để mức **1** (tắt) |

### 2.2. 4 chân quét chọn LED (`Port 1`) qua 4 transistor PNP (A1015 / 2N3906)
- Mỗi chân `P1.0 – P1.3` nối qua điện trở **1 kΩ – 4.7 kΩ** vào cực **B** của 1 transistor PNP (`A1015` hoặc `2N3906`).
- Cực **E** của cả 4 transistor nối lên **+5 V**.
- Cực **C** của từng transistor nối vào chân **COM (Anode chung)** của LED 7 đoạn tương ứng.
- Khi chân VĐK xuất mức **0** → PNP dẫn → cấp +5 V cho LED tương ứng sáng (mỗi LED sáng 5 ms, tần số quét 50 Hz).

| Chân AT89S52 | Port | LED 7 đoạn điều khiển | Transistor PNP |
| :--- | :--- | :--- | :--- |
| **1** | `P1.0` | **LED 1** — Hàng **Chục** Hướng A (Đông–Tây) | Q1 (A1015/2N3906) |
| **2** | `P1.1` | **LED 2** — Hàng **Đơn vị** Hướng A (Đông–Tây) | Q2 (A1015/2N3906) |
| **3** | `P1.2` | **LED 3** — Hàng **Chục** Hướng B (Bắc–Nam) | Q3 (A1015/2N3906) |
| **4** | `P1.3` | **LED 4** — Hàng **Đơn vị** Hướng B (Bắc–Nam) | Q4 (A1015/2N3906) |

*(Mẹo mô phỏng nhanh trên Proteus: dùng linh kiện `7SEG-MPX2-CA-BLUE` hoặc 4 con `7SEG-COM-ANODE` kết hợp 4 transistor `2N3906` + trở cực B `1k`.)*

---

## 3. Khối 6 đèn tín hiệu giao thông (`Port 2`)

- Tất cả 6 LED đơn mắc kiểu **tích cực mức 0 (Active-Low)**:
  - **Anode (+)** của LED → qua điện trở hạn dòng **330 Ω** → lên **+5 V**.
  - **Cathode (-)** của LED → nối trực tiếp về chân AT89S52.
- Khi chân VĐK xuất mức **0** → LED sáng; xuất mức **1** → LED tắt.

| Chân AT89S52 | Port | Đèn tín hiệu | Hướng giao thông |
| :--- | :--- | :--- | :--- |
| **23** | `P2.2` | **Đỏ A** | Hướng A (Đông–Tây) |
| **24** | `P2.3` | **Vàng A** | Hướng A (Đông–Tây) |
| **25** | `P2.4` | **Xanh A** | Hướng A (Đông–Tây) |
| **26** | `P2.5` | **Đỏ B** | Hướng B (Bắc–Nam) |
| **27** | `P2.6` | **Vàng B** | Hướng B (Bắc–Nam) |
| **28** | `P2.7` | **Xanh B** | Hướng B (Bắc–Nam) |

---

## 4. Cách nạp `Ver4.hex` chạy thử trên Proteus

1. Đặt vi điều khiển **AT89S52** (hoặc **AT89C52**) vào sơ đồ Proteus.
2. Nhấp đúp vào IC:
   - **Clock Frequency:** `12MHz`
   - **Program File:** chọn [Ver4.hex](file:///d:/Den%20giao%20thong/hex/Ver4.hex) (`D:\Den giao thong\hex\Ver4.hex`).
3. Nhấn **Play (Run Simulation)** và kiểm tra chu kỳ:
   - **Pha 1 (25s):** A Xanh (`25 → 01`), B Đỏ (`28 → 04`)
   - **Pha 2 (3s):** A Vàng (`03 → 01`), B Đỏ (`03 → 01`)
   - **Pha 3 (25s):** A Đỏ (`28 → 04`), B Xanh (`25 → 01`)
   - **Pha 4 (3s):** A Đỏ (`03 → 01`), B Vàng (`03 → 01`)
