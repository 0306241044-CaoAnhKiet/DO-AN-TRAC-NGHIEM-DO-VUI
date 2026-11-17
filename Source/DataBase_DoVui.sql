
CREATE DATABASE DoVuiDB;
GO

USE DoVuiDB;
GO

-- 1. BANG CAP BAC
CREATE TABLE CapBac (
    MaCapBac INT IDENTITY(1,1) PRIMARY KEY,
    TenCapBac NVARCHAR(50) NOT NULL,
    DiemYeuCau INT NOT NULL
);
GO

-- 2. BANG NGUOI DUNG
CREATE TABLE NguoiDung (
    MaNguoiDung INT IDENTITY(1,1) PRIMARY KEY,
    TenTaiKhoan VARCHAR(50) NOT NULL UNIQUE,
    MatKhau VARCHAR(255) NOT NULL,
    QuyenTruyCap NVARCHAR(20) NOT NULL DEFAULT N'User',
    SDT VARCHAR(15),
    TenHienThi NVARCHAR(100),
    AnhDaiDien NVARCHAR(500),
    DiemSo INT NOT NULL DEFAULT 0,
    MaCapBac INT,

    FOREIGN KEY (MaCapBac) REFERENCES CapBac(MaCapBac),
    CHECK (QuyenTruyCap IN (N'Admin', N'User')),
    CHECK (DiemSo >= 0)
);
GO

-- 3. BANG CHU DE
CREATE TABLE ChuDe (
    MaChuDe INT IDENTITY(1,1) PRIMARY KEY,
    TenChuDe NVARCHAR(100) NOT NULL
);
GO

-- 4. BANG CAU HOI
CREATE TABLE CauHoi (
    MaCauHoi INT IDENTITY(1,1) PRIMARY KEY,
    MaChuDe INT NOT NULL,
    NoiDungCauHoi NVARCHAR(MAX) NOT NULL,

    FOREIGN KEY (MaChuDe) REFERENCES ChuDe(MaChuDe)
);
GO

-- 5. BANG DAP AN
CREATE TABLE DapAn (
    MaDapAn INT IDENTITY(1,1) PRIMARY KEY,
    MaCauHoi INT NOT NULL,
    NoiDungDapAn NVARCHAR(500) NOT NULL,
    LaDapAnDung BIT NOT NULL DEFAULT 0,

    FOREIGN KEY (MaCauHoi) REFERENCES CauHoi(MaCauHoi)
);
GO

-- 6. BANG BAI LAM
CREATE TABLE BaiLam (
    MaBaiLam INT IDENTITY(1,1) PRIMARY KEY,
    MaNguoiDung INT NOT NULL,
    MaChuDe INT NOT NULL,
    SoCauDung INT NOT NULL DEFAULT 0,
    SoCauSai INT NOT NULL DEFAULT 0,
    TongDiem INT NOT NULL DEFAULT 0,
    ThoiGianBatDau DATETIME2 DEFAULT GETDATE(),
    ThoiGianKetThuc DATETIME2,

    FOREIGN KEY (MaNguoiDung) REFERENCES NguoiDung(MaNguoiDung),
    FOREIGN KEY (MaChuDe) REFERENCES ChuDe(MaChuDe),

    CHECK (SoCauDung >= 0),
    CHECK (SoCauSai >= 0),
    CHECK (TongDiem >= 0)
);
GO

-- 7. BANG CHI TIET LAM BAI
CREATE TABLE ChiTietLamBai (
    MaChiTiet INT IDENTITY(1,1) PRIMARY KEY,
    MaBaiLam INT NOT NULL,
    MaCauHoi INT NOT NULL,
    ThuTuCau INT NOT NULL,

    FOREIGN KEY (MaBaiLam) REFERENCES BaiLam(MaBaiLam),
    FOREIGN KEY (MaCauHoi) REFERENCES CauHoi(MaCauHoi),

    UNIQUE (MaBaiLam, ThuTuCau),
    UNIQUE (MaBaiLam, MaCauHoi)
);
GO

-- 8. BANG LICH SU TRA LOI
CREATE TABLE LichSuTraLoi (
    MaLichSu INT IDENTITY(1,1) PRIMARY KEY,
    MaBaiLam INT NOT NULL,
    MaNguoiDung INT NOT NULL,
    MaCauHoi INT NOT NULL,
    MaDapAnDaChon INT,
    TrangThaiDungSai BIT NOT NULL,
    ThoiGianTraLoi DATETIME2 DEFAULT GETDATE(),

    FOREIGN KEY (MaBaiLam) REFERENCES BaiLam(MaBaiLam),
    FOREIGN KEY (MaNguoiDung) REFERENCES NguoiDung(MaNguoiDung),
    FOREIGN KEY (MaCauHoi) REFERENCES CauHoi(MaCauHoi),
    FOREIGN KEY (MaDapAnDaChon) REFERENCES DapAn(MaDapAn)
);
GO

