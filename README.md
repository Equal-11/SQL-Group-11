# SQL-Group-11 — Quản lý phòng gym

Báo cáo học phần **Cơ sở dữ liệu** của Nhóm 11, lớp 67CNTT1, Trường Đại học Thủy lợi.
Giảng viên hướng dẫn: Trần Hồng Diệp.

## Giới thiệu

Đề tài thiết kế cơ sở dữ liệu cho một phòng gym: quản lý hội viên, gói tập, đăng ký,
hóa đơn, thanh toán, phòng tập, huấn luyện viên và lịch tập.

Các nội dung chính của báo cáo:

- **Mô hình TT-LK:** từ mô hình ban đầu, mô hình kinh điển đến mô hình hạn chế
- **Lược đồ quan hệ:** 8 quan hệ, 7 khóa ngoại
- **Chuẩn hóa:** phụ thuộc hàm, tìm khóa, kiểm tra dạng chuẩn đến BCNF
- **Đại số quan hệ:** biểu thức cho các yêu cầu tra cứu
- **T-SQL:** 9 truy vấn (JOIN, GROUP BY, HAVING, subquery)

## Cấu trúc thư mục

```
.
├── Bao_Cao_CSDL_Nhom11.docx   Báo cáo (file nguồn Word)
├── Bao_Cao_CSDL_Nhom11.pdf    Báo cáo (bản PDF)
├── README.md
├── screenshots/               Ảnh chụp kết quả 9 truy vấn từ SSMS
├── sql/
│   ├── 01_schema.sql          Tạo CSDL QLPhongGym: 8 bảng, 7 khóa ngoại, ràng buộc CHECK
│   ├── 02_seed.sql            Nạp dữ liệu mẫu
│   └── 03_queries.sql         9 truy vấn T-SQL (mục 5.1 – 5.9 trong báo cáo)
```

## Chạy thử

Yêu cầu SQL Server 2016 trở lên (SSMS hoặc `sqlcmd`). Chạy lần lượt 3 file trong `sql/`:

```powershell
sqlcmd -S .\SQLEXPRESS -E -f 65001 -i sql\01_schema.sql
sqlcmd -S .\SQLEXPRESS -E -f 65001 -i sql\02_seed.sql
sqlcmd -S .\SQLEXPRESS -E -f 65001 -i sql\03_queries.sql -o ket_qua.txt
```

Đổi `.\SQLEXPRESS` cho đúng tên máy chủ SQL Server đang dùng (ví dụ `localhost`).
Một số ngày trong dữ liệu mẫu tính tương đối theo ngày chạy (`GETDATE()`), nên kết quả
truy vấn 1, 2 và 8 có thể thay đổi nếu chạy vào ngày khác.

## Nhóm thực hiện

- **Nguyễn Hoàng Bách** — 2551060582 — Chương 1, Chương 2, script tạo CSDL
- **Vũ Trường Anh** — 2551060580 — Chương 3, Chương 4
- **Nguyễn Thế Bằng** — 2551060583 — Chương 5, Chương 6, dữ liệu mẫu, ảnh chụp kết quả, README
