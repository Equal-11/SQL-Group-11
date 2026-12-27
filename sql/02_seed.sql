USE QLPhongGym;
GO

DELETE FROM dbo.LichTap;
DELETE FROM dbo.ThanhToan;
DELETE FROM dbo.HoaDon;
DELETE FROM dbo.DangKyGoiTap;
DELETE FROM dbo.HuanLuyenVien;
DELETE FROM dbo.PhongTap;
DELETE FROM dbo.GoiTap;
DELETE FROM dbo.HoiVien;
GO

DECLARE @HomNay DATE = CAST(GETDATE() AS date);

INSERT INTO dbo.HoiVien (MaHV, HoTen, NgaySinh, GioiTinh, SDT, Email, NgayDangKy) VALUES
('HV01', N'Nguyễn Văn An',  '2000-05-12', N'Nam', '0912345678', 'an.nv@example.com',    '2025-12-20'),
('HV02', N'Trần Thị Bình',  '1998-09-03', N'Nữ',  '0902345679', 'binh.tt@example.com',  '2026-01-04'),
('HV03', N'Lê Minh Châu',   '2001-02-17', N'Nam', '0933345670', 'chau.lm@example.com',  '2026-02-11'),
('HV04', N'Phạm Thị Dung',  '1999-11-30', N'Nữ',  '0944345671', 'dung.pt@example.com',  '2026-03-08'),
('HV05', N'Hoàng Văn Em',   '1997-07-21', N'Nam', '0955345672', 'em.hv@example.com',    '2026-05-19'),
('HV06', N'Đỗ Thị Phương',  '2002-04-09', N'Nữ',  '0966345673', 'phuong.dt@example.com','2026-09-02');

INSERT INTO dbo.GoiTap (MaGoi, TenGoi, ThoiHan, Gia, MoTa) VALUES
('G01', N'Gói 1 tháng',    1,  300000, N'Tập không giới hạn trong 1 tháng'),
('G02', N'Gói 3 tháng',    3,  800000, N'Tập không giới hạn trong 3 tháng'),
('G03', N'Gói 6 tháng',    6, 1500000, N'Tập không giới hạn trong 6 tháng'),
('G04', N'Gói 12 tháng',  12, 2700000, N'Tập không giới hạn trong 12 tháng'),
('G05', N'Gói VIP 1 tháng', 1, 700000, N'Có huấn luyện viên kèm 1-1');

INSERT INTO dbo.PhongTap (MaPhong, TenPhong, SucChua, MoTa) VALUES
('P01', N'Phòng Cardio',      30, N'Máy chạy bộ, xe đạp, elip'),
('P02', N'Phòng tạ tự do',    25, N'Tạ đơn, tạ đòn, ghế băng'),
('P03', N'Phòng Yoga',        20, N'Thảm tập, bóng, dây'),
('P04', N'Phòng chức năng',   15, N'Khu vực khởi động và giãn cơ');

INSERT INTO dbo.HuanLuyenVien (MaHLV, HoTen, SDT, Email, ChuyenMon) VALUES
('HLV01', N'Nguyễn Quốc Huy',  '0901111222', 'huy.nq@example.com',   N'Tăng cơ – giảm mỡ'),
('HLV02', N'Trần Mạnh Cường',  '0901111333', 'cuong.tm@example.com', N'Yoga – Pilates'),
('HLV03', N'Lê Thu Hà',        '0901111444', 'ha.lt@example.com',    N'Gym tổng hợp');

