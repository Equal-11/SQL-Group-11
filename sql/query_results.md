# Kết quả chạy 18 truy vấn T-SQL

## Môi trường chạy

- SQL Server Express tại `.\SQLEXPRESS`, xác thực Windows (`-E`), cơ sở dữ liệu `QLPhongGym`.
- `sqlcmd` phiên bản 16.0.1000.6, mã hóa đầu vào UTF-8 (`-f 65001`), định dạng đầu ra `-W -s "|"`.
- Ngày chạy: 2027-01-01, nên `GETDATE()` trả về 2027-01-01.
- Thứ tự chạy: `sql/01_schema.sql`, `sql/02_seed.sql`, `sql/03_queries.sql`.

Dữ liệu mẫu trong `02_seed.sql` dùng `GETDATE()` cho một số ngày:
`DK08` đến `DK10`, `HD08` đến `HD10`, `TT07`, `TT08` và `L04` đến `L09`.
Kết quả các truy vấn 1, 4, 5, 8, 9, 17, 18 phụ thuộc ngày chạy. Các truy vấn còn lại
chỉ dùng dữ liệu có ngày cố định nên kết quả giữ nguyên khi chạy lại.

## Truy vấn 1: Đăng ký gói tập còn hiệu lực hôm nay

```sql
SELECT hv.MaHV, hv.HoTen, g.TenGoi, dk.NgayKetThuc
FROM HoiVien AS hv
INNER JOIN DangKyGoiTap AS dk ON hv.MaHV = dk.MaHV
INNER JOIN GoiTap AS g ON dk.MaGoi = g.MaGoi
WHERE CAST(GETDATE() AS date) BETWEEN dk.NgayBatDau AND dk.NgayKetThuc
ORDER BY dk.NgayKetThuc;
```

| MaHV | HoTen | TenGoi | NgayKetThuc |
|---|---|---|---|
| HV02 | Trần Thị Bình | Gói 1 tháng | 2027-01-27 |
| HV01 | Nguyễn Văn An | Gói 12 tháng | 2027-12-17 |

## Truy vấn 2: Hóa đơn chưa thanh toán đủ

```sql
SELECT hd.MaHD, hv.HoTen, hd.TongTien,
       COALESCE(SUM(tt.SoTien), 0) AS DaTra
FROM HoaDon AS hd
INNER JOIN DangKyGoiTap AS dk ON hd.MaDK = dk.MaDK
INNER JOIN HoiVien AS hv ON dk.MaHV = hv.MaHV
LEFT JOIN ThanhToan AS tt ON hd.MaHD = tt.MaHD
GROUP BY hd.MaHD, hv.HoTen, hd.TongTien
HAVING COALESCE(SUM(tt.SoTien), 0) < hd.TongTien;
```

| MaHD | HoTen | TongTien | DaTra |
|---|---|---|---|
| HD03 | Trần Thị Bình | 1500000 | 1000000 |
| HD05 | Lê Minh Châu | 800000 | 0 |
| HD06 | Hoàng Văn Em | 300000 | 100000 |
| HD07 | Phạm Thị Dung | 800000 | 0 |
| HD08 | Nguyễn Văn An | 2700000 | 1000000 |
| HD10 | Phạm Thị Dung | 1500000 | 0 |

## Truy vấn 3: Tổng tiền đã trả của từng hội viên

```sql
SELECT hv.MaHV, hv.HoTen,
       COALESCE(SUM(tt.SoTien), 0) AS TongDaTra
FROM HoiVien AS hv
LEFT JOIN DangKyGoiTap AS dk ON hv.MaHV = dk.MaHV
LEFT JOIN HoaDon AS hd ON dk.MaDK = hd.MaDK
LEFT JOIN ThanhToan AS tt ON hd.MaHD = tt.MaHD
GROUP BY hv.MaHV, hv.HoTen
ORDER BY TongDaTra DESC;
```

