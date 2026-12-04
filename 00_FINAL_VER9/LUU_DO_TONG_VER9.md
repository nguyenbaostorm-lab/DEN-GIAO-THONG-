# Lưu Đồ Thuật Toán Tổng Hợp (1 Sơ Đồ Duy Nhất) — Ver 9.0 (AT89S52)

Mở file này bằng **VS Code** rồi nhấn **`Ctrl + Shift + V`** để xem toàn bộ **1 lưu đồ thuật toán bự duy nhất** gộp đủ: **Chương trình chính 4 pha** + **Hàm quét LED `DISPLAY_1S`** + **Hàm tạo trễ `Timer 0`**.

```mermaid
flowchart TD
    subgraph MAIN_SG["I. CHƯƠNG TRÌNH CHÍNH (MAIN & VÒNG LẶP 4 PHA: 15s / 3s / 15s / 3s)"]
        START(["BẮT ĐẦU (START)"]) --> INIT["Khởi tạo: SP = 60H, TMOD = 01H (Timer 0 Mode 1)"]
        INIT --> CLR_IO[/"Xuất tắt hết: P0 = FFH, P1 = FFH, P2 = 00H"/]

        CLR_IO --> P1_IO[/"PHA 1 (15s): Tắt 6 đèn; Bật P2.2 (Đỏ A) + P2.7 (Xanh B)"/]
        P1_IO --> P1_SET["Gán R0 = 15, R3 = 15"]
        P1_SET --> P1_SUB[["Gọi hàm DISPLAY_1S"]]
        P1_SUB --> P1_DEC["Giảm R0 = R0 - 1, R3 = R3 - 1"]
        P1_DEC --> P1_CHK{"R3 = 0?"}
        P1_CHK -- "Sai" --> P1_SUB
        P1_CHK -- "Đúng" --> P2_IO[/"PHA 2 (3s): Tắt 6 đèn; Bật P2.3 (Vàng A) + P2.6 (Vàng B)"/]

        P2_IO --> P2_SET["Gán R0 = 3, R3 = 3"]
        P2_SET --> P2_SUB[["Gọi hàm DISPLAY_1S"]]
        P2_SUB --> P2_DEC["Giảm R0 = R0 - 1, R3 = R3 - 1"]
        P2_DEC --> P2_CHK{"R3 = 0?"}
        P2_CHK -- "Sai" --> P2_SUB
        P2_CHK -- "Đúng" --> P3_IO[/"PHA 3 (15s): Tắt 6 đèn; Bật P2.5 (Đỏ B) + P2.4 (Xanh A)"/]

        P3_IO --> P3_SET["Gán R0 = 15, R3 = 15"]
        P3_SET --> P3_SUB[["Gọi hàm DISPLAY_1S"]]
        P3_SUB --> P3_DEC["Giảm R0 = R0 - 1, R3 = R3 - 1"]
        P3_DEC --> P3_CHK{"R3 = 0?"}
        P3_CHK -- "Sai" --> P3_SUB
        P3_CHK -- "Đúng" --> P4_IO[/"PHA 4 (3s): Tắt 6 đèn; Bật P2.3 (Vàng A) + P2.6 (Vàng B)"/]

        P4_IO --> P4_SET["Gán R0 = 3, R3 = 3"]
        P4_SET --> P4_SUB[["Gọi hàm DISPLAY_1S"]]
        P4_SUB --> P4_DEC["Giảm R0 = R0 - 1, R3 = R3 - 1"]
        P4_DEC --> P4_CHK{"R3 = 0?"}
        P4_CHK -- "Sai" --> P4_SUB
        P4_CHK -- "Đúng" --> PWR{"Còn cấp nguồn?"}

        PWR -- "Đúng (LJMP LOOP_VER9)" --> P1_IO
        PWR -- "Sai (Tắt nguồn)" --> STOP(["KẾT THÚC (END)"])
    end

    subgraph DISP_SG["II. HÀM CON QUÉT LED 1 GIÂY (DISPLAY_1S — P0 & P1, 100 Hz)"]
        D_IN(["BẮT ĐẦU (DISPLAY_1S)"]) --> SPLIT["Tách số: A = R0, B = 10 -> DIV AB -> R4 = Chục, R5 = Đơn vị"]
        SPLIT --> SETUP["Gán DPTR = #MA_7DOAN, R2 = 100 (100 x 10 ms = 1s)"]
        SETUP --> F1_OFF[/"Tắt quét P2.1 = 0, P2.0 = 0; Tắt đoạn P0 = FFH, P1 = FFH"/]
        F1_OFF --> F1_DT[["Gọi DELAY_200US (Dead-Time chống lem)"]]
        F1_DT --> F1_ON[/"Tra mã R4 -> Xuất đồng thời P0, P1; Bật Chục P2.1 = 1"/]
        F1_ON --> F1_T[["Gọi DELAY_4800US (Giữ sáng 4.8 ms)"]]
        F1_T --> F2_OFF[/"Tắt quét P2.1 = 0, P2.0 = 0; Tắt đoạn P0 = FFH, P1 = FFH"/]
        F2_OFF --> F2_DT[["Gọi DELAY_200US (Dead-Time chống lem)"]]
        F2_DT --> F2_ON[/"Tra mã R5 -> Xuất đồng thời P0, P1; Bật Đơn vị P2.0 = 1"/]
        F2_ON --> F2_T[["Gọi DELAY_4800US (Giữ sáng 4.8 ms)"]]
        F2_T --> DEC_R2["Giảm R2 = R2 - 1"]
        DEC_R2 --> CHK_R2{"R2 = 0?"}
        CHK_R2 -- "Sai (Chưa đủ 100 vòng)" --> F1_OFF
        CHK_R2 -- "Đúng (Đủ 1 giây)" --> D_CLR[/"Tắt sạch P2.1, P2.0, P0 = FFH, P1 = FFH"/]
        D_CLR --> D_OUT(["TRỞ VỀ (RET)"])
    end

    subgraph TMR_SG["III. HÀM CON TẠO TRỄ TIMER 0 (12 MHz)"]
        T_IN(["BẮT ĐẦU (DELAY Timer 0)"]) --> T_LOAD["Nạp TH0, TL0 (0xFF38 = 200 us / 0xED40 = 4.8 ms)"]
        T_LOAD --> T_RUN["Xóa cờ TF0 = 0; Khởi chạy Timer 0: TR0 = 1"]
        T_RUN --> T_CHK{"TF0 = 1 (Đã tràn)?"}
        T_CHK -- "Sai (Chờ tràn)" --> T_CHK
        T_CHK -- "Đúng" --> T_STOP["Dừng Timer 0: TR0 = 0; Xóa cờ TF0 = 0"]
        T_STOP --> T_OUT(["TRỞ VỀ (RET)"])
    end

    P1_SUB -.->|Gọi hàm con| D_IN
    F1_DT -.->|Gọi Timer 0| T_IN
    F1_T -.->|Gọi Timer 0| T_IN

    style MAIN_SG fill:transparent,stroke:#60a5fa,stroke-width:1.5px,color:#e2e8f0
    style DISP_SG fill:transparent,stroke:#60a5fa,stroke-width:1.5px,color:#e2e8f0
    style TMR_SG fill:transparent,stroke:#60a5fa,stroke-width:1.5px,color:#e2e8f0
```
