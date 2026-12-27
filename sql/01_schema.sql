IF DB_ID(N'QLPhongGym') IS NULL
    CREATE DATABASE QLPhongGym;
GO

USE QLPhongGym;
GO

DROP TABLE IF EXISTS dbo.LichTap;
DROP TABLE IF EXISTS dbo.ThanhToan;
DROP TABLE IF EXISTS dbo.HoaDon;
DROP TABLE IF EXISTS dbo.DangKyGoiTap;
DROP TABLE IF EXISTS dbo.HuanLuyenVien;
DROP TABLE IF EXISTS dbo.PhongTap;
DROP TABLE IF EXISTS dbo.GoiTap;
DROP TABLE IF EXISTS dbo.HoiVien;
GO

CREATE TABLE dbo.HoiVien (
    MaHV        VARCHAR(10)   NOT NULL,
    HoTen       NVARCHAR(100) NOT NULL,
    NgaySinh    DATE          NULL,
    GioiTinh    NVARCHAR(10)  NULL,
    SDT         VARCHAR(15)   NULL,
    Email       VARCHAR(100)  NULL,
    NgayDangKy  DATE          NOT NULL CONSTRAINT DF_HoiVien_NgayDangKy DEFAULT (CAST(GETDATE() AS date)),
    CONSTRAINT PK_HoiVien PRIMARY KEY (MaHV),
    CONSTRAINT CK_HoiVien_GioiTinh CHECK (GioiTinh IS NULL OR GioiTinh IN (N'Nam', N'Nữ'))
);
GO

CREATE TABLE dbo.GoiTap (
    MaGoi    VARCHAR(10)   NOT NULL,
    TenGoi   NVARCHAR(100) NOT NULL,
    ThoiHan  INT           NOT NULL,
    Gia      DECIMAL(12,0) NOT NULL,
    MoTa     NVARCHAR(255) NULL,
    CONSTRAINT PK_GoiTap PRIMARY KEY (MaGoi),
    CONSTRAINT CK_GoiTap_ThoiHan CHECK (ThoiHan > 0),
    CONSTRAINT CK_GoiTap_Gia CHECK (Gia >= 0)
);
GO

CREATE TABLE dbo.PhongTap (
    MaPhong  VARCHAR(10)   NOT NULL,
    TenPhong NVARCHAR(50)  NOT NULL,
    SucChua  INT           NOT NULL,
    MoTa     NVARCHAR(255) NULL,
    CONSTRAINT PK_PhongTap PRIMARY KEY (MaPhong),
    CONSTRAINT CK_PhongTap_SucChua CHECK (SucChua > 0)
);
GO

CREATE TABLE dbo.HuanLuyenVien (
    MaHLV     VARCHAR(10)   NOT NULL,
    HoTen     NVARCHAR(100) NOT NULL,
    SDT       VARCHAR(15)   NULL,
    Email     VARCHAR(100)  NULL,
    ChuyenMon NVARCHAR(100) NULL,
    CONSTRAINT PK_HuanLuyenVien PRIMARY KEY (MaHLV)
);
GO

CREATE TABLE dbo.DangKyGoiTap (
    MaDK        VARCHAR(10) NOT NULL,
    MaHV        VARCHAR(10) NOT NULL,
    MaGoi       VARCHAR(10) NOT NULL,
    NgayBatDau  DATE        NOT NULL,
    NgayKetThuc DATE        NOT NULL,
    CONSTRAINT PK_DangKyGoiTap PRIMARY KEY (MaDK),
    CONSTRAINT FK_DangKyGoiTap_HoiVien FOREIGN KEY (MaHV) REFERENCES dbo.HoiVien (MaHV),
    CONSTRAINT FK_DangKyGoiTap_GoiTap FOREIGN KEY (MaGoi) REFERENCES dbo.GoiTap (MaGoi),
    CONSTRAINT CK_DangKyGoiTap_Ngay CHECK (NgayKetThuc >= NgayBatDau)
);
GO

CREATE TABLE dbo.HoaDon (
    MaHD      VARCHAR(10)   NOT NULL,
    MaDK      VARCHAR(10)   NOT NULL,
    NgayLap   DATE          NOT NULL,
    TongTien  DECIMAL(12,0) NOT NULL,
    TrangThai NVARCHAR(30)  NOT NULL,
    GhiChu    NVARCHAR(255) NULL,
    CONSTRAINT PK_HoaDon PRIMARY KEY (MaHD),
    CONSTRAINT FK_HoaDon_DangKyGoiTap FOREIGN KEY (MaDK) REFERENCES dbo.DangKyGoiTap (MaDK),
    CONSTRAINT CK_HoaDon_TongTien CHECK (TongTien >= 0),
    CONSTRAINT CK_HoaDon_TrangThai CHECK (TrangThai IN (N'Chưa thanh toán', N'Thanh toán một phần', N'Đã thanh toán'))
);
GO

CREATE TABLE dbo.ThanhToan (
    MaTT          VARCHAR(10)   NOT NULL,
    MaHD          VARCHAR(10)   NOT NULL,
    NgayThanhToan DATE          NOT NULL,
    SoTien        DECIMAL(12,0) NOT NULL,
    PhuongThuc    NVARCHAR(30)  NOT NULL,
    CONSTRAINT PK_ThanhToan PRIMARY KEY (MaTT),
    CONSTRAINT FK_ThanhToan_HoaDon FOREIGN KEY (MaHD) REFERENCES dbo.HoaDon (MaHD),
    CONSTRAINT CK_ThanhToan_SoTien CHECK (SoTien >= 0),
    CONSTRAINT CK_ThanhToan_PhuongThuc CHECK (PhuongThuc IN (N'Tiền mặt', N'Chuyển khoản', N'Thẻ'))
);
GO

CREATE TABLE dbo.LichTap (
    MaLich     VARCHAR(10) NOT NULL,
    MaHV       VARCHAR(10) NOT NULL,
    MaHLV      VARCHAR(10) NOT NULL,
    MaPhong    VARCHAR(10) NOT NULL,
    NgayTap    DATE        NOT NULL,
    GioBatDau  TIME(0)     NOT NULL,
    CONSTRAINT PK_LichTap PRIMARY KEY (MaLich),
    CONSTRAINT FK_LichTap_HoiVien FOREIGN KEY (MaHV) REFERENCES dbo.HoiVien (MaHV),
    CONSTRAINT FK_LichTap_HuanLuyenVien FOREIGN KEY (MaHLV) REFERENCES dbo.HuanLuyenVien (MaHLV),
    CONSTRAINT FK_LichTap_PhongTap FOREIGN KEY (MaPhong) REFERENCES dbo.PhongTap (MaPhong)
);
GO