| MaHV | HoTen | TongDaTra |
|---|---|---|
| HV01 | Nguyễn Văn An | 2100000 |
| HV02 | Trần Thị Bình | 1300000 |
| HV03 | Lê Minh Châu | 300000 |
| HV05 | Hoàng Văn Em | 100000 |
| HV06 | Đỗ Thị Phương | 0 |
| HV04 | Phạm Thị Dung | 0 |

## Truy vấn 4: Lịch tập kèm huấn luyện viên, phòng và hội viên

```sql
SELECT h.HoTen AS HuanLuyenVien, l.NgayTap, l.GioBatDau,
       p.TenPhong, hv.HoTen AS HoiVien
FROM LichTap AS l
INNER JOIN HuanLuyenVien AS h ON l.MaHLV = h.MaHLV
INNER JOIN PhongTap AS p ON l.MaPhong = p.MaPhong
INNER JOIN HoiVien AS hv ON l.MaHV = hv.MaHV
ORDER BY h.HoTen, l.NgayTap, l.GioBatDau;
```

| HuanLuyenVien | NgayTap | GioBatDau | TenPhong | HoiVien |
|---|---|---|---|---|
| Lê Thu Hà | 2026-12-01 | 17:00:00 | Phòng tạ tự do | Lê Minh Châu |
| Lê Thu Hà | 2026-12-30 | 19:00:00 | Phòng Cardio | Lê Minh Châu |
| Lê Thu Hà | 2027-01-02 | 17:00:00 | Phòng tạ tự do | Hoàng Văn Em |
| Nguyễn Quốc Huy | 2026-12-01 | 18:00:00 | Phòng tạ tự do | Nguyễn Văn An |
| Nguyễn Quốc Huy | 2026-12-30 | 18:00:00 | Phòng tạ tự do | Nguyễn Văn An |
| Nguyễn Quốc Huy | 2026-12-31 | 18:30:00 | Phòng Cardio | Trần Thị Bình |
| Trần Mạnh Cường | 2026-12-02 | 07:00:00 | Phòng Yoga | Trần Thị Bình |
| Trần Mạnh Cường | 2027-01-02 | 08:00:00 | Phòng Yoga | Phạm Thị Dung |
| Trần Mạnh Cường | 2027-01-03 | 07:00:00 | Phòng Yoga | Nguyễn Văn An |

## Truy vấn 5: Số lịch tập theo phòng và ngày

```sql
SELECT p.MaPhong, p.TenPhong, l.NgayTap, COUNT(*) AS SoLichTap
FROM PhongTap AS p
INNER JOIN LichTap AS l ON p.MaPhong = l.MaPhong
GROUP BY p.MaPhong, p.TenPhong, l.NgayTap
ORDER BY l.NgayTap, p.MaPhong;
```

| MaPhong | TenPhong | NgayTap | SoLichTap |
|---|---|---|---|
| P02 | Phòng tạ tự do | 2026-12-01 | 2 |
| P03 | Phòng Yoga | 2026-12-02 | 1 |
| P01 | Phòng Cardio | 2026-12-30 | 1 |
| P02 | Phòng tạ tự do | 2026-12-30 | 1 |
| P01 | Phòng Cardio | 2026-12-31 | 1 |
| P02 | Phòng tạ tự do | 2027-01-02 | 1 |
| P03 | Phòng Yoga | 2027-01-02 | 1 |
| P03 | Phòng Yoga | 2027-01-03 | 1 |

## Truy vấn 6: Số hội viên đăng ký từng gói tập

```sql
SELECT g.MaGoi, g.TenGoi, COUNT(DISTINCT dk.MaHV) AS SoHoiVien
FROM GoiTap AS g
LEFT JOIN DangKyGoiTap AS dk ON g.MaGoi = dk.MaGoi
GROUP BY g.MaGoi, g.TenGoi
ORDER BY SoHoiVien DESC;
```

| MaGoi | TenGoi | SoHoiVien |
|---|---|---|
| G01 | Gói 1 tháng | 4 |
| G02 | Gói 3 tháng | 3 |
| G03 | Gói 6 tháng | 2 |
| G04 | Gói 12 tháng | 1 |
| G05 | Gói VIP 1 tháng | 0 |

## Truy vấn 7: Hội viên chưa đăng ký gói tập nào

