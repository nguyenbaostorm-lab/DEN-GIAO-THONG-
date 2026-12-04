# Đèn Giao Thông Ngã 4 — Vi Điều Khiển AT89S52 (8051)

Đồ án môn học **Ngôn ngữ lập trình cho Tự động hóa** (Khoa Điện – Điện tử, Trường Đại học Duy Tân — Nhóm 1).

## Gói Nộp Chính Thức (FINAL — Ver 9.0)

Toàn bộ mã nguồn, file `.hex` nạp mạch, tài liệu thuật toán và lưu đồ chuẩn ISO nằm trong thư mục **[`00_FINAL_VER9/`](./00_FINAL_VER9/)**:

- **Mã nguồn Assembly 8051:** [`00_FINAL_VER9/Ver9.0.asm`](./00_FINAL_VER9/Ver9.0.asm)
- **File nạp AT89S52 / Proteus:** [`00_FINAL_VER9/Ver9.0.hex`](./00_FINAL_VER9/Ver9.0.hex) (`222 byte`)
- **Nạp nhanh 1-click:** [`00_FINAL_VER9/NAP_CODE_FINAL.bat`](./00_FINAL_VER9/NAP_CODE_FINAL.bat)
- **Giải thích thuật toán & sơ đồ chân:** [`00_FINAL_VER9/THUAT_TOAN_VER9.md`](./00_FINAL_VER9/THUAT_TOAN_VER9.md)
- **Lưu đồ Mermaid tổng hợp:** [`00_FINAL_VER9/LUU_DO_TONG_VER9.md`](./00_FINAL_VER9/LUU_DO_TONG_VER9.md)

![Lưu đồ thuật toán tổng hợp Ver 9.0](./00_FINAL_VER9/LUU_DO_TONG_HOP_VER9.png)

---

## Cấu trúc thư mục dự án

| Thư mục / Tệp | Mô tả |
| :--- | :--- |
| [`00_FINAL_VER9/`](./00_FINAL_VER9/) | **Bản FINAL chính thức (Ver 9.0)** — đầy đủ code, `.hex`, lưu đồ PNG/Mermaid, thuật toán & script nạp |
| [`01_FIRMWARE_VERSIONS/`](./01_FIRMWARE_VERSIONS/) | Các phiên bản phát triển từ `Ver 1` → `Ver 9.0` (Assembly 8051 & Keil C51) |
| [`02_CODE_TEST_PHAN_CUNG/`](./02_CODE_TEST_PHAN_CUNG/) | 8 bộ code test phần cứng theo trình tự (`01` → `08`: test số 0, đếm 0→9, quét 2 số, nhấp nháy 6 đèn, test từng cặp màu) |
| [`03_HEX_NAP_MACH/`](./03_HEX_NAP_MACH/) | Toàn bộ file Intel HEX đã biên dịch & kiểm chứng |
| [`04_TOOLS_NAP_CODE/`](./04_TOOLS_NAP_CODE/) | File cấu hình `at89s52_avrdude.conf` hỗ trợ nạp AT89S52 |
| [`napcode.bat`](./napcode.bat) | Menu nạp nhanh tổng hợp cho mọi phiên bản `.hex` (hỗ trợ ProgISP 1.72 & USBasp) |
