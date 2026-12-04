---
name: project-reader
description: >-
  Use this skill whenever the user asks what the project is doing, asks to
  inspect or summarize the project report (.docx), or before making changes to
  the AT89S52 traffic light firmware, pinout, or documentation.
---

# Project Reader (Đồ án Đèn Giao Thông Ngã 4 - AT89S52)

Skill này giúp AI đọc toàn bộ ngữ cảnh hiện tại của dự án (bao gồm cả tệp Word `.docx`, mã nguồn `.c`/`.asm`/`.h` nếu có, và sơ đồ mạch) để hiểu dự án đang làm gì và phát hiện các điểm chưa nhất quán.

## Quy trình đọc hiểu dự án

1. **Kiểm tra cấu trúc thư mục hiện tại** bằng PowerShell:
   ```powershell
   Get-ChildItem -Force -Recurse
   ```
2. **Đọc nội dung báo cáo `.docx`** (không phụ thuộc `python`, dùng script đi kèm):
   ```powershell
   powershell -ExecutionPolicy Bypass -File ".agents/skills/project-reader/scripts/read_docx.ps1" -Path "Bao_cao_do_an_den_giao_thong_ngA_4.docx"
   ```
3. **Nếu có mã nguồn mới** (`.c`, `.h`, `.asm`, `.uvproj`, `.pdsprj`), đọc trực tiếp các tệp mã nguồn và đối chiếu với:
   - Tần số thạch anh (mặc định 12 MHz -> 1 chu kỳ máy = 1 µs).
   - Bảng phân bố chân (`P0`, `P1`, `P2`, `P3`).
   - Cấu hình Timer 0 (ngắt 5 ms `0xEC78` vs polling 10 ms `0xD8F0`).
   - Thời gian các pha đèn (25s/3s/28s vs 15s/3s/15s) và điều kiện không cùng xanh.
4. **Tóm tắt rõ ràng cho người dùng:**
   - Dự án đang ở giai đoạn nào (mới có báo cáo / đã có code / đã có mô phỏng).
   - Kiến trúc phần cứng & phần mềm hiện tại.
   - Các lỗi tiềm ẩn hoặc điểm cần bổ sung tiếp theo.