```sql
SELECT MaHV, HoTen
FROM HoiVien
WHERE MaHV NOT IN (SELECT MaHV FROM DangKyGoiTap);
```

| MaHV | HoTen |
|---|---|
| HV06 | Đỗ Thị Phương |

## Truy vấn 8: Thống kê hóa đơn lập trong năm 2026

```sql
SELECT COUNT(*) AS SoHoaDon, SUM(TongTien) AS TongGiaTri,
       AVG(TongTien) AS TrungBinh, MAX(TongTien) AS LonNhat,
       MIN(TongTien) AS NhoNhat
FROM HoaDon
WHERE NgayLap >= '20260101' AND NgayLap < '20270101';
```

| SoHoaDon | TongGiaTri | TrungBinh | LonNhat | NhoNhat |
|---|---|---|---|---|
| 8 | 7000000 | 875000.000000 | 2700000 | 300000 |

## Truy vấn 9: Hội viên đăng ký từ 2 gói trở lên từ năm 2026

```sql
SELECT MaHV, COUNT(*) AS SoLanDangKy
FROM DangKyGoiTap
WHERE NgayBatDau >= '20260101'
GROUP BY MaHV
HAVING COUNT(*) >= 2;
```

| MaHV | SoLanDangKy |
|---|---|
| HV01 | 3 |
| HV02 | 2 |
| HV03 | 2 |
| HV04 | 2 |

## Truy vấn 10: Hội viên đăng ký G01 hoặc có lịch tập với HLV01 (UNION)

```sql
SELECT hv.MaHV, hv.HoTen
FROM HoiVien AS hv
INNER JOIN DangKyGoiTap AS dk ON hv.MaHV = dk.MaHV
WHERE dk.MaGoi = 'G01'
UNION
SELECT hv.MaHV, hv.HoTen
FROM HoiVien AS hv
INNER JOIN LichTap AS l ON hv.MaHV = l.MaHV
WHERE l.MaHLV = 'HLV01'
ORDER BY MaHV;
```

| MaHV | HoTen |
|---|---|
| HV01 | Nguyễn Văn An |
| HV02 | Trần Thị Bình |
| HV03 | Lê Minh Châu |
| HV05 | Hoàng Văn Em |

## Truy vấn 11: Hội viên đăng ký G01 và có lịch tập với HLV01 (INTERSECT)

```sql
SELECT hv.MaHV, hv.HoTen
FROM HoiVien AS hv
INNER JOIN DangKyGoiTap AS dk ON hv.MaHV = dk.MaHV
WHERE dk.MaGoi = 'G01'
INTERSECT
SELECT hv.MaHV, hv.HoTen
FROM HoiVien AS hv
INNER JOIN LichTap AS l ON hv.MaHV = l.MaHV
WHERE l.MaHLV = 'HLV01'
ORDER BY MaHV;
```

| MaHV | HoTen |
|---|---|
| HV01 | Nguyễn Văn An |
| HV02 | Trần Thị Bình |

## Truy vấn 12: Hội viên đăng ký G01 nhưng không có lịch tập với HLV01 (EXCEPT)

```sql
SELECT hv.MaHV, hv.HoTen
FROM HoiVien AS hv
INNER JOIN DangKyGoiTap AS dk ON hv.MaHV = dk.MaHV
WHERE dk.MaGoi = 'G01'
EXCEPT
SELECT hv.MaHV, hv.HoTen
FROM HoiVien AS hv
INNER JOIN LichTap AS l ON hv.MaHV = l.MaHV
WHERE l.MaHLV = 'HLV01'
ORDER BY MaHV;
```

| MaHV | HoTen |
|---|---|
| HV03 | Lê Minh Châu |
| HV05 | Hoàng Văn Em |

## Truy vấn 13: Phòng tập chưa có lịch tập nào (NOT EXISTS)

```sql
SELECT p.MaPhong, p.TenPhong
FROM PhongTap AS p
WHERE NOT EXISTS (
    SELECT 1
    FROM LichTap AS l
    WHERE l.MaPhong = p.MaPhong
)
ORDER BY p.MaPhong;
```

