USE QLPhongGym;
GO

SELECT hv.MaHV, hv.HoTen, g.TenGoi, dk.NgayKetThuc
FROM HoiVien AS hv
INNER JOIN DangKyGoiTap AS dk ON hv.MaHV = dk.MaHV
INNER JOIN GoiTap AS g ON dk.MaGoi = g.MaGoi
WHERE CAST(GETDATE() AS date) BETWEEN dk.NgayBatDau AND dk.NgayKetThuc
ORDER BY dk.NgayKetThuc;
GO

SELECT hd.MaHD, hv.HoTen, hd.TongTien,
       COALESCE(SUM(tt.SoTien), 0) AS DaTra
FROM HoaDon AS hd
INNER JOIN DangKyGoiTap AS dk ON hd.MaDK = dk.MaDK
INNER JOIN HoiVien AS hv ON dk.MaHV = hv.MaHV
LEFT JOIN ThanhToan AS tt ON hd.MaHD = tt.MaHD
GROUP BY hd.MaHD, hv.HoTen, hd.TongTien
HAVING COALESCE(SUM(tt.SoTien), 0) < hd.TongTien;
GO

SELECT hv.MaHV, hv.HoTen,
       COALESCE(SUM(tt.SoTien), 0) AS TongDaTra
FROM HoiVien AS hv
LEFT JOIN DangKyGoiTap AS dk ON hv.MaHV = dk.MaHV
LEFT JOIN HoaDon AS hd ON dk.MaDK = hd.MaDK
LEFT JOIN ThanhToan AS tt ON hd.MaHD = tt.MaHD
GROUP BY hv.MaHV, hv.HoTen
ORDER BY TongDaTra DESC;
GO

SELECT h.HoTen AS HuanLuyenVien, l.NgayTap, l.GioBatDau,
       p.TenPhong, hv.HoTen AS HoiVien
FROM LichTap AS l
INNER JOIN HuanLuyenVien AS h ON l.MaHLV = h.MaHLV
INNER JOIN PhongTap AS p ON l.MaPhong = p.MaPhong
INNER JOIN HoiVien AS hv ON l.MaHV = hv.MaHV
ORDER BY h.HoTen, l.NgayTap, l.GioBatDau;
GO

SELECT p.MaPhong, p.TenPhong, l.NgayTap, COUNT(*) AS SoLichTap
FROM PhongTap AS p
INNER JOIN LichTap AS l ON p.MaPhong = l.MaPhong
GROUP BY p.MaPhong, p.TenPhong, l.NgayTap
ORDER BY l.NgayTap, p.MaPhong;
GO

SELECT g.MaGoi, g.TenGoi, COUNT(DISTINCT dk.MaHV) AS SoHoiVien
FROM GoiTap AS g
LEFT JOIN DangKyGoiTap AS dk ON g.MaGoi = dk.MaGoi
GROUP BY g.MaGoi, g.TenGoi
ORDER BY SoHoiVien DESC;
GO

SELECT MaHV, HoTen
FROM HoiVien
WHERE MaHV NOT IN (SELECT MaHV FROM DangKyGoiTap);
GO

SELECT COUNT(*) AS SoHoaDon, SUM(TongTien) AS TongGiaTri,
       AVG(TongTien) AS TrungBinh, MAX(TongTien) AS LonNhat,
       MIN(TongTien) AS NhoNhat
FROM HoaDon
WHERE NgayLap >= '20260101' AND NgayLap < '20270101';
GO

SELECT MaHV, COUNT(*) AS SoLanDangKy
FROM DangKyGoiTap
WHERE NgayBatDau >= '20260101'
GROUP BY MaHV
HAVING COUNT(*) >= 2;
GO
