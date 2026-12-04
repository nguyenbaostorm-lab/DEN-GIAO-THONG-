# Hướng dẫn & Ngữ cảnh Dự án (Project Context for AI)

Tệp này giúp AI (Antigravity / coding agents) tự động đọc hiểu ngay dự án đang làm gì mỗi khi mở workspace.

## 1. Tổng quan dự án

- **Đề tài:** Đèn giao thông ngã 4 (điều khiển bằng vi điều khiển AT89S52, lập trình trên Keil C / 8051).
- **Học phần:** Ngôn ngữ lập trình cho Tự động hóa — Khoa Điện – Điện tử, Trường Đại học Duy Tân.
- **Nhóm thực hiện:** Nhóm 1 (Đà Nẵng, 12/2026) — GVHD: TS. Lê Phượng Quyên.
- **Cấu trúc thư mục & mã nguồn hiện có trong workspace:**
  - `00_FINAL_VER9/` — **Gói nộp FINAL chính thức (Ver 9.0):** `Ver9.0.asm`, `Ver9.0.hex`, `NAP_CODE_FINAL.bat`, `THUAT_TOAN_VER9.md`, `LUU_DO_TONG_VER9.md`, ảnh lưu đồ PNG (`LUU_DO_TONG_HOP_VER9.png`, `luu_do_chinh_ver9.png`, `luu_do_quet_led_ver9.png`).
  - `01_FIRMWARE_VERSIONS/` — Các phiên bản phát triển từ `01_ver1_asm_15s/` đến `09_ver9_nga4_p0_p1/`.
  - `02_CODE_TEST_PHAN_CUNG/` — 8 thư mục code test phần cứng đánh số `01` → `08` (test số 0, đếm 0→9, chạy 1→0, quét 2 số 19/78/00→99, nhấp nháy 6 đèn, test từng cặp Đỏ/Vàng/Xanh).
  - `03_HEX_NAP_MACH/` — Toàn bộ tệp Intel HEX đã biên dịch & kiểm chứng sẵn sàng nạp AT89S52 / Proteus.
  - `04_TOOLS_NAP_CODE/` — Tệp cấu hình `at89s52_avrdude.conf` hỗ trợ nạp AT89S52.
  - `napcode.bat` — Menu nạp nhanh tổng hợp cho toàn bộ các phiên bản `.hex`.
  - `Bao_cao_do_an_den_giao_thong_ngA_4.docx` — Báo cáo đồ án môn học *(chưa chép vào workspace)*.

## 2. Kiến trúc hệ thống (theo báo cáo)

### Phần cứng
- **Vi điều khiển:** AT89S52 (họ 8051), thạch anh 12 MHz (chu kỳ máy 1 µs) + 2 tụ 30 pF, mạch reset (tụ 10 µF + trở 10 kΩ), `EA` (chân 31) nối VCC, nguồn 5 V.
- **Hiển thị:** 4 LED 7 đoạn anode chung quét bằng 4 transistor PNP (A1015/2N3906); Port 0 (`P0.0–P0.7`) xuất mã 7 đoạn `a–g, dp` (có thanh trở kéo lên 10 kΩ).
- **Đèn tín hiệu:** 2 bộ LED Đỏ / Vàng / Xanh cho hướng A (Đông–Tây) và hướng B (Bắc–Nam), trở hạn dòng 330 Ω, nối kiểu anode lên +5 V / cathode về chân VĐK (tích cực mức 0 theo mục 4.3).

### Các điểm cần lưu ý / chênh lệch trong báo cáo hiện tại
Khi hỗ trợ người dùng viết code Keil C, sửa Assembly hoặc vẽ mạch Proteus, **luôn kiểm tra và cảnh báo** 3 điểm chưa khớp giữa phần thiết kế lý thuyết và phần code mẫu trong `Bao_cao_do_an_den_giao_thong_ngA_4.docx`:
1. **Trùng chân ở bảng phân bố chân (Mục 4.3):** Bảng ghi `P2.2 / P2.3 / P2.4` cho Đỏ/Vàng/Xanh hướng A, nhưng phía dưới lại ghi `P2.2 / P2.3` cho chọn LED chục/đơn vị hướng B. Cần chốt lại chân quét LED hướng B (hoặc dùng chung `P2.0/P2.1` với 2 port dữ liệu `P0` và `P1` như code mục 5.3).
2. **Ngôn ngữ & thuật toán (Mục 2–5.2 vs Mục 5.3):** Phần tóm tắt và mục 3.2, 5.1–5.2 mô tả **Keil C** dùng **ngắt Timer 0 chu kỳ 5 ms** (`0xEC78`, 200 ngắt = 1 s), máy trạng thái 4 pha **25s Xanh – 3s Vàng – 28s Đỏ**. Tuy nhiên Mục 5.3 lại đang chứa mã **Assembly 8051** (`ORG 00H`), polling `TF0` tạo trễ 10 ms (`0xD8F0`), lặp 50 lần (`2 × 10 ms × 50 = 1 s`), đếm **15s / 3s / 15s** với 3 đoạn và xuất đồng thời ra `P0` & `P1`.
3. **Chưa có tệp build/mô phỏng:** Workspace hiện mới có file báo cáo `.docx`, chưa có mã nguồn tách riêng để biên dịch `.hex` hay sơ đồ Proteus.

## 3. Quy tắc làm việc cho AI trong dự án này

- **Đọc lại dự án trước khi trả lời sâu:** Khi người dùng hỏi về trạng thái dự án, nội dung báo cáo, hoặc thêm tính năng mới, hãy kích hoạt skill `project-reader` (hoặc chạy script PowerShell `.agents/skills/project-reader/scripts/read_docx.ps1`) để đọc chính xác nội dung các tệp trong workspace — lưu ý máy có thể không có `python` trong PATH nên ưu tiên PowerShell.
- **Bảo đảm an toàn phần cứng/logic 8051:** Không bao giờ để hai hướng giao thông cùng sáng đèn xanh; kiểm tra kỹ mức tích cực (common anode / active-low LED) và giá trị nạp Timer ứng với thạch anh 12 MHz.
- **Ngôn ngữ giao tiếp:** Trả lời bằng tiếng Việt rõ ràng, ngắn gọn, chỉ nêu thông tin thực sự đọc được từ tệp trong dự án.