-- 9. BANG CAI DAT
CREATE TABLE CaiDat (
    MaCaiDat INT IDENTITY(1,1) PRIMARY KEY,
    MaNguoiDung INT NOT NULL,
    GiaoDien NVARCHAR(20) NOT NULL DEFAULT N'Sáng',

    FOREIGN KEY (MaNguoiDung) REFERENCES NguoiDung(MaNguoiDung),

    CHECK (GiaoDien IN (N'Sáng', N'Tối')),
    UNIQUE (MaNguoiDung)
);
GO

-- 10. BANG THONG KE NGUOI DUNG
CREATE TABLE ThongKeNguoiDung (
    MaThongKe INT IDENTITY(1,1) PRIMARY KEY,
    MaNguoiDung INT NOT NULL,
    SoCauDaTraLoi INT NOT NULL DEFAULT 0,
    TongCauDung INT NOT NULL DEFAULT 0,
    TongCauSai INT NOT NULL DEFAULT 0,

    FOREIGN KEY (MaNguoiDung) REFERENCES NguoiDung(MaNguoiDung),

    UNIQUE (MaNguoiDung),

    CHECK (SoCauDaTraLoi >= 0),
    CHECK (TongCauDung >= 0),
    CHECK (TongCauSai >= 0)
);
GO

-- 11. BANG DIEM DANH HANG NGAY
CREATE TABLE DiemDanhHangNgay (
    MaDiemDanh INT IDENTITY(1,1) PRIMARY KEY,
    MaNguoiDung INT NOT NULL,
    NgayDiemDanh DATE NOT NULL,
    DiemNhan INT NOT NULL DEFAULT 0,
    ChuoiDiemDanh INT NOT NULL DEFAULT 1,

    FOREIGN KEY (MaNguoiDung) REFERENCES NguoiDung(MaNguoiDung),

    UNIQUE (MaNguoiDung, NgayDiemDanh),

    CHECK (DiemNhan >= 0),
    CHECK (ChuoiDiemDanh >= 1)
);
GO

-- 12. BANG XEP HANG CHU DE
CREATE TABLE XepHangChuDe (
    MaXepHang INT IDENTITY(1,1) PRIMARY KEY,
    MaNguoiDung INT NOT NULL,
    MaChuDe INT NOT NULL,
    DiemSo INT NOT NULL DEFAULT 0,
    MaCapBac INT,

    FOREIGN KEY (MaNguoiDung) REFERENCES NguoiDung(MaNguoiDung),
    FOREIGN KEY (MaChuDe) REFERENCES ChuDe(MaChuDe),
    FOREIGN KEY (MaCapBac) REFERENCES CapBac(MaCapBac),

    UNIQUE (MaNguoiDung, MaChuDe),

    CHECK (DiemSo >= 0)
);
GO

-- 13. THEM DU LIEU CAP BAC
INSERT INTO CapBac (TenCapBac, DiemYeuCau)
VALUES
(N'Hạng đồng', 0),
(N'Hạng bạc', 25),
(N'Hạng vàng', 50),
(N'Hạng kim cương', 75),
(N'Hạng cao thủ', 100);
GO

-- 14. KIEM TRA CAC BANG
SELECT * FROM CapBac;
SELECT * FROM NguoiDung;
SELECT * FROM ChuDe;
SELECT * FROM CauHoi;
SELECT * FROM DapAn;
SELECT * FROM BaiLam;
SELECT * FROM ChiTietLamBai;
SELECT * FROM LichSuTraLoi;
SELECT * FROM CaiDat;
SELECT * FROM ThongKeNguoiDung;
SELECT * FROM DiemDanhHangNgay;
SELECT * FROM XepHangChuDe;
GO

										--Thêm dữ liệu cho các bảng--
-- THEM TAI KHOAN USER
INSERT INTO NguoiDung (
    TenTaiKhoan,
    MatKhau,
    QuyenTruyCap,
    SDT,
    TenHienThi,
    AnhDaiDien,
    DiemSo,
    MaCapBac
)
VALUES (
    'user01',
    '123456',
    N'User',
    '0901234567',
    N'Người dùng 01',
    NULL,
    0,
    1
);
-- THEM TAI KHOAN ADMIN
INSERT INTO NguoiDung (
    TenTaiKhoan,
    MatKhau,
    QuyenTruyCap,
    SDT,
    TenHienThi,
    AnhDaiDien,
    DiemSo,
    MaCapBac
)
VALUES (
    'admin',
    '54321',
    N'Admin',
    '0909876543',
    N'Quản trị viên',
    NULL,
    0,
    NULL
);
-- KIEM TRA
SELECT * FROM NguoiDung;

