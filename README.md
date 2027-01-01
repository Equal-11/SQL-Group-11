# SQL-Group-11 — Quản lý phòng gym

Báo cáo học phần **Cơ sở dữ liệu** của Nhóm 11, lớp 67CNTT1, Trường Đại học Thủy lợi.
Giảng viên hướng dẫn: Trần Hồng Diệp.

## Giới thiệu

Đề tài thiết kế cơ sở dữ liệu cho một phòng gym: quản lý hội viên, gói tập, đăng ký,
hóa đơn, thanh toán, phòng tập, huấn luyện viên và lịch tập.

Các nội dung chính của báo cáo:

- **Mô hình TT-LK:** từ mô hình ban đầu, mô hình kinh điển đến mô hình hạn chế
- **Lược đồ quan hệ:** 8 quan hệ, 7 khóa ngoại, sơ đồ lược đồ sau chuẩn hóa
- **Chuẩn hóa:** phụ thuộc hàm, phủ tối thiểu, khóa tối thiểu, đối chiếu dạng chuẩn đến BCNF, chứng minh phép tách bảo toàn thông tin và phụ thuộc hàm
- **Ràng buộc và từ điển thuộc tính:** ràng buộc toàn vẹn R1–R12, từ điển thuộc tính chi tiết ở Phụ lục B
- **Đại số quan hệ:** 8 nhóm biểu thức dùng các phép cơ bản σ, Π, ×, ∪, ∩, −
- **T-SQL:** 18 truy vấn (JOIN, GROUP BY, HAVING, subquery, UNION, INTERSECT, EXCEPT, NOT EXISTS, CASE)

## Cấu trúc thư mục

```
.
├── Bao_Cao_CSDL_Nhom11.docx   Báo cáo (file nguồn Word)
├── Bao_Cao_CSDL_Nhom11.pdf    Báo cáo (bản PDF)
├── README.md
├── assets/
│   └── schema_diagram.png     Sơ đồ lược đồ quan hệ sau chuẩn hóa
├── screenshots/               Ảnh chụp gốc 9 truy vấn từ SSMS
├── screenshots_clean/         Ảnh chụp đã cắt khoảng trắng, dùng trong báo cáo
├── sql/
│   ├── 01_schema.sql          Tạo CSDL QLPhongGym: 8 bảng, 7 khóa ngoại, ràng buộc CHECK
│   ├── 02_seed.sql            Nạp dữ liệu mẫu
│   ├── 03_queries.sql         18 truy vấn T-SQL (truy vấn 1–9: mục 5.1 – 5.9; truy vấn 10–18: mục 5.10 – 5.18)
│   └── query_results.md       Kết quả chạy 18 truy vấn trên SQL Server
└── tools/
    ├── clean_screenshots.py   Tạo ảnh chụp đã cắt từ screenshots/
    └── make_schema_diagram.py Vẽ assets/schema_diagram.png
```

## Chạy thử

Yêu cầu SQL Server 2016 trở lên (SSMS hoặc `sqlcmd`). Chạy lần lượt 3 file trong `sql/`:

```powershell
sqlcmd -S .\SQLEXPRESS -E -f 65001 -i sql\01_schema.sql
sqlcmd -S .\SQLEXPRESS -E -f 65001 -i sql\02_seed.sql
sqlcmd -S .\SQLEXPRESS -E -f 65001 -i sql\03_queries.sql -o ket_qua.txt
```

Đổi `.\SQLEXPRESS` cho đúng tên máy chủ SQL Server đang dùng (ví dụ `localhost`).
`03_queries.sql` trả về 18 bộ kết quả theo thứ tự truy vấn 1 đến 18.
Kết quả chạy ngày 2027-01-01 được lưu trong `sql/query_results.md`.

Dữ liệu mẫu dùng `GETDATE()` cho một số ngày (`DK08`–`DK10`, `HD08`–`HD10`, `TT07`, `TT08`,
`L04`–`L09`), nên kết quả các truy vấn 1, 4, 5, 8, 9, 15, 17 và 18 phụ thuộc ngày chạy.
Với dữ liệu mẫu hiện tại, truy vấn 14 và 18 trả về 0 dòng.

## Nhóm thực hiện

- **Nguyễn Hoàng Bách** — 2551060582 — Chương 1, Chương 2, script tạo CSDL
- **Vũ Trường Anh** — 2551060580 — Chương 3, Chương 4
- **Nguyễn Thế Bằng** — 2551060583 — Chương 5, Chương 6, dữ liệu mẫu, ảnh chụp kết quả, README