INSERT INTO dbo.DangKyGoiTap (MaDK, MaHV, MaGoi, NgayBatDau, NgayKetThuc) VALUES
('DK01', 'HV01', 'G02', '2026-01-05', '2026-04-05'),
('DK02', 'HV01', 'G01', '2026-06-10', '2026-07-10'),
('DK03', 'HV02', 'G03', '2026-02-01', '2026-08-01'),
('DK04', 'HV03', 'G01', '2026-03-01', '2026-04-01'),
('DK05', 'HV03', 'G02', '2026-04-02', '2026-07-02'),
('DK06', 'HV04', 'G02', '2027-01-05', '2027-04-05'),
('DK07', 'HV05', 'G01', '2026-05-20', '2026-06-20'),
('DK08', 'HV01', 'G04', DATEADD(DAY, -15, @HomNay), DATEADD(MONTH, 12, DATEADD(DAY, -15, @HomNay))),
('DK09', 'HV02', 'G01', DATEADD(DAY, -5, @HomNay),  DATEADD(MONTH, 1,  DATEADD(DAY, -5, @HomNay))),
('DK10', 'HV04', 'G03', DATEADD(DAY, 5, @HomNay),   DATEADD(MONTH, 6,  DATEADD(DAY, 5, @HomNay)));

INSERT INTO dbo.HoaDon (MaHD, MaDK, NgayLap, TongTien, TrangThai, GhiChu) VALUES
('HD01', 'DK01', '2026-01-05', 800000,  N'Đã thanh toán',        NULL),
('HD02', 'DK02', '2026-06-10', 300000,  N'Đã thanh toán',        NULL),
('HD03', 'DK03', '2026-02-01', 1500000, N'Thanh toán một phần',  N'Còn nợ 500.000đ'),
('HD04', 'DK04', '2026-03-01', 300000,  N'Đã thanh toán',        NULL),
('HD05', 'DK05', '2026-04-02', 800000,  N'Chưa thanh toán',      N'Chưa thanh toán lần nào'),
('HD06', 'DK07', '2026-05-20', 300000,  N'Thanh toán một phần',  NULL),
('HD07', 'DK06', '2027-01-05', 800000,  N'Chưa thanh toán',      NULL),
('HD08', 'DK08', DATEADD(DAY, -15, @HomNay), 2700000, N'Thanh toán một phần', NULL),
('HD09', 'DK09', DATEADD(DAY, -5, @HomNay),  300000,  N'Đã thanh toán',       NULL),
('HD10', 'DK10', DATEADD(DAY, 5, @HomNay),   1500000, N'Chưa thanh toán',     NULL);

INSERT INTO dbo.ThanhToan (MaTT, MaHD, NgayThanhToan, SoTien, PhuongThuc) VALUES
('TT01', 'HD01', '2026-01-05', 800000,  N'Chuyển khoản'),
('TT02', 'HD02', '2026-06-10', 300000,  N'Tiền mặt'),
('TT03', 'HD03', '2026-02-01', 600000,  N'Tiền mặt'),
('TT04', 'HD03', '2026-03-15', 400000,  N'Chuyển khoản'),
('TT05', 'HD04', '2026-03-01', 300000,  N'Tiền mặt'),
('TT06', 'HD06', '2026-05-20', 100000,  N'Tiền mặt'),
('TT07', 'HD08', DATEADD(DAY, -15, @HomNay), 1000000, N'Chuyển khoản'),
('TT08', 'HD09', DATEADD(DAY, -5, @HomNay),  300000,  N'Tiền mặt');

INSERT INTO dbo.LichTap (MaLich, MaHV, MaHLV, MaPhong, NgayTap, GioBatDau) VALUES
('L01', 'HV01', 'HLV01', 'P02', '2026-12-01', '18:00:00'),
('L02', 'HV03', 'HLV03', 'P02', '2026-12-01', '17:00:00'),
('L03', 'HV02', 'HLV02', 'P03', '2026-12-02', '07:00:00'),
('L04', 'HV01', 'HLV01', 'P02', DATEADD(DAY, -2, @HomNay), '18:00:00'),
('L05', 'HV03', 'HLV03', 'P01', DATEADD(DAY, -2, @HomNay), '19:00:00'),
('L06', 'HV02', 'HLV01', 'P01', DATEADD(DAY, -1, @HomNay), '18:30:00'),
('L07', 'HV04', 'HLV02', 'P03', DATEADD(DAY, 1, @HomNay),  '08:00:00'),
('L08', 'HV05', 'HLV03', 'P02', DATEADD(DAY, 1, @HomNay),  '17:00:00'),
('L09', 'HV01', 'HLV02', 'P03', DATEADD(DAY, 2, @HomNay),  '07:00:00');
GO
