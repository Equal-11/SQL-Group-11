USE QLPhongGym;
GO

-- Truy vấn 1: Các đăng ký gói tập còn hiệu lực hôm nay
SELECT hv.MaHV, hv.HoTen, g.TenGoi, dk.NgayKetThuc
FROM HoiVien AS hv
INNER JOIN DangKyGoiTap AS dk ON hv.MaHV = dk.MaHV
INNER JOIN GoiTap AS g ON dk.MaGoi = g.MaGoi
WHERE CAST(GETDATE() AS date) BETWEEN dk.NgayBatDau AND dk.NgayKetThuc
ORDER BY dk.NgayKetThuc;
GO

-- Truy vấn 2: Hóa đơn chưa thanh toán đủ
SELECT hd.MaHD, hv.HoTen, hd.TongTien,
       COALESCE(SUM(tt.SoTien), 0) AS DaTra
FROM HoaDon AS hd
INNER JOIN DangKyGoiTap AS dk ON hd.MaDK = dk.MaDK
INNER JOIN HoiVien AS hv ON dk.MaHV = hv.MaHV
LEFT JOIN ThanhToan AS tt ON hd.MaHD = tt.MaHD
GROUP BY hd.MaHD, hv.HoTen, hd.TongTien
HAVING COALESCE(SUM(tt.SoTien), 0) < hd.TongTien;
GO

-- Truy vấn 3: Tổng số tiền đã trả của từng hội viên
SELECT hv.MaHV, hv.HoTen,
       COALESCE(SUM(tt.SoTien), 0) AS TongDaTra
FROM HoiVien AS hv
LEFT JOIN DangKyGoiTap AS dk ON hv.MaHV = dk.MaHV
LEFT JOIN HoaDon AS hd ON dk.MaDK = hd.MaDK
LEFT JOIN ThanhToan AS tt ON hd.MaHD = tt.MaHD
GROUP BY hv.MaHV, hv.HoTen
ORDER BY TongDaTra DESC;
GO

-- Truy vấn 4: Danh sách lịch tập kèm huấn luyện viên, phòng và hội viên
SELECT h.HoTen AS HuanLuyenVien, l.NgayTap, l.GioBatDau,
       p.TenPhong, hv.HoTen AS HoiVien
FROM LichTap AS l
INNER JOIN HuanLuyenVien AS h ON l.MaHLV = h.MaHLV
INNER JOIN PhongTap AS p ON l.MaPhong = p.MaPhong
INNER JOIN HoiVien AS hv ON l.MaHV = hv.MaHV
ORDER BY h.HoTen, l.NgayTap, l.GioBatDau;
GO

-- Truy vấn 5: Số lịch tập theo từng phòng và ngày
SELECT p.MaPhong, p.TenPhong, l.NgayTap, COUNT(*) AS SoLichTap
FROM PhongTap AS p
INNER JOIN LichTap AS l ON p.MaPhong = l.MaPhong
GROUP BY p.MaPhong, p.TenPhong, l.NgayTap
ORDER BY l.NgayTap, p.MaPhong;
GO

-- Truy vấn 6: Số hội viên đăng ký từng gói tập
SELECT g.MaGoi, g.TenGoi, COUNT(DISTINCT dk.MaHV) AS SoHoiVien
FROM GoiTap AS g
LEFT JOIN DangKyGoiTap AS dk ON g.MaGoi = dk.MaGoi
GROUP BY g.MaGoi, g.TenGoi
ORDER BY SoHoiVien DESC;
GO

-- Truy vấn 7: Hội viên chưa đăng ký gói tập nào
SELECT MaHV, HoTen
FROM HoiVien
WHERE MaHV NOT IN (SELECT MaHV FROM DangKyGoiTap);
GO

-- Truy vấn 8: Thống kê hóa đơn lập trong năm 2026
SELECT COUNT(*) AS SoHoaDon, SUM(TongTien) AS TongGiaTri,
       AVG(TongTien) AS TrungBinh, MAX(TongTien) AS LonNhat,
       MIN(TongTien) AS NhoNhat
FROM HoaDon
WHERE NgayLap >= '20260101' AND NgayLap < '20270101';
GO

-- Truy vấn 9: Hội viên đăng ký từ 2 gói trở lên từ năm 2026
SELECT MaHV, COUNT(*) AS SoLanDangKy
FROM DangKyGoiTap
WHERE NgayBatDau >= '20260101'
GROUP BY MaHV
HAVING COUNT(*) >= 2;
GO

-- Truy vấn 10: Hội viên đăng ký G01 hoặc có lịch tập với HLV01 (UNION)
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
GO

-- Truy vấn 11: Hội viên đăng ký G01 và có lịch tập với HLV01 (INTERSECT)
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
GO

-- Truy vấn 12: Hội viên đăng ký G01 nhưng không có lịch tập với HLV01 (EXCEPT)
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
GO

-- Truy vấn 13: Phòng tập chưa có lịch tập nào (NOT EXISTS)
SELECT p.MaPhong, p.TenPhong
FROM PhongTap AS p
WHERE NOT EXISTS (
    SELECT 1
    FROM LichTap AS l
    WHERE l.MaPhong = p.MaPhong
)
ORDER BY p.MaPhong;
GO

-- Truy vấn 14: Hội viên đăng ký tất cả các gói tập hiện có (chia quan hệ)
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
GO

-- Truy vấn 15: Hóa đơn có tổng tiền lớn hơn trung bình toàn bộ hóa đơn
SELECT MaHD, MaDK, NgayLap, TongTien
FROM HoaDon
WHERE TongTien > (SELECT AVG(TongTien) FROM HoaDon)
ORDER BY TongTien DESC, MaHD;
GO

-- Truy vấn 16: Xếp loại hội viên theo tổng số tiền đã thanh toán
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
GO

-- Truy vấn 17: Doanh thu theo tháng trong năm 2026 từ các lần thanh toán
SELECT MONTH(NgayThanhToan) AS Thang,
       SUM(SoTien) AS TongThu
FROM ThanhToan
WHERE NgayThanhToan >= '20260101' AND NgayThanhToan < '20270101'
GROUP BY MONTH(NgayThanhToan)
ORDER BY Thang;
GO

-- Truy vấn 18: Kiểm tra trùng lịch của huấn luyện viên
SELECT MaHLV, NgayTap, GioBatDau, COUNT(*) AS SoLichTrung
FROM LichTap
GROUP BY MaHLV, NgayTap, GioBatDau
HAVING COUNT(*) > 1
ORDER BY MaHLV, NgayTap, GioBatDau;
GO