| MaPhong | TenPhong |
|---|---|
| P04 | Phòng chức năng |

## Truy vấn 14: Hội viên đăng ký tất cả các gói tập hiện có

```sql
SELECT hv.MaHV, hv.HoTen
FROM HoiVien AS hv
WHERE NOT EXISTS (
    SELECT 1
    FROM GoiTap AS g
    WHERE NOT EXISTS (
        SELECT 1
        FROM DangKyGoiTap AS dk
        WHERE dk.MaHV = hv.MaHV AND dk.MaGoi = g.MaGoi
    )
)
ORDER BY hv.MaHV;
```

Kết quả rỗng (0 dòng). Dữ liệu mẫu có 5 gói và không hội viên nào đăng ký đủ cả 5 gói.

## Truy vấn 15: Hóa đơn có tổng tiền lớn hơn trung bình toàn bộ hóa đơn

```sql
SELECT MaHD, MaDK, NgayLap, TongTien
FROM HoaDon
WHERE TongTien > (SELECT AVG(TongTien) FROM HoaDon)
ORDER BY TongTien DESC, MaHD;
```

| MaHD | MaDK | NgayLap | TongTien |
|---|---|---|---|
| HD08 | DK08 | 2026-12-17 | 2700000 |
| HD03 | DK03 | 2026-02-01 | 1500000 |
| HD10 | DK10 | 2027-01-06 | 1500000 |

## Truy vấn 16: Xếp loại hội viên theo tổng tiền đã thanh toán

```sql
SELECT hv.MaHV, hv.HoTen,
       COALESCE(SUM(tt.SoTien), 0) AS TongDaTra,
       CASE
           WHEN COALESCE(SUM(tt.SoTien), 0) >= 2000000 THEN N'Kim cương'
           WHEN COALESCE(SUM(tt.SoTien), 0) >= 500000  THEN N'Vàng'
           ELSE N'Bạc'
       END AS XepLoai
FROM HoiVien AS hv
LEFT JOIN DangKyGoiTap AS dk ON hv.MaHV = dk.MaHV
LEFT JOIN HoaDon AS hd ON dk.MaDK = hd.MaDK
LEFT JOIN ThanhToan AS tt ON hd.MaHD = tt.MaHD
GROUP BY hv.MaHV, hv.HoTen
ORDER BY TongDaTra DESC, hv.MaHV;
```

| MaHV | HoTen | TongDaTra | XepLoai |
|---|---|---|---|
| HV01 | Nguyễn Văn An | 2100000 | Kim cương |
| HV02 | Trần Thị Bình | 1300000 | Vàng |
| HV03 | Lê Minh Châu | 300000 | Bạc |
| HV05 | Hoàng Văn Em | 100000 | Bạc |
| HV04 | Phạm Thị Dung | 0 | Bạc |
| HV06 | Đỗ Thị Phương | 0 | Bạc |

## Truy vấn 17: Doanh thu theo tháng trong năm 2026

```sql
SELECT MONTH(NgayThanhToan) AS Thang,
       SUM(SoTien) AS TongThu
FROM ThanhToan
WHERE NgayThanhToan >= '20260101' AND NgayThanhToan < '20270101'
GROUP BY MONTH(NgayThanhToan)
ORDER BY Thang;
```

| Thang | TongThu |
|---|---|
| 1 | 800000 |
| 2 | 600000 |
| 3 | 700000 |
| 5 | 100000 |
| 6 | 300000 |
| 12 | 1300000 |

## Truy vấn 18: Kiểm tra trùng lịch của huấn luyện viên

```sql
SELECT MaHLV, NgayTap, GioBatDau, COUNT(*) AS SoLichTrung
FROM LichTap
GROUP BY MaHLV, NgayTap, GioBatDau
HAVING COUNT(*) > 1
ORDER BY MaHLV, NgayTap, GioBatDau;
```

Kết quả rỗng (0 dòng). Trong dữ liệu mẫu tại ngày chạy 2027-01-01, không huấn luyện viên nào có hai lịch tập trùng ngày và giờ bắt đầu.
