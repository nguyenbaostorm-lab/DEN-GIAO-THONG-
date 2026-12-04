# Gói Nộp Đồ Án FINAL — Đèn Giao Thông Ngã 4 (Ver 9.0 — AT89S52)

Thư mục này tập hợp đầy đủ toàn bộ tệp **phiên bản chính thức (FINAL — Ver 9.0)** để nạp mạch, chạy mô phỏng Proteus, thuyết trình và làm báo cáo:

| Tệp | Mô tả |
| :--- | :--- |
| [Ver9.0.asm](file:///d:/Den%20giao%20thong/00_FINAL_VER9/Ver9.0.asm) | Mã nguồn Assembly 8051 chuẩn Final (AT89S52 @ 12 MHz, quét đồng thời `P0` & `P1`, chung `P2.0/P2.1`, 6 đèn `P2.2–P2.7`, Dead-Time `200 µs`) |
| [Ver9.0.hex](file:///d:/Den%20giao%20thong/00_FINAL_VER9/Ver9.0.hex) | File Intel HEX (`222 byte`) đã biên dịch & kiểm chứng, sẵn sàng nạp AT89S52 / Proteus |
| [NAP_CODE_FINAL.bat](file:///d:/Den%20giao%20thong/00_FINAL_VER9/NAP_CODE_FINAL.bat) | File nạp nhanh 1-click cho `Ver9.0.hex` (tự mở ProgISP 1.72 & copy sẵn đường dẫn HEX, hoặc tự nạp qua USBasp) |
| [THUAT_TOAN_VER9.md](file:///d:/Den%20giao%20thong/00_FINAL_VER9/THUAT_TOAN_VER9.md) | Tài liệu giải thích chi tiết thuật toán, sơ đồ chân, công thức Timer 0, bảng mã 7 đoạn & câu hỏi vấn đáp |
| [LUU_DO_TONG_VER9.md](file:///d:/Den%20giao%20thong/00_FINAL_VER9/LUU_DO_TONG_VER9.md) | 1 lưu đồ Mermaid tổng hợp duy nhất (mở bằng VS Code → nhấn `Ctrl + Shift + V`) |
| [LUU_DO_TONG_HOP_VER9.png](file:///d:/Den%20giao%20thong/00_FINAL_VER9/LUU_DO_TONG_HOP_VER9.png) | Ảnh lưu đồ tổng hợp 1 trang độ nét cao (chèn thẳng vào Word / PowerPoint) |
| [luu_do_chinh_ver9.png](file:///d:/Den%20giao%20thong/00_FINAL_VER9/luu_do_chinh_ver9.png) | Ảnh lưu đồ chương trình chính 4 pha tách riêng |
| [luu_do_quet_led_ver9.png](file:///d:/Den%20giao%20thong/00_FINAL_VER9/luu_do_quet_led_ver9.png) | Ảnh lưu đồ hàm quét LED `DISPLAY_1S` & `Timer 0` tách riêng |
