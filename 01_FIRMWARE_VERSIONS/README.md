# Tổng hợp các phiên bản mã nguồn (Firmware) — Đèn giao thông ngã 4 (AT89S52)

Tất cả các phiên bản đều thiết kế cho vi điều khiển **AT89S52**, thạch anh **12 MHz** (1 chu kỳ máy = 1 µs), LED 7 đoạn **Anode chung**, transistor quét **PNP (A1015/2N3906)**, đèn giao thông **tích cực mức 0**, và đảm bảo **tuyệt đối không bao giờ hai hướng cùng sáng đèn xanh**.

## Bảng so sánh các phiên bản

| Phiên bản | Thư mục / File | Ngôn ngữ | Phương pháp quét LED | Định thời Timer 0 | Chu kỳ đèn | Tính năng |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Ver 1** | [main.asm](file:///d:/Den%20giao%20thong/firmware/ver1_asm_15s/main.asm) | Assembly 8051 | 2 port `P0` & `P1`, quét chung `P2.0`/`P2.1` | Polling `TF0` 10 ms (`0xD8F0`) | 15s Xanh – 3s Vàng – 18s Đỏ | Bám sát Mục 5.3 báo cáo (đã sửa Đỏ = 18s an toàn) |
| **Ver 2** | [main.c](file:///d:/Den%20giao%20thong/firmware/ver2_keilc_25s/main.c) | Keil C51 | 1 port `P0` chung, quét 4 LED `P1.0–P1.3` | Ngắt Timer 0 5 ms (`0xEC78`, 50 Hz) | 25s Xanh – 3s Vàng – 28s Đỏ | Chuẩn thiết kế Mục 2–5.2, đã sửa trùng chân `P2.2`/`P2.3` |
| **Ver 3** | [main.c](file:///d:/Den%20giao%20thong/firmware/ver3_keilc_advanced/main.c) | Keil C51 | 1 port `P0` chung, quét 4 LED `P1.0–P1.3` | Ngắt Timer 0 5 ms (`0xEC78`, 50 Hz) | 25s Xanh – 3s Vàng – 28s Đỏ | Giống Ver 2 + thêm 2 nút (`P3.2` Đêm nhấp nháy Vàng, `P3.3` Đỏ 2 hướng) |
| **Ver 4** | [Ver4.asm](file:///d:/Den%20giao%20thong/firmware/ver4_asm_quet_led/Ver4.asm) | Assembly 8051 | 1 port `P0` chung, quét 4 LED `P1.0–P1.3` | Polling `TF0` 5 ms (`0xEC78`, 50 Hz) | 25s Xanh – 3s Vàng – 28s Đỏ | Bản ASM quét 4 LED chuẩn, đã biên dịch sẵn [Ver4.hex](file:///d:/Den%20giao%20thong/hex/Ver4.hex) |

## Thư mục tệp HEX nạp mạch / Proteus

- [hex/Ver4.hex](file:///d:/Den%20giao%20thong/hex/Ver4.hex) — Tệp Intel HEX (242 byte) biên dịch trực tiếp từ `Ver4.asm`, sẵn sàng nạp vào AT89S52 trong Proteus hoặc mạch thật.
- Xem hướng dẫn đấu nối chi tiết tại [SO_DO_CHAN_VER4.md](file:///d:/Den%20giao%20thong/firmware/ver4_asm_quet_led/SO_DO_CHAN_VER4.md).
