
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
	TrangThai BIT NOT NULL DEFAULT 1,
    ThoiGianKhoaDen DATETIME2 NULL,
	DaXoa BIT,
	ThoiGianXoa DATETIME2,
	TrangThaiDN BIT NOT NULL DEFAULT 1,
    FOREIGN KEY (MaCapBac) REFERENCES CapBac(MaCapBac),
    CHECK (QuyenTruyCap IN (N'Admin', N'User')),
    CHECK (DiemSo >= 0)
);
GO

GO
-- 3. BANG CHU DE
CREATE TABLE ChuDe (
    MaChuDe INT IDENTITY(1,1) PRIMARY KEY,
    TenChuDe NVARCHAR(100) NOT NULL,
	MoTa NVARCHAR(500) NULL,
	IconKey NVARCHAR(50) NULL,
 TrangThai BIT NOT NULL DEFAULT 0
);
GO

-- 4. BANG CAU HOI
CREATE TABLE CauHoi (
    MaCauHoi INT IDENTITY(1,1) PRIMARY KEY,
    MaChuDe INT NOT NULL,
    NoiDungCauHoi NVARCHAR(MAX) NOT NULL,
    TrangThai BIT NOT NULL DEFAULT 0,
    FOREIGN KEY (MaChuDe) REFERENCES ChuDe(MaChuDe)
);
GO

-- 5. BANG DAP AN
CREATE TABLE DapAn (
    MaDapAn INT IDENTITY(1,1) PRIMARY KEY,
    MaCauHoi INT NOT NULL,
    NoiDungDapAn NVARCHAR(500) NOT NULL,
    LaDapAnDung BIT NOT NULL DEFAULT 0,
    TrangThai BIT NOT NULL DEFAULT 0,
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

-- 13. BANG DANH GIA BAI LAM
CREATE TABLE GhiChuBaiLam (
    MaGhiChu INT IDENTITY(1,1) PRIMARY KEY,
    MaBaiLam INT NOT NULL,
    MaNguoiDung INT NOT NULL,
    NoiDungGhiChu NVARCHAR(MAX) NOT NULL,
    ThoiGianTao DATETIME2 NOT NULL DEFAULT GETDATE(),

    FOREIGN KEY (MaBaiLam) REFERENCES BaiLam(MaBaiLam),
    FOREIGN KEY (MaNguoiDung) REFERENCES NguoiDung(MaNguoiDung)
);
GO
-- 14. THEM DU LIEU CAP BAC
INSERT INTO CapBac (TenCapBac, DiemYeuCau)
VALUES
(N'Hạng đồng', 0),
(N'Hạng bạc', 25),
(N'Hạng vàng', 50),
(N'Hạng kim cương', 75),
(N'Hạng cao thủ', 100);
GO


-- 15. BẢNG CUỘC TRÒ CHUYỆN
CREATE TABLE CuocTroChuyen (
    MaCuocTroChuyen INT IDENTITY(1,1) PRIMARY KEY,
    MaAdmin INT NOT NULL,
    MaNguoiDung INT NOT NULL,
    ThoiGianTao DATETIME DEFAULT GETDATE(),
    TrangThai BIT DEFAULT 1,

    CONSTRAINT FK_CuocTroChuyen_Admin
        FOREIGN KEY (MaAdmin)
        REFERENCES NguoiDung(MaNguoiDung),

    CONSTRAINT FK_CuocTroChuyen_User
        FOREIGN KEY (MaNguoiDung)
        REFERENCES NguoiDung(MaNguoiDung),

    CONSTRAINT UQ_CuocTroChuyen
        UNIQUE (MaAdmin, MaNguoiDung)
);

-- 16. BẢNG TIN NHẮN
CREATE TABLE TinNhan (
    MaTinNhan INT IDENTITY(1,1) PRIMARY KEY,
    MaCuocTroChuyen INT NOT NULL,
    MaNguoiGui INT NOT NULL,
    NoiDung NVARCHAR(MAX) NOT NULL,
    ThoiGianGui DATETIME DEFAULT GETDATE(),
    DaDoc BIT DEFAULT 0,

    CONSTRAINT FK_TinNhan_CuocTroChuyen
        FOREIGN KEY (MaCuocTroChuyen)
        REFERENCES CuocTroChuyen(MaCuocTroChuyen),

    CONSTRAINT FK_TinNhan_NguoiGui
        FOREIGN KEY (MaNguoiGui)
        REFERENCES NguoiDung(MaNguoiDung)
);

CREATE INDEX IX_TinNhan_CuocTroChuyen
ON TinNhan(MaCuocTroChuyen, ThoiGianGui);





										-- THEM DU LIEU CHO CAC BANG --
-- THEM TAI KHOAN USER
INSERT INTO NguoiDung (
    TenTaiKhoan,
    MatKhau,
    QuyenTruyCap,
    SDT,
    TenHienThi,
    AnhDaiDien,
    DiemSo,
    MaCapBac,
    TrangThai,
    ThoiGianKhoaDen,
    DaXoa,
    ThoiGianXoa
)
VALUES 
    ('user01', '123456', N'User', '0901234567', N'Người dùng 01', NULL, 0,   1, 1, NULL, 0, NULL), 
    ('user02', '123456', N'User', '0901234568', N'Người dùng 02', NULL, 25,  2, 1, NULL, 0, NULL),
    ('user03', '123456', N'User', '0901234569', N'Người dùng 03', NULL, 50,  3, 1, NULL, 0, NULL),
    ('user04', '123456', N'User', '0901234570', N'Người dùng 04', NULL, 75,  4, 1, NULL, 0, NULL),
    -- 1. Khóa vĩnh viễn: TrangThai = 0, ThoiGianKhoaDen để NULL (hoặc set năm 9999 tùy logic code của bạn)
    ('user05', '123456', N'User', '0901234571', N'Người dùng 05', NULL, 100, 5, 0, NULL, 0, NULL),
    -- 2. Khóa 30 ngày: TrangThai = 0, ThoiGianKhoaDen = hiện tại + 30 ngày
    ('user06', '123456', N'User', '0901234572', N'Người dùng 06', NULL, 10,  1, 0, DATEADD(DAY, 30, GETDATE()), 0, NULL),
    -- 3. Xóa tài khoản (Soft delete): TrangThai = 0, DaXoa = 1, ThoiGianXoa = thời điểm hiện tại
    ('user07', '123456', N'User', '0901234573', N'Người dùng 07', NULL, 30,  2, 0, NULL, 1, GETDATE());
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
VALUES ('admin','54321',N'Admin','0909876543',N'Quản trị viên',NULL,0,NULL),
('admin02', '54321', N'Admin', '0909876544', N'Quản trị viên 2', NULL, 0, NULL);
-- KIEM TRA
SELECT * FROM NguoiDung;

IF NOT EXISTS (SELECT 1 FROM ChuDe WHERE TenChuDe = N'Tin học')
BEGIN
    INSERT INTO ChuDe (TenChuDe)
    VALUES (N'Tin học');
END

IF NOT EXISTS (SELECT 1 FROM ChuDe WHERE TenChuDe = N'Toán học')
BEGIN
    INSERT INTO ChuDe (TenChuDe)
    VALUES (N'Toán học');
END

IF NOT EXISTS (SELECT 1 FROM ChuDe WHERE TenChuDe = N'Lịch sử')
BEGIN
    INSERT INTO ChuDe (TenChuDe)
    VALUES (N'Lịch sử');
END

IF NOT EXISTS (SELECT 1 FROM ChuDe WHERE TenChuDe = N'Địa lý')
BEGIN
    INSERT INTO ChuDe (TenChuDe)
    VALUES (N'Địa lý');
END

IF NOT EXISTS (SELECT 1 FROM ChuDe WHERE TenChuDe = N'Khoa học')
BEGIN
    INSERT INTO ChuDe (TenChuDe)
    VALUES (N'Khoa học');
END
GO

-- NGAN HANG 500 CAU HOI TRAC NGHIEM - 5 CHU DE, MOI CHU DE 100 CAU
-- Tuong thich voi schema: ChuDe(MaChuDe, TenChuDe), CauHoi(...), DapAn(...)
-- Chay sau khi da tao cac bang. Script tim MaChuDe theo TenChuDe, khong gia dinh IDENTITY bat dau tu 1.
-- Neu da co du lieu, script van them moi 500 cau hoi; khong xoa du lieu cu.
SET NOCOUNT ON;
SET XACT_ABORT ON;
BEGIN TRY
    BEGIN TRANSACTION;

    DECLARE @TopicMap TABLE (TenChuDe NVARCHAR(100) PRIMARY KEY, MaChuDe INT NOT NULL);
    INSERT INTO @TopicMap (TenChuDe, MaChuDe)
    SELECT v.TenChuDe, cd.MaChuDe
    FROM (VALUES (N'Tin học'), (N'Toán học'), (N'Lịch sử'), (N'Địa lý'), (N'Khoa học')) v(TenChuDe)
    INNER JOIN dbo.ChuDe cd ON cd.TenChuDe = v.TenChuDe;

    IF (SELECT COUNT(*) FROM @TopicMap) <> 5
        THROW 50001, N'Can co du 5 chu de: Tin học, Toán học, Lịch sử, Địa lý, Khoa học trong bang ChuDe.', 1;

    DECLARE @NewQuestions TABLE (MaCauHoi INT PRIMARY KEY, NoiDungCauHoi NVARCHAR(MAX));
    DECLARE @MaChuDe INT, @MaCauHoi INT, @NoiDungCauHoi NVARCHAR(MAX);
    DECLARE @A1 NVARCHAR(500), @A2 NVARCHAR(500), @A3 NVARCHAR(500), @A4 NVARCHAR(500);
    DECLARE @Dung NVARCHAR(500);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'CPU là viết tắt của cụm từ nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Central Processing Unit';
    SET @A2 = N'Sao chép nội dung đã chọn';
    SET @A3 = N'Tập hợp hữu hạn các bước giải quyết một vấn đề';
    SET @A4 = N'Lưu trữ giá trị được chương trình sử dụng';
    SET @Dung = N'Central Processing Unit';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: cPU là viết tắt của cụm từ nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Central Processing Unit';
    SET @A2 = N'Mã hóa hoặc khóa dữ liệu để đòi tiền chuộc';
    SET @A3 = N'Phân giải tên miền thành địa chỉ IP';
    SET @A4 = N'Microsoft Excel';
    SET @Dung = N'Central Processing Unit';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, cPU là viết tắt của cụm từ nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Dấu bằng (=)';
    SET @A2 = N'Tập hợp hữu hạn các bước giải quyết một vấn đề';
    SET @A3 = N'Mô tả cấu trúc nội dung trang web';
    SET @A4 = N'Central Processing Unit';
    SET @Dung = N'Central Processing Unit';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? cPU là viết tắt của cụm từ nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Dấu bằng (=)';
    SET @A2 = N'Mô tả cấu trúc nội dung trang web';
    SET @A3 = N'Central Processing Unit';
    SET @A4 = N'Là bộ nhớ khả biến, mất dữ liệu khi mất điện';
    SET @Dung = N'Central Processing Unit';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: cPU là viết tắt của cụm từ nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Central Processing Unit';
    SET @A2 = N'Sao chép nội dung đã chọn';
    SET @A3 = N'Là bộ nhớ khả biến, mất dữ liệu khi mất điện';
    SET @A4 = N'Mô tả cấu trúc nội dung trang web';
    SET @Dung = N'Central Processing Unit';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'RAM có đặc điểm nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Là bộ nhớ khả biến, mất dữ liệu khi mất điện';
    SET @A2 = N'Sao chép nội dung đã chọn';
    SET @A3 = N'Truy vấn và thao tác với cơ sở dữ liệu quan hệ';
    SET @A4 = N'Phân giải tên miền thành địa chỉ IP';
    SET @Dung = N'Là bộ nhớ khả biến, mất dữ liệu khi mất điện';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: rAM có đặc điểm nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Định dạng và trình bày giao diện trang web';
    SET @A2 = N'Là bộ nhớ khả biến, mất dữ liệu khi mất điện';
    SET @A3 = N'Tập hợp hữu hạn các bước giải quyết một vấn đề';
    SET @A4 = N'Phân giải tên miền thành địa chỉ IP';
    SET @Dung = N'Là bộ nhớ khả biến, mất dữ liệu khi mất điện';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, rAM có đặc điểm nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Quản lý tài nguyên phần cứng và phần mềm';
    SET @A2 = N'Khôi phục dữ liệu khi bản gốc bị mất hoặc hỏng';
    SET @A3 = N'Lưu trữ giá trị được chương trình sử dụng';
    SET @A4 = N'Là bộ nhớ khả biến, mất dữ liệu khi mất điện';
    SET @Dung = N'Là bộ nhớ khả biến, mất dữ liệu khi mất điện';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? rAM có đặc điểm nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Central Processing Unit';
    SET @A2 = N'Firmware hoặc chương trình ít thay đổi';
    SET @A3 = N'Định danh thiết bị trong mạng IP';
    SET @A4 = N'Là bộ nhớ khả biến, mất dữ liệu khi mất điện';
    SET @Dung = N'Là bộ nhớ khả biến, mất dữ liệu khi mất điện';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: rAM có đặc điểm nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'TLS';
    SET @A2 = N'Là bộ nhớ khả biến, mất dữ liệu khi mất điện';
    SET @A3 = N'Dán nội dung từ bộ nhớ tạm';
    SET @A4 = N'Sao chép nội dung đã chọn';
    SET @Dung = N'Là bộ nhớ khả biến, mất dữ liệu khi mất điện';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'ROM thường được dùng để lưu gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Quản lý tài nguyên phần cứng và phần mềm';
    SET @A2 = N'TLS';
    SET @A3 = N'Firmware hoặc chương trình ít thay đổi';
    SET @A4 = N'Mã hóa hoặc khóa dữ liệu để đòi tiền chuộc';
    SET @Dung = N'Firmware hoặc chương trình ít thay đổi';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: rOM thường được dùng để lưu gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Firmware hoặc chương trình ít thay đổi';
    SET @A2 = N'Tập hợp hữu hạn các bước giải quyết một vấn đề';
    SET @A3 = N'Mã hóa hoặc khóa dữ liệu để đòi tiền chuộc';
    SET @A4 = N'TLS';
    SET @Dung = N'Firmware hoặc chương trình ít thay đổi';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, rOM thường được dùng để lưu gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Định danh duy nhất mỗi bản ghi và không nhận giá trị NULL';
    SET @A2 = N'Định dạng và trình bày giao diện trang web';
    SET @A3 = N'Firmware hoặc chương trình ít thay đổi';
    SET @A4 = N'Lưu trữ giá trị được chương trình sử dụng';
    SET @Dung = N'Firmware hoặc chương trình ít thay đổi';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? rOM thường được dùng để lưu gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Microsoft Excel';
    SET @A2 = N'Firmware hoặc chương trình ít thay đổi';
    SET @A3 = N'Khôi phục dữ liệu khi bản gốc bị mất hoặc hỏng';
    SET @A4 = N'Dấu bằng (=)';
    SET @Dung = N'Firmware hoặc chương trình ít thay đổi';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: rOM thường được dùng để lưu gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Firmware hoặc chương trình ít thay đổi';
    SET @A2 = N'Truy vấn và thao tác với cơ sở dữ liệu quan hệ';
    SET @A3 = N'Tập hợp hữu hạn các bước giải quyết một vấn đề';
    SET @A4 = N'Central Processing Unit';
    SET @Dung = N'Firmware hoặc chương trình ít thay đổi';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Hệ điều hành có nhiệm vụ chính nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Quản lý tài nguyên phần cứng và phần mềm';
    SET @A2 = N'Dán nội dung từ bộ nhớ tạm';
    SET @A3 = N'Khôi phục dữ liệu khi bản gốc bị mất hoặc hỏng';
    SET @A4 = N'Định danh duy nhất mỗi bản ghi và không nhận giá trị NULL';
    SET @Dung = N'Quản lý tài nguyên phần cứng và phần mềm';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: hệ điều hành có nhiệm vụ chính nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Dán nội dung từ bộ nhớ tạm';
    SET @A2 = N'Quản lý tài nguyên phần cứng và phần mềm';
    SET @A3 = N'Mô tả cấu trúc nội dung trang web';
    SET @A4 = N'Truy vấn và thao tác với cơ sở dữ liệu quan hệ';
    SET @Dung = N'Quản lý tài nguyên phần cứng và phần mềm';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, hệ điều hành có nhiệm vụ chính nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Dấu bằng (=)';
    SET @A2 = N'Quản lý tài nguyên phần cứng và phần mềm';
    SET @A3 = N'Định dạng và trình bày giao diện trang web';
    SET @A4 = N'Mô tả cấu trúc nội dung trang web';
    SET @Dung = N'Quản lý tài nguyên phần cứng và phần mềm';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? hệ điều hành có nhiệm vụ chính nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Khôi phục dữ liệu khi bản gốc bị mất hoặc hỏng';
    SET @A2 = N'Dấu bằng (=)';
    SET @A3 = N'Quản lý tài nguyên phần cứng và phần mềm';
    SET @A4 = N'Là bộ nhớ khả biến, mất dữ liệu khi mất điện';
    SET @Dung = N'Quản lý tài nguyên phần cứng và phần mềm';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: hệ điều hành có nhiệm vụ chính nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Định dạng và trình bày giao diện trang web';
    SET @A2 = N'Quản lý tài nguyên phần cứng và phần mềm';
    SET @A3 = N'TLS';
    SET @A4 = N'Phân giải tên miền thành địa chỉ IP';
    SET @Dung = N'Quản lý tài nguyên phần cứng và phần mềm';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Tệp có phần mở rộng .xlsx thường được tạo bởi phần mềm nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Quản lý tài nguyên phần cứng và phần mềm';
    SET @A2 = N'Định danh duy nhất mỗi bản ghi và không nhận giá trị NULL';
    SET @A3 = N'Bảo mật tài khoản bằng thêm một bước xác minh';
    SET @A4 = N'Microsoft Excel';
    SET @Dung = N'Microsoft Excel';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: tệp có phần mở rộng .xlsx thường được tạo bởi phần mềm nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Dán nội dung từ bộ nhớ tạm';
    SET @A2 = N'Định danh duy nhất mỗi bản ghi và không nhận giá trị NULL';
    SET @A3 = N'Là bộ nhớ khả biến, mất dữ liệu khi mất điện';
    SET @A4 = N'Microsoft Excel';
    SET @Dung = N'Microsoft Excel';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, tệp có phần mở rộng .xlsx thường được tạo bởi phần mềm nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Khôi phục dữ liệu khi bản gốc bị mất hoặc hỏng';
    SET @A2 = N'Microsoft Excel';
    SET @A3 = N'Truy vấn và thao tác với cơ sở dữ liệu quan hệ';
    SET @A4 = N'Central Processing Unit';
    SET @Dung = N'Microsoft Excel';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? tệp có phần mở rộng .xlsx thường được tạo bởi phần mềm nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Bảo mật tài khoản bằng thêm một bước xác minh';
    SET @A2 = N'Central Processing Unit';
    SET @A3 = N'Microsoft Excel';
    SET @A4 = N'Khôi phục dữ liệu khi bản gốc bị mất hoặc hỏng';
    SET @Dung = N'Microsoft Excel';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: tệp có phần mở rộng .xlsx thường được tạo bởi phần mềm nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Truy vấn và thao tác với cơ sở dữ liệu quan hệ';
    SET @A2 = N'Firmware hoặc chương trình ít thay đổi';
    SET @A3 = N'Dán nội dung từ bộ nhớ tạm';
    SET @A4 = N'Microsoft Excel';
    SET @Dung = N'Microsoft Excel';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phím tắt Ctrl+C thường thực hiện thao tác gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Sao chép nội dung đã chọn';
    SET @A2 = N'Mã hóa hoặc khóa dữ liệu để đòi tiền chuộc';
    SET @A3 = N'Khôi phục dữ liệu khi bản gốc bị mất hoặc hỏng';
    SET @A4 = N'Central Processing Unit';
    SET @Dung = N'Sao chép nội dung đã chọn';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: phím tắt Ctrl+C thường thực hiện thao tác gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Dấu bằng (=)';
    SET @A2 = N'Sao chép nội dung đã chọn';
    SET @A3 = N'Phân giải tên miền thành địa chỉ IP';
    SET @A4 = N'Tập hợp hữu hạn các bước giải quyết một vấn đề';
    SET @Dung = N'Sao chép nội dung đã chọn';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, phím tắt Ctrl+C thường thực hiện thao tác gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Tập hợp hữu hạn các bước giải quyết một vấn đề';
    SET @A2 = N'Sao chép nội dung đã chọn';
    SET @A3 = N'Mã hóa hoặc khóa dữ liệu để đòi tiền chuộc';
    SET @A4 = N'TLS';
    SET @Dung = N'Sao chép nội dung đã chọn';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? phím tắt Ctrl+C thường thực hiện thao tác gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Sao chép nội dung đã chọn';
    SET @A2 = N'Định dạng và trình bày giao diện trang web';
    SET @A3 = N'Tập hợp hữu hạn các bước giải quyết một vấn đề';
    SET @A4 = N'Lưu trữ giá trị được chương trình sử dụng';
    SET @Dung = N'Sao chép nội dung đã chọn';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: phím tắt Ctrl+C thường thực hiện thao tác gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Định dạng và trình bày giao diện trang web';
    SET @A2 = N'Định danh duy nhất mỗi bản ghi và không nhận giá trị NULL';
    SET @A3 = N'Sao chép nội dung đã chọn';
    SET @A4 = N'Firmware hoặc chương trình ít thay đổi';
    SET @Dung = N'Sao chép nội dung đã chọn';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phím tắt Ctrl+V thường thực hiện thao tác gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Quản lý tài nguyên phần cứng và phần mềm';
    SET @A2 = N'Lưu trữ giá trị được chương trình sử dụng';
    SET @A3 = N'Dán nội dung từ bộ nhớ tạm';
    SET @A4 = N'Sao chép nội dung đã chọn';
    SET @Dung = N'Dán nội dung từ bộ nhớ tạm';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: phím tắt Ctrl+V thường thực hiện thao tác gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Dán nội dung từ bộ nhớ tạm';
    SET @A2 = N'Lưu trữ giá trị được chương trình sử dụng';
    SET @A3 = N'Mã hóa hoặc khóa dữ liệu để đòi tiền chuộc';
    SET @A4 = N'Tập hợp hữu hạn các bước giải quyết một vấn đề';
    SET @Dung = N'Dán nội dung từ bộ nhớ tạm';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, phím tắt Ctrl+V thường thực hiện thao tác gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Mô tả cấu trúc nội dung trang web';
    SET @A2 = N'TLS';
    SET @A3 = N'Sao chép nội dung đã chọn';
    SET @A4 = N'Dán nội dung từ bộ nhớ tạm';
    SET @Dung = N'Dán nội dung từ bộ nhớ tạm';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? phím tắt Ctrl+V thường thực hiện thao tác gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Là bộ nhớ khả biến, mất dữ liệu khi mất điện';
    SET @A2 = N'Central Processing Unit';
    SET @A3 = N'Sao chép nội dung đã chọn';
    SET @A4 = N'Dán nội dung từ bộ nhớ tạm';
    SET @Dung = N'Dán nội dung từ bộ nhớ tạm';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: phím tắt Ctrl+V thường thực hiện thao tác gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Phân giải tên miền thành địa chỉ IP';
    SET @A2 = N'Truy vấn và thao tác với cơ sở dữ liệu quan hệ';
    SET @A3 = N'Dán nội dung từ bộ nhớ tạm';
    SET @A4 = N'Là bộ nhớ khả biến, mất dữ liệu khi mất điện';
    SET @Dung = N'Dán nội dung từ bộ nhớ tạm';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Công thức trong Excel thường bắt đầu bằng ký tự nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Dấu bằng (=)';
    SET @A2 = N'Lưu trữ giá trị được chương trình sử dụng';
    SET @A3 = N'TLS';
    SET @A4 = N'Dán nội dung từ bộ nhớ tạm';
    SET @Dung = N'Dấu bằng (=)';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: công thức trong Excel thường bắt đầu bằng ký tự nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Dấu bằng (=)';
    SET @A2 = N'Dán nội dung từ bộ nhớ tạm';
    SET @A3 = N'Định danh duy nhất mỗi bản ghi và không nhận giá trị NULL';
    SET @A4 = N'Sao chép nội dung đã chọn';
    SET @Dung = N'Dấu bằng (=)';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, công thức trong Excel thường bắt đầu bằng ký tự nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Định danh duy nhất mỗi bản ghi và không nhận giá trị NULL';
    SET @A2 = N'Truy vấn và thao tác với cơ sở dữ liệu quan hệ';
    SET @A3 = N'Lưu trữ giá trị được chương trình sử dụng';
    SET @A4 = N'Dấu bằng (=)';
    SET @Dung = N'Dấu bằng (=)';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? công thức trong Excel thường bắt đầu bằng ký tự nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Định dạng và trình bày giao diện trang web';
    SET @A2 = N'Quản lý tài nguyên phần cứng và phần mềm';
    SET @A3 = N'Sao chép nội dung đã chọn';
    SET @A4 = N'Dấu bằng (=)';
    SET @Dung = N'Dấu bằng (=)';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: công thức trong Excel thường bắt đầu bằng ký tự nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Quản lý tài nguyên phần cứng và phần mềm';
    SET @A2 = N'TLS';
    SET @A3 = N'Dấu bằng (=)';
    SET @A4 = N'Bảo mật tài khoản bằng thêm một bước xác minh';
    SET @Dung = N'Dấu bằng (=)';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Địa chỉ IP có chức năng gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Là bộ nhớ khả biến, mất dữ liệu khi mất điện';
    SET @A2 = N'Định danh thiết bị trong mạng IP';
    SET @A3 = N'TLS';
    SET @A4 = N'Khôi phục dữ liệu khi bản gốc bị mất hoặc hỏng';
    SET @Dung = N'Định danh thiết bị trong mạng IP';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: địa chỉ IP có chức năng gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Định danh thiết bị trong mạng IP';
    SET @A2 = N'Sao chép nội dung đã chọn';
    SET @A3 = N'Định dạng và trình bày giao diện trang web';
    SET @A4 = N'Bảo mật tài khoản bằng thêm một bước xác minh';
    SET @Dung = N'Định danh thiết bị trong mạng IP';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, địa chỉ IP có chức năng gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Khôi phục dữ liệu khi bản gốc bị mất hoặc hỏng';
    SET @A2 = N'Định danh thiết bị trong mạng IP';
    SET @A3 = N'Định danh duy nhất mỗi bản ghi và không nhận giá trị NULL';
    SET @A4 = N'TLS';
    SET @Dung = N'Định danh thiết bị trong mạng IP';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? địa chỉ IP có chức năng gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Phân giải tên miền thành địa chỉ IP';
    SET @A2 = N'Microsoft Excel';
    SET @A3 = N'Central Processing Unit';
    SET @A4 = N'Định danh thiết bị trong mạng IP';
    SET @Dung = N'Định danh thiết bị trong mạng IP';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: địa chỉ IP có chức năng gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Phân giải tên miền thành địa chỉ IP';
    SET @A2 = N'Sao chép nội dung đã chọn';
    SET @A3 = N'Định danh thiết bị trong mạng IP';
    SET @A4 = N'Mô tả cấu trúc nội dung trang web';
    SET @Dung = N'Định danh thiết bị trong mạng IP';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'HTTPS bảo vệ kết nối web chủ yếu bằng công nghệ nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Dán nội dung từ bộ nhớ tạm';
    SET @A2 = N'Sao chép nội dung đã chọn';
    SET @A3 = N'Tập hợp hữu hạn các bước giải quyết một vấn đề';
    SET @A4 = N'TLS';
    SET @Dung = N'TLS';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: hTTPS bảo vệ kết nối web chủ yếu bằng công nghệ nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'TLS';
    SET @A2 = N'Lưu trữ giá trị được chương trình sử dụng';
    SET @A3 = N'Định dạng và trình bày giao diện trang web';
    SET @A4 = N'Central Processing Unit';
    SET @Dung = N'TLS';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, hTTPS bảo vệ kết nối web chủ yếu bằng công nghệ nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Mã hóa hoặc khóa dữ liệu để đòi tiền chuộc';
    SET @A2 = N'TLS';
    SET @A3 = N'Bảo mật tài khoản bằng thêm một bước xác minh';
    SET @A4 = N'Định danh duy nhất mỗi bản ghi và không nhận giá trị NULL';
    SET @Dung = N'TLS';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? hTTPS bảo vệ kết nối web chủ yếu bằng công nghệ nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Microsoft Excel';
    SET @A2 = N'Định danh thiết bị trong mạng IP';
    SET @A3 = N'Là bộ nhớ khả biến, mất dữ liệu khi mất điện';
    SET @A4 = N'TLS';
    SET @Dung = N'TLS';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: hTTPS bảo vệ kết nối web chủ yếu bằng công nghệ nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'TLS';
    SET @A2 = N'Dấu bằng (=)';
    SET @A3 = N'Định danh duy nhất mỗi bản ghi và không nhận giá trị NULL';
    SET @A4 = N'Bảo mật tài khoản bằng thêm một bước xác minh';
    SET @Dung = N'TLS';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'DNS thực hiện chức năng gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Định danh thiết bị trong mạng IP';
    SET @A2 = N'Mô tả cấu trúc nội dung trang web';
    SET @A3 = N'Phân giải tên miền thành địa chỉ IP';
    SET @A4 = N'Lưu trữ giá trị được chương trình sử dụng';
    SET @Dung = N'Phân giải tên miền thành địa chỉ IP';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: dNS thực hiện chức năng gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Central Processing Unit';
    SET @A2 = N'Phân giải tên miền thành địa chỉ IP';
    SET @A3 = N'Microsoft Excel';
    SET @A4 = N'Bảo mật tài khoản bằng thêm một bước xác minh';
    SET @Dung = N'Phân giải tên miền thành địa chỉ IP';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, dNS thực hiện chức năng gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Phân giải tên miền thành địa chỉ IP';
    SET @A2 = N'Mô tả cấu trúc nội dung trang web';
    SET @A3 = N'Sao chép nội dung đã chọn';
    SET @A4 = N'Định danh duy nhất mỗi bản ghi và không nhận giá trị NULL';
    SET @Dung = N'Phân giải tên miền thành địa chỉ IP';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? dNS thực hiện chức năng gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Sao chép nội dung đã chọn';
    SET @A2 = N'Phân giải tên miền thành địa chỉ IP';
    SET @A3 = N'Truy vấn và thao tác với cơ sở dữ liệu quan hệ';
    SET @A4 = N'Quản lý tài nguyên phần cứng và phần mềm';
    SET @Dung = N'Phân giải tên miền thành địa chỉ IP';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: dNS thực hiện chức năng gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Mô tả cấu trúc nội dung trang web';
    SET @A2 = N'Mã hóa hoặc khóa dữ liệu để đòi tiền chuộc';
    SET @A3 = N'Phân giải tên miền thành địa chỉ IP';
    SET @A4 = N'Dán nội dung từ bộ nhớ tạm';
    SET @Dung = N'Phân giải tên miền thành địa chỉ IP';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Ransomware thường gây ra nguy cơ nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Mã hóa hoặc khóa dữ liệu để đòi tiền chuộc';
    SET @A2 = N'Microsoft Excel';
    SET @A3 = N'Tập hợp hữu hạn các bước giải quyết một vấn đề';
    SET @A4 = N'Lưu trữ giá trị được chương trình sử dụng';
    SET @Dung = N'Mã hóa hoặc khóa dữ liệu để đòi tiền chuộc';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: ransomware thường gây ra nguy cơ nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Dán nội dung từ bộ nhớ tạm';
    SET @A2 = N'Là bộ nhớ khả biến, mất dữ liệu khi mất điện';
    SET @A3 = N'Microsoft Excel';
    SET @A4 = N'Mã hóa hoặc khóa dữ liệu để đòi tiền chuộc';
    SET @Dung = N'Mã hóa hoặc khóa dữ liệu để đòi tiền chuộc';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, ransomware thường gây ra nguy cơ nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Mã hóa hoặc khóa dữ liệu để đòi tiền chuộc';
    SET @A2 = N'Truy vấn và thao tác với cơ sở dữ liệu quan hệ';
    SET @A3 = N'Central Processing Unit';
    SET @A4 = N'Bảo mật tài khoản bằng thêm một bước xác minh';
    SET @Dung = N'Mã hóa hoặc khóa dữ liệu để đòi tiền chuộc';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? ransomware thường gây ra nguy cơ nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Microsoft Excel';
    SET @A2 = N'Mô tả cấu trúc nội dung trang web';
    SET @A3 = N'Tập hợp hữu hạn các bước giải quyết một vấn đề';
    SET @A4 = N'Mã hóa hoặc khóa dữ liệu để đòi tiền chuộc';
    SET @Dung = N'Mã hóa hoặc khóa dữ liệu để đòi tiền chuộc';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: ransomware thường gây ra nguy cơ nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Mô tả cấu trúc nội dung trang web';
    SET @A2 = N'Microsoft Excel';
    SET @A3 = N'Mã hóa hoặc khóa dữ liệu để đòi tiền chuộc';
    SET @A4 = N'Định danh duy nhất mỗi bản ghi và không nhận giá trị NULL';
    SET @Dung = N'Mã hóa hoặc khóa dữ liệu để đòi tiền chuộc';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Xác thực hai yếu tố giúp tăng cường điều gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Microsoft Excel';
    SET @A2 = N'Định danh duy nhất mỗi bản ghi và không nhận giá trị NULL';
    SET @A3 = N'Dấu bằng (=)';
    SET @A4 = N'Bảo mật tài khoản bằng thêm một bước xác minh';
    SET @Dung = N'Bảo mật tài khoản bằng thêm một bước xác minh';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: xác thực hai yếu tố giúp tăng cường điều gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Là bộ nhớ khả biến, mất dữ liệu khi mất điện';
    SET @A2 = N'Firmware hoặc chương trình ít thay đổi';
    SET @A3 = N'Định dạng và trình bày giao diện trang web';
    SET @A4 = N'Bảo mật tài khoản bằng thêm một bước xác minh';
    SET @Dung = N'Bảo mật tài khoản bằng thêm một bước xác minh';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, xác thực hai yếu tố giúp tăng cường điều gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Central Processing Unit';
    SET @A2 = N'Lưu trữ giá trị được chương trình sử dụng';
    SET @A3 = N'Dán nội dung từ bộ nhớ tạm';
    SET @A4 = N'Bảo mật tài khoản bằng thêm một bước xác minh';
    SET @Dung = N'Bảo mật tài khoản bằng thêm một bước xác minh';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? xác thực hai yếu tố giúp tăng cường điều gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Mã hóa hoặc khóa dữ liệu để đòi tiền chuộc';
    SET @A2 = N'Central Processing Unit';
    SET @A3 = N'Bảo mật tài khoản bằng thêm một bước xác minh';
    SET @A4 = N'Phân giải tên miền thành địa chỉ IP';
    SET @Dung = N'Bảo mật tài khoản bằng thêm một bước xác minh';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: xác thực hai yếu tố giúp tăng cường điều gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Microsoft Excel';
    SET @A2 = N'Là bộ nhớ khả biến, mất dữ liệu khi mất điện';
    SET @A3 = N'Dán nội dung từ bộ nhớ tạm';
    SET @A4 = N'Bảo mật tài khoản bằng thêm một bước xác minh';
    SET @Dung = N'Bảo mật tài khoản bằng thêm một bước xác minh';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Sao lưu dữ liệu có mục đích chính nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Bảo mật tài khoản bằng thêm một bước xác minh';
    SET @A2 = N'Định danh duy nhất mỗi bản ghi và không nhận giá trị NULL';
    SET @A3 = N'Khôi phục dữ liệu khi bản gốc bị mất hoặc hỏng';
    SET @A4 = N'Mô tả cấu trúc nội dung trang web';
    SET @Dung = N'Khôi phục dữ liệu khi bản gốc bị mất hoặc hỏng';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: sao lưu dữ liệu có mục đích chính nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Khôi phục dữ liệu khi bản gốc bị mất hoặc hỏng';
    SET @A2 = N'Quản lý tài nguyên phần cứng và phần mềm';
    SET @A3 = N'Định danh duy nhất mỗi bản ghi và không nhận giá trị NULL';
    SET @A4 = N'Dấu bằng (=)';
    SET @Dung = N'Khôi phục dữ liệu khi bản gốc bị mất hoặc hỏng';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, sao lưu dữ liệu có mục đích chính nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Khôi phục dữ liệu khi bản gốc bị mất hoặc hỏng';
    SET @A2 = N'Dấu bằng (=)';
    SET @A3 = N'Quản lý tài nguyên phần cứng và phần mềm';
    SET @A4 = N'Dán nội dung từ bộ nhớ tạm';
    SET @Dung = N'Khôi phục dữ liệu khi bản gốc bị mất hoặc hỏng';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? sao lưu dữ liệu có mục đích chính nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Lưu trữ giá trị được chương trình sử dụng';
    SET @A2 = N'Truy vấn và thao tác với cơ sở dữ liệu quan hệ';
    SET @A3 = N'Khôi phục dữ liệu khi bản gốc bị mất hoặc hỏng';
    SET @A4 = N'Firmware hoặc chương trình ít thay đổi';
    SET @Dung = N'Khôi phục dữ liệu khi bản gốc bị mất hoặc hỏng';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: sao lưu dữ liệu có mục đích chính nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Tập hợp hữu hạn các bước giải quyết một vấn đề';
    SET @A2 = N'Sao chép nội dung đã chọn';
    SET @A3 = N'Khôi phục dữ liệu khi bản gốc bị mất hoặc hỏng';
    SET @A4 = N'Là bộ nhớ khả biến, mất dữ liệu khi mất điện';
    SET @Dung = N'Khôi phục dữ liệu khi bản gốc bị mất hoặc hỏng';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Thuật toán là gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'TLS';
    SET @A2 = N'Dấu bằng (=)';
    SET @A3 = N'Định danh thiết bị trong mạng IP';
    SET @A4 = N'Tập hợp hữu hạn các bước giải quyết một vấn đề';
    SET @Dung = N'Tập hợp hữu hạn các bước giải quyết một vấn đề';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: thuật toán là gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'TLS';
    SET @A2 = N'Dấu bằng (=)';
    SET @A3 = N'Tập hợp hữu hạn các bước giải quyết một vấn đề';
    SET @A4 = N'Định danh thiết bị trong mạng IP';
    SET @Dung = N'Tập hợp hữu hạn các bước giải quyết một vấn đề';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, thuật toán là gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Lưu trữ giá trị được chương trình sử dụng';
    SET @A2 = N'Central Processing Unit';
    SET @A3 = N'Tập hợp hữu hạn các bước giải quyết một vấn đề';
    SET @A4 = N'Mã hóa hoặc khóa dữ liệu để đòi tiền chuộc';
    SET @Dung = N'Tập hợp hữu hạn các bước giải quyết một vấn đề';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? thuật toán là gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Phân giải tên miền thành địa chỉ IP';
    SET @A2 = N'Định dạng và trình bày giao diện trang web';
    SET @A3 = N'Định danh duy nhất mỗi bản ghi và không nhận giá trị NULL';
    SET @A4 = N'Tập hợp hữu hạn các bước giải quyết một vấn đề';
    SET @Dung = N'Tập hợp hữu hạn các bước giải quyết một vấn đề';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: thuật toán là gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Khôi phục dữ liệu khi bản gốc bị mất hoặc hỏng';
    SET @A2 = N'Microsoft Excel';
    SET @A3 = N'Tập hợp hữu hạn các bước giải quyết một vấn đề';
    SET @A4 = N'Mô tả cấu trúc nội dung trang web';
    SET @Dung = N'Tập hợp hữu hạn các bước giải quyết một vấn đề';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Biến trong lập trình dùng để làm gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Dấu bằng (=)';
    SET @A2 = N'Lưu trữ giá trị được chương trình sử dụng';
    SET @A3 = N'Là bộ nhớ khả biến, mất dữ liệu khi mất điện';
    SET @A4 = N'Bảo mật tài khoản bằng thêm một bước xác minh';
    SET @Dung = N'Lưu trữ giá trị được chương trình sử dụng';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: biến trong lập trình dùng để làm gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Lưu trữ giá trị được chương trình sử dụng';
    SET @A2 = N'Sao chép nội dung đã chọn';
    SET @A3 = N'Central Processing Unit';
    SET @A4 = N'Khôi phục dữ liệu khi bản gốc bị mất hoặc hỏng';
    SET @Dung = N'Lưu trữ giá trị được chương trình sử dụng';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, biến trong lập trình dùng để làm gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Lưu trữ giá trị được chương trình sử dụng';
    SET @A2 = N'Khôi phục dữ liệu khi bản gốc bị mất hoặc hỏng';
    SET @A3 = N'Là bộ nhớ khả biến, mất dữ liệu khi mất điện';
    SET @A4 = N'Định dạng và trình bày giao diện trang web';
    SET @Dung = N'Lưu trữ giá trị được chương trình sử dụng';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? biến trong lập trình dùng để làm gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Firmware hoặc chương trình ít thay đổi';
    SET @A2 = N'Lưu trữ giá trị được chương trình sử dụng';
    SET @A3 = N'Định danh thiết bị trong mạng IP';
    SET @A4 = N'Bảo mật tài khoản bằng thêm một bước xác minh';
    SET @Dung = N'Lưu trữ giá trị được chương trình sử dụng';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: biến trong lập trình dùng để làm gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Microsoft Excel';
    SET @A2 = N'Là bộ nhớ khả biến, mất dữ liệu khi mất điện';
    SET @A3 = N'Sao chép nội dung đã chọn';
    SET @A4 = N'Lưu trữ giá trị được chương trình sử dụng';
    SET @Dung = N'Lưu trữ giá trị được chương trình sử dụng';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'HTML chủ yếu dùng để làm gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Bảo mật tài khoản bằng thêm một bước xác minh';
    SET @A2 = N'Phân giải tên miền thành địa chỉ IP';
    SET @A3 = N'TLS';
    SET @A4 = N'Mô tả cấu trúc nội dung trang web';
    SET @Dung = N'Mô tả cấu trúc nội dung trang web';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: hTML chủ yếu dùng để làm gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Là bộ nhớ khả biến, mất dữ liệu khi mất điện';
    SET @A2 = N'Dán nội dung từ bộ nhớ tạm';
    SET @A3 = N'Mô tả cấu trúc nội dung trang web';
    SET @A4 = N'Định danh thiết bị trong mạng IP';
    SET @Dung = N'Mô tả cấu trúc nội dung trang web';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, hTML chủ yếu dùng để làm gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Mô tả cấu trúc nội dung trang web';
    SET @A2 = N'Sao chép nội dung đã chọn';
    SET @A3 = N'Firmware hoặc chương trình ít thay đổi';
    SET @A4 = N'Định danh thiết bị trong mạng IP';
    SET @Dung = N'Mô tả cấu trúc nội dung trang web';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? hTML chủ yếu dùng để làm gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Tập hợp hữu hạn các bước giải quyết một vấn đề';
    SET @A2 = N'Bảo mật tài khoản bằng thêm một bước xác minh';
    SET @A3 = N'Microsoft Excel';
    SET @A4 = N'Mô tả cấu trúc nội dung trang web';
    SET @Dung = N'Mô tả cấu trúc nội dung trang web';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: hTML chủ yếu dùng để làm gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Microsoft Excel';
    SET @A2 = N'TLS';
    SET @A3 = N'Định dạng và trình bày giao diện trang web';
    SET @A4 = N'Mô tả cấu trúc nội dung trang web';
    SET @Dung = N'Mô tả cấu trúc nội dung trang web';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'CSS chủ yếu dùng để làm gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Lưu trữ giá trị được chương trình sử dụng';
    SET @A2 = N'Định dạng và trình bày giao diện trang web';
    SET @A3 = N'Quản lý tài nguyên phần cứng và phần mềm';
    SET @A4 = N'TLS';
    SET @Dung = N'Định dạng và trình bày giao diện trang web';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: cSS chủ yếu dùng để làm gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Là bộ nhớ khả biến, mất dữ liệu khi mất điện';
    SET @A2 = N'Định dạng và trình bày giao diện trang web';
    SET @A3 = N'Định danh duy nhất mỗi bản ghi và không nhận giá trị NULL';
    SET @A4 = N'TLS';
    SET @Dung = N'Định dạng và trình bày giao diện trang web';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, cSS chủ yếu dùng để làm gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Là bộ nhớ khả biến, mất dữ liệu khi mất điện';
    SET @A2 = N'Microsoft Excel';
    SET @A3 = N'Bảo mật tài khoản bằng thêm một bước xác minh';
    SET @A4 = N'Định dạng và trình bày giao diện trang web';
    SET @Dung = N'Định dạng và trình bày giao diện trang web';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? cSS chủ yếu dùng để làm gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Định dạng và trình bày giao diện trang web';
    SET @A2 = N'Dán nội dung từ bộ nhớ tạm';
    SET @A3 = N'Bảo mật tài khoản bằng thêm một bước xác minh';
    SET @A4 = N'Quản lý tài nguyên phần cứng và phần mềm';
    SET @Dung = N'Định dạng và trình bày giao diện trang web';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: cSS chủ yếu dùng để làm gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Khôi phục dữ liệu khi bản gốc bị mất hoặc hỏng';
    SET @A2 = N'Bảo mật tài khoản bằng thêm một bước xác minh';
    SET @A3 = N'Mô tả cấu trúc nội dung trang web';
    SET @A4 = N'Định dạng và trình bày giao diện trang web';
    SET @Dung = N'Định dạng và trình bày giao diện trang web';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'SQL được sử dụng chủ yếu để làm gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Định danh duy nhất mỗi bản ghi và không nhận giá trị NULL';
    SET @A2 = N'Truy vấn và thao tác với cơ sở dữ liệu quan hệ';
    SET @A3 = N'Định danh thiết bị trong mạng IP';
    SET @A4 = N'Central Processing Unit';
    SET @Dung = N'Truy vấn và thao tác với cơ sở dữ liệu quan hệ';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: sQL được sử dụng chủ yếu để làm gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Định danh thiết bị trong mạng IP';
    SET @A2 = N'Tập hợp hữu hạn các bước giải quyết một vấn đề';
    SET @A3 = N'TLS';
    SET @A4 = N'Truy vấn và thao tác với cơ sở dữ liệu quan hệ';
    SET @Dung = N'Truy vấn và thao tác với cơ sở dữ liệu quan hệ';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, sQL được sử dụng chủ yếu để làm gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Định dạng và trình bày giao diện trang web';
    SET @A2 = N'Truy vấn và thao tác với cơ sở dữ liệu quan hệ';
    SET @A3 = N'Central Processing Unit';
    SET @A4 = N'Định danh thiết bị trong mạng IP';
    SET @Dung = N'Truy vấn và thao tác với cơ sở dữ liệu quan hệ';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? sQL được sử dụng chủ yếu để làm gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Truy vấn và thao tác với cơ sở dữ liệu quan hệ';
    SET @A2 = N'Dấu bằng (=)';
    SET @A3 = N'Phân giải tên miền thành địa chỉ IP';
    SET @A4 = N'Lưu trữ giá trị được chương trình sử dụng';
    SET @Dung = N'Truy vấn và thao tác với cơ sở dữ liệu quan hệ';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: sQL được sử dụng chủ yếu để làm gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Truy vấn và thao tác với cơ sở dữ liệu quan hệ';
    SET @A2 = N'Mã hóa hoặc khóa dữ liệu để đòi tiền chuộc';
    SET @A3 = N'Là bộ nhớ khả biến, mất dữ liệu khi mất điện';
    SET @A4 = N'Quản lý tài nguyên phần cứng và phần mềm';
    SET @Dung = N'Truy vấn và thao tác với cơ sở dữ liệu quan hệ';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Khóa chính trong cơ sở dữ liệu có đặc điểm nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Firmware hoặc chương trình ít thay đổi';
    SET @A2 = N'Mã hóa hoặc khóa dữ liệu để đòi tiền chuộc';
    SET @A3 = N'Định danh duy nhất mỗi bản ghi và không nhận giá trị NULL';
    SET @A4 = N'Định dạng và trình bày giao diện trang web';
    SET @Dung = N'Định danh duy nhất mỗi bản ghi và không nhận giá trị NULL';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: khóa chính trong cơ sở dữ liệu có đặc điểm nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Tập hợp hữu hạn các bước giải quyết một vấn đề';
    SET @A2 = N'Truy vấn và thao tác với cơ sở dữ liệu quan hệ';
    SET @A3 = N'Định danh duy nhất mỗi bản ghi và không nhận giá trị NULL';
    SET @A4 = N'Dấu bằng (=)';
    SET @Dung = N'Định danh duy nhất mỗi bản ghi và không nhận giá trị NULL';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, khóa chính trong cơ sở dữ liệu có đặc điểm nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Là bộ nhớ khả biến, mất dữ liệu khi mất điện';
    SET @A2 = N'Central Processing Unit';
    SET @A3 = N'Dán nội dung từ bộ nhớ tạm';
    SET @A4 = N'Định danh duy nhất mỗi bản ghi và không nhận giá trị NULL';
    SET @Dung = N'Định danh duy nhất mỗi bản ghi và không nhận giá trị NULL';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? khóa chính trong cơ sở dữ liệu có đặc điểm nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Firmware hoặc chương trình ít thay đổi';
    SET @A2 = N'Định danh duy nhất mỗi bản ghi và không nhận giá trị NULL';
    SET @A3 = N'Sao chép nội dung đã chọn';
    SET @A4 = N'Định danh thiết bị trong mạng IP';
    SET @Dung = N'Định danh duy nhất mỗi bản ghi và không nhận giá trị NULL';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Tin học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Tin học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: khóa chính trong cơ sở dữ liệu có đặc điểm nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Định danh duy nhất mỗi bản ghi và không nhận giá trị NULL';
    SET @A2 = N'Firmware hoặc chương trình ít thay đổi';
    SET @A3 = N'Truy vấn và thao tác với cơ sở dữ liệu quan hệ';
    SET @A4 = N'Quản lý tài nguyên phần cứng và phần mềm';
    SET @Dung = N'Định danh duy nhất mỗi bản ghi và không nhận giá trị NULL';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Tổng ba góc trong một tam giác Euclid bằng bao nhiêu?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'180 độ';
    SET @A2 = N'32';
    SET @A3 = N'366 ngày';
    SET @A4 = N'5';
    SET @Dung = N'180 độ';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: tổng ba góc trong một tam giác Euclid bằng bao nhiêu?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'180 độ';
    SET @A2 = N'32';
    SET @A3 = N'366 ngày';
    SET @A4 = N'3,14';
    SET @Dung = N'180 độ';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, tổng ba góc trong một tam giác Euclid bằng bao nhiêu?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'3,14';
    SET @A2 = N'25 cm vuông';
    SET @A3 = N'180 độ';
    SET @A4 = N'Chiều dài nhân chiều rộng';
    SET @Dung = N'180 độ';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? tổng ba góc trong một tam giác Euclid bằng bao nhiêu?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'2 nhân pi nhân bán kính';
    SET @A2 = N'180 độ';
    SET @A3 = N'25 cm vuông';
    SET @A4 = N'6 mặt';
    SET @Dung = N'180 độ';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: tổng ba góc trong một tam giác Euclid bằng bao nhiêu?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'25 phần trăm';
    SET @A2 = N'180 độ';
    SET @A3 = N'Đúng hai ước dương';
    SET @A4 = N'Pi nhân bình phương bán kính';
    SET @Dung = N'180 độ';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Số nguyên tố là số tự nhiên lớn hơn 1 có bao nhiêu ước dương?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'180 độ';
    SET @A2 = N'90 độ';
    SET @A3 = N'3600 giây';
    SET @A4 = N'Đúng hai ước dương';
    SET @Dung = N'Đúng hai ước dương';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: số nguyên tố là số tự nhiên lớn hơn 1 có bao nhiêu ước dương?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'2 nhân pi nhân bán kính';
    SET @A2 = N'3600 giây';
    SET @A3 = N'6';
    SET @A4 = N'Đúng hai ước dương';
    SET @Dung = N'Đúng hai ước dương';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, số nguyên tố là số tự nhiên lớn hơn 1 có bao nhiêu ước dương?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'32';
    SET @A2 = N'7';
    SET @A3 = N'25 cm vuông';
    SET @A4 = N'Đúng hai ước dương';
    SET @Dung = N'Đúng hai ước dương';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? số nguyên tố là số tự nhiên lớn hơn 1 có bao nhiêu ước dương?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Đúng hai ước dương';
    SET @A2 = N'3,14';
    SET @A3 = N'6';
    SET @A4 = N'366 ngày';
    SET @Dung = N'Đúng hai ước dương';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: số nguyên tố là số tự nhiên lớn hơn 1 có bao nhiêu ước dương?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Đúng hai ước dương';
    SET @A2 = N'90 độ';
    SET @A3 = N'Pi nhân bình phương bán kính';
    SET @A4 = N'7';
    SET @Dung = N'Đúng hai ước dương';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Giá trị của 2 mũ 5 là bao nhiêu?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Chiều dài nhân chiều rộng';
    SET @A2 = N'32';
    SET @A3 = N'25 cm vuông';
    SET @A4 = N'25 phần trăm';
    SET @Dung = N'32';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: giá trị của 2 mũ 5 là bao nhiêu?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'6';
    SET @A2 = N'3,14';
    SET @A3 = N'32';
    SET @A4 = N'7';
    SET @Dung = N'32';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, giá trị của 2 mũ 5 là bao nhiêu?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'5';
    SET @A2 = N'180 độ';
    SET @A3 = N'2 nhân pi nhân bán kính';
    SET @A4 = N'32';
    SET @Dung = N'32';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? giá trị của 2 mũ 5 là bao nhiêu?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'12';
    SET @A2 = N'32';
    SET @A3 = N'5';
    SET @A4 = N'Pi nhân bình phương bán kính';
    SET @Dung = N'32';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: giá trị của 2 mũ 5 là bao nhiêu?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'366 ngày';
    SET @A2 = N'25 phần trăm';
    SET @A3 = N'2 nhân pi nhân bán kính';
    SET @A4 = N'32';
    SET @Dung = N'32';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Căn bậc hai số học của 144 là bao nhiêu?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'9';
    SET @A2 = N'12';
    SET @A3 = N'3,14';
    SET @A4 = N'90 độ';
    SET @Dung = N'12';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: căn bậc hai số học của 144 là bao nhiêu?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'90 độ';
    SET @A2 = N'Chiều dài nhân chiều rộng';
    SET @A3 = N'55';
    SET @A4 = N'12';
    SET @Dung = N'12';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, căn bậc hai số học của 144 là bao nhiêu?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'15';
    SET @A2 = N'2 nhân pi nhân bán kính';
    SET @A3 = N'12';
    SET @A4 = N'6 mặt';
    SET @Dung = N'12';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? căn bậc hai số học của 144 là bao nhiêu?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'5';
    SET @A2 = N'6 mặt';
    SET @A3 = N'12';
    SET @A4 = N'7';
    SET @Dung = N'12';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: căn bậc hai số học của 144 là bao nhiêu?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'180 độ';
    SET @A2 = N'12';
    SET @A3 = N'366 ngày';
    SET @A4 = N'6';
    SET @Dung = N'12';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Số Pi gần đúng đến hai chữ số thập phân là bao nhiêu?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'7';
    SET @A2 = N'3,14';
    SET @A3 = N'Chiều dài nhân chiều rộng';
    SET @A4 = N'6';
    SET @Dung = N'3,14';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: số Pi gần đúng đến hai chữ số thập phân là bao nhiêu?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'3,14';
    SET @A2 = N'366 ngày';
    SET @A3 = N'55';
    SET @A4 = N'25 phần trăm';
    SET @Dung = N'3,14';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, số Pi gần đúng đến hai chữ số thập phân là bao nhiêu?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'32';
    SET @A2 = N'7';
    SET @A3 = N'Pi nhân bình phương bán kính';
    SET @A4 = N'3,14';
    SET @Dung = N'3,14';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? số Pi gần đúng đến hai chữ số thập phân là bao nhiêu?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Đúng hai ước dương';
    SET @A2 = N'180 độ';
    SET @A3 = N'3,14';
    SET @A4 = N'32';
    SET @Dung = N'3,14';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: số Pi gần đúng đến hai chữ số thập phân là bao nhiêu?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'12';
    SET @A2 = N'Chiều dài nhân chiều rộng';
    SET @A3 = N'3600 giây';
    SET @A4 = N'3,14';
    SET @Dung = N'3,14';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Diện tích hình chữ nhật được tính bằng công thức nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'90 độ';
    SET @A2 = N'9';
    SET @A3 = N'2 nhân pi nhân bán kính';
    SET @A4 = N'Chiều dài nhân chiều rộng';
    SET @Dung = N'Chiều dài nhân chiều rộng';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: diện tích hình chữ nhật được tính bằng công thức nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'180 độ';
    SET @A2 = N'6 mặt';
    SET @A3 = N'12';
    SET @A4 = N'Chiều dài nhân chiều rộng';
    SET @Dung = N'Chiều dài nhân chiều rộng';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, diện tích hình chữ nhật được tính bằng công thức nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'90 độ';
    SET @A2 = N'Chiều dài nhân chiều rộng';
    SET @A3 = N'25 cm vuông';
    SET @A4 = N'12';
    SET @Dung = N'Chiều dài nhân chiều rộng';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? diện tích hình chữ nhật được tính bằng công thức nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'5';
    SET @A2 = N'Chiều dài nhân chiều rộng';
    SET @A3 = N'3600 giây';
    SET @A4 = N'9';
    SET @Dung = N'Chiều dài nhân chiều rộng';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: diện tích hình chữ nhật được tính bằng công thức nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Chiều dài nhân chiều rộng';
    SET @A2 = N'3,14';
    SET @A3 = N'90 độ';
    SET @A4 = N'25 phần trăm';
    SET @Dung = N'Chiều dài nhân chiều rộng';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chu vi hình tròn được tính theo công thức nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'180 độ';
    SET @A2 = N'3600 giây';
    SET @A3 = N'25 phần trăm';
    SET @A4 = N'2 nhân pi nhân bán kính';
    SET @Dung = N'2 nhân pi nhân bán kính';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: chu vi hình tròn được tính theo công thức nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'12';
    SET @A2 = N'2 nhân pi nhân bán kính';
    SET @A3 = N'5';
    SET @A4 = N'3,14';
    SET @Dung = N'2 nhân pi nhân bán kính';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, chu vi hình tròn được tính theo công thức nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'180 độ';
    SET @A2 = N'55';
    SET @A3 = N'9';
    SET @A4 = N'2 nhân pi nhân bán kính';
    SET @Dung = N'2 nhân pi nhân bán kính';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? chu vi hình tròn được tính theo công thức nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'2 nhân pi nhân bán kính';
    SET @A2 = N'15';
    SET @A3 = N'366 ngày';
    SET @A4 = N'25 cm vuông';
    SET @Dung = N'2 nhân pi nhân bán kính';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: chu vi hình tròn được tính theo công thức nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'2 nhân pi nhân bán kính';
    SET @A2 = N'55';
    SET @A3 = N'180 độ';
    SET @A4 = N'90 độ';
    SET @Dung = N'2 nhân pi nhân bán kính';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Diện tích hình tròn được tính theo công thức nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Pi nhân bình phương bán kính';
    SET @A2 = N'6 mặt';
    SET @A3 = N'6';
    SET @A4 = N'9';
    SET @Dung = N'Pi nhân bình phương bán kính';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: diện tích hình tròn được tính theo công thức nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Đúng hai ước dương';
    SET @A2 = N'12';
    SET @A3 = N'Pi nhân bình phương bán kính';
    SET @A4 = N'90 độ';
    SET @Dung = N'Pi nhân bình phương bán kính';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, diện tích hình tròn được tính theo công thức nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Chiều dài nhân chiều rộng';
    SET @A2 = N'90 độ';
    SET @A3 = N'Pi nhân bình phương bán kính';
    SET @A4 = N'6 mặt';
    SET @Dung = N'Pi nhân bình phương bán kính';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? diện tích hình tròn được tính theo công thức nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'25 phần trăm';
    SET @A2 = N'5';
    SET @A3 = N'180 độ';
    SET @A4 = N'Pi nhân bình phương bán kính';
    SET @Dung = N'Pi nhân bình phương bán kính';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: diện tích hình tròn được tính theo công thức nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'25 phần trăm';
    SET @A2 = N'7';
    SET @A3 = N'Pi nhân bình phương bán kính';
    SET @A4 = N'3600 giây';
    SET @Dung = N'Pi nhân bình phương bán kính';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Một giờ có bao nhiêu giây?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'32';
    SET @A2 = N'55';
    SET @A3 = N'9';
    SET @A4 = N'3600 giây';
    SET @Dung = N'3600 giây';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: một giờ có bao nhiêu giây?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'12';
    SET @A2 = N'3600 giây';
    SET @A3 = N'6 mặt';
    SET @A4 = N'6';
    SET @Dung = N'3600 giây';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, một giờ có bao nhiêu giây?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'90 độ';
    SET @A2 = N'3600 giây';
    SET @A3 = N'180 độ';
    SET @A4 = N'15';
    SET @Dung = N'3600 giây';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? một giờ có bao nhiêu giây?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'3600 giây';
    SET @A2 = N'15';
    SET @A3 = N'3,14';
    SET @A4 = N'7';
    SET @Dung = N'3600 giây';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: một giờ có bao nhiêu giây?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'366 ngày';
    SET @A2 = N'55';
    SET @A3 = N'2 nhân pi nhân bán kính';
    SET @A4 = N'3600 giây';
    SET @Dung = N'3600 giây';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phân số 1/4 tương ứng với bao nhiêu phần trăm?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'3,14';
    SET @A2 = N'Chiều dài nhân chiều rộng';
    SET @A3 = N'25 phần trăm';
    SET @A4 = N'7';
    SET @Dung = N'25 phần trăm';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: phân số 1/4 tương ứng với bao nhiêu phần trăm?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'25 phần trăm';
    SET @A2 = N'25 cm vuông';
    SET @A3 = N'9';
    SET @A4 = N'3600 giây';
    SET @Dung = N'25 phần trăm';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, phân số 1/4 tương ứng với bao nhiêu phần trăm?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'25 phần trăm';
    SET @A2 = N'2 nhân pi nhân bán kính';
    SET @A3 = N'5';
    SET @A4 = N'6 mặt';
    SET @Dung = N'25 phần trăm';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? phân số 1/4 tương ứng với bao nhiêu phần trăm?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'6 mặt';
    SET @A2 = N'90 độ';
    SET @A3 = N'Đúng hai ước dương';
    SET @A4 = N'25 phần trăm';
    SET @Dung = N'25 phần trăm';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: phân số 1/4 tương ứng với bao nhiêu phần trăm?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'15';
    SET @A2 = N'Đúng hai ước dương';
    SET @A3 = N'12';
    SET @A4 = N'25 phần trăm';
    SET @Dung = N'25 phần trăm';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trung bình cộng của 4, 6 và 8 là bao nhiêu?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Pi nhân bình phương bán kính';
    SET @A2 = N'90 độ';
    SET @A3 = N'3600 giây';
    SET @A4 = N'6';
    SET @Dung = N'6';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: trung bình cộng của 4, 6 và 8 là bao nhiêu?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'3,14';
    SET @A2 = N'3600 giây';
    SET @A3 = N'6';
    SET @A4 = N'15';
    SET @Dung = N'6';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, trung bình cộng của 4, 6 và 8 là bao nhiêu?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'6 mặt';
    SET @A2 = N'6';
    SET @A3 = N'3600 giây';
    SET @A4 = N'7';
    SET @Dung = N'6';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? trung bình cộng của 4, 6 và 8 là bao nhiêu?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'6';
    SET @A2 = N'12';
    SET @A3 = N'180 độ';
    SET @A4 = N'3,14';
    SET @Dung = N'6';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: trung bình cộng của 4, 6 và 8 là bao nhiêu?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'32';
    SET @A2 = N'6';
    SET @A3 = N'Chiều dài nhân chiều rộng';
    SET @A4 = N'5';
    SET @Dung = N'6';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Số đối của -9 là số nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'9';
    SET @A2 = N'2 nhân pi nhân bán kính';
    SET @A3 = N'12';
    SET @A4 = N'6 mặt';
    SET @Dung = N'9';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: số đối của -9 là số nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'2 nhân pi nhân bán kính';
    SET @A2 = N'5';
    SET @A3 = N'9';
    SET @A4 = N'Pi nhân bình phương bán kính';
    SET @Dung = N'9';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, số đối của -9 là số nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'55';
    SET @A2 = N'15';
    SET @A3 = N'9';
    SET @A4 = N'90 độ';
    SET @Dung = N'9';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? số đối của -9 là số nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Pi nhân bình phương bán kính';
    SET @A2 = N'9';
    SET @A3 = N'6 mặt';
    SET @A4 = N'25 cm vuông';
    SET @Dung = N'9';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: số đối của -9 là số nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Chiều dài nhân chiều rộng';
    SET @A2 = N'9';
    SET @A3 = N'7';
    SET @A4 = N'2 nhân pi nhân bán kính';
    SET @Dung = N'9';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Giá trị tuyệt đối của -15 là bao nhiêu?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'15';
    SET @A2 = N'366 ngày';
    SET @A3 = N'9';
    SET @A4 = N'5';
    SET @Dung = N'15';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: giá trị tuyệt đối của -15 là bao nhiêu?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'6 mặt';
    SET @A2 = N'2 nhân pi nhân bán kính';
    SET @A3 = N'15';
    SET @A4 = N'55';
    SET @Dung = N'15';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, giá trị tuyệt đối của -15 là bao nhiêu?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'25 cm vuông';
    SET @A2 = N'7';
    SET @A3 = N'15';
    SET @A4 = N'32';
    SET @Dung = N'15';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? giá trị tuyệt đối của -15 là bao nhiêu?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'15';
    SET @A2 = N'12';
    SET @A3 = N'6';
    SET @A4 = N'90 độ';
    SET @Dung = N'15';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: giá trị tuyệt đối của -15 là bao nhiêu?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Chiều dài nhân chiều rộng';
    SET @A2 = N'2 nhân pi nhân bán kính';
    SET @A3 = N'25 cm vuông';
    SET @A4 = N'15';
    SET @Dung = N'15';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Nếu x + 7 = 12 thì x bằng bao nhiêu?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Chiều dài nhân chiều rộng';
    SET @A2 = N'5';
    SET @A3 = N'55';
    SET @A4 = N'Pi nhân bình phương bán kính';
    SET @Dung = N'5';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: nếu x + 7 = 12 thì x bằng bao nhiêu?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'32';
    SET @A2 = N'366 ngày';
    SET @A3 = N'5';
    SET @A4 = N'55';
    SET @Dung = N'5';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, nếu x + 7 = 12 thì x bằng bao nhiêu?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'55';
    SET @A2 = N'5';
    SET @A3 = N'25 phần trăm';
    SET @A4 = N'3,14';
    SET @Dung = N'5';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? nếu x + 7 = 12 thì x bằng bao nhiêu?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Đúng hai ước dương';
    SET @A2 = N'3600 giây';
    SET @A3 = N'2 nhân pi nhân bán kính';
    SET @A4 = N'5';
    SET @Dung = N'5';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: nếu x + 7 = 12 thì x bằng bao nhiêu?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'5';
    SET @A2 = N'25 phần trăm';
    SET @A3 = N'90 độ';
    SET @A4 = N'Đúng hai ước dương';
    SET @Dung = N'5';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Nếu 3x = 21 thì x bằng bao nhiêu?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'32';
    SET @A2 = N'7';
    SET @A3 = N'5';
    SET @A4 = N'366 ngày';
    SET @Dung = N'7';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: nếu 3x = 21 thì x bằng bao nhiêu?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'25 cm vuông';
    SET @A2 = N'7';
    SET @A3 = N'5';
    SET @A4 = N'3600 giây';
    SET @Dung = N'7';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, nếu 3x = 21 thì x bằng bao nhiêu?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'9';
    SET @A2 = N'7';
    SET @A3 = N'5';
    SET @A4 = N'3,14';
    SET @Dung = N'7';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? nếu 3x = 21 thì x bằng bao nhiêu?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'5';
    SET @A2 = N'180 độ';
    SET @A3 = N'7';
    SET @A4 = N'Pi nhân bình phương bán kính';
    SET @Dung = N'7';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: nếu 3x = 21 thì x bằng bao nhiêu?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'366 ngày';
    SET @A2 = N'12';
    SET @A3 = N'7';
    SET @A4 = N'90 độ';
    SET @Dung = N'7';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Một hình vuông có cạnh 5 cm thì diện tích bằng bao nhiêu?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'12';
    SET @A2 = N'3,14';
    SET @A3 = N'2 nhân pi nhân bán kính';
    SET @A4 = N'25 cm vuông';
    SET @Dung = N'25 cm vuông';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: một hình vuông có cạnh 5 cm thì diện tích bằng bao nhiêu?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'6';
    SET @A2 = N'55';
    SET @A3 = N'180 độ';
    SET @A4 = N'25 cm vuông';
    SET @Dung = N'25 cm vuông';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, một hình vuông có cạnh 5 cm thì diện tích bằng bao nhiêu?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Pi nhân bình phương bán kính';
    SET @A2 = N'25 cm vuông';
    SET @A3 = N'366 ngày';
    SET @A4 = N'9';
    SET @Dung = N'25 cm vuông';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? một hình vuông có cạnh 5 cm thì diện tích bằng bao nhiêu?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'9';
    SET @A2 = N'7';
    SET @A3 = N'25 cm vuông';
    SET @A4 = N'15';
    SET @Dung = N'25 cm vuông';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: một hình vuông có cạnh 5 cm thì diện tích bằng bao nhiêu?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'25 cm vuông';
    SET @A2 = N'Chiều dài nhân chiều rộng';
    SET @A3 = N'3,14';
    SET @A4 = N'9';
    SET @Dung = N'25 cm vuông';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Một hình lập phương có bao nhiêu mặt?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'9';
    SET @A2 = N'6 mặt';
    SET @A3 = N'90 độ';
    SET @A4 = N'25 phần trăm';
    SET @Dung = N'6 mặt';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: một hình lập phương có bao nhiêu mặt?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'3,14';
    SET @A2 = N'Chiều dài nhân chiều rộng';
    SET @A3 = N'6 mặt';
    SET @A4 = N'Đúng hai ước dương';
    SET @Dung = N'6 mặt';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, một hình lập phương có bao nhiêu mặt?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'3600 giây';
    SET @A2 = N'5';
    SET @A3 = N'9';
    SET @A4 = N'6 mặt';
    SET @Dung = N'6 mặt';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? một hình lập phương có bao nhiêu mặt?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Chiều dài nhân chiều rộng';
    SET @A2 = N'32';
    SET @A3 = N'Pi nhân bình phương bán kính';
    SET @A4 = N'6 mặt';
    SET @Dung = N'6 mặt';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: một hình lập phương có bao nhiêu mặt?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Chiều dài nhân chiều rộng';
    SET @A2 = N'7';
    SET @A3 = N'3600 giây';
    SET @A4 = N'6 mặt';
    SET @Dung = N'6 mặt';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Tổng các số từ 1 đến 10 bằng bao nhiêu?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'55';
    SET @A2 = N'12';
    SET @A3 = N'32';
    SET @A4 = N'6 mặt';
    SET @Dung = N'55';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: tổng các số từ 1 đến 10 bằng bao nhiêu?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'25 cm vuông';
    SET @A2 = N'55';
    SET @A3 = N'25 phần trăm';
    SET @A4 = N'15';
    SET @Dung = N'55';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, tổng các số từ 1 đến 10 bằng bao nhiêu?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'9';
    SET @A2 = N'25 cm vuông';
    SET @A3 = N'32';
    SET @A4 = N'55';
    SET @Dung = N'55';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? tổng các số từ 1 đến 10 bằng bao nhiêu?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'6';
    SET @A2 = N'55';
    SET @A3 = N'Pi nhân bình phương bán kính';
    SET @A4 = N'9';
    SET @Dung = N'55';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: tổng các số từ 1 đến 10 bằng bao nhiêu?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'55';
    SET @A2 = N'12';
    SET @A3 = N'Chiều dài nhân chiều rộng';
    SET @A4 = N'366 ngày';
    SET @Dung = N'55';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Góc vuông có số đo bao nhiêu độ?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'55';
    SET @A2 = N'12';
    SET @A3 = N'90 độ';
    SET @A4 = N'366 ngày';
    SET @Dung = N'90 độ';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: góc vuông có số đo bao nhiêu độ?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Chiều dài nhân chiều rộng';
    SET @A2 = N'Đúng hai ước dương';
    SET @A3 = N'2 nhân pi nhân bán kính';
    SET @A4 = N'90 độ';
    SET @Dung = N'90 độ';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, góc vuông có số đo bao nhiêu độ?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'7';
    SET @A2 = N'90 độ';
    SET @A3 = N'Đúng hai ước dương';
    SET @A4 = N'25 cm vuông';
    SET @Dung = N'90 độ';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? góc vuông có số đo bao nhiêu độ?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'90 độ';
    SET @A2 = N'180 độ';
    SET @A3 = N'366 ngày';
    SET @A4 = N'5';
    SET @Dung = N'90 độ';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: góc vuông có số đo bao nhiêu độ?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'366 ngày';
    SET @A2 = N'Chiều dài nhân chiều rộng';
    SET @A3 = N'90 độ';
    SET @A4 = N'2 nhân pi nhân bán kính';
    SET @Dung = N'90 độ';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Một năm nhuận theo lịch Gregory có bao nhiêu ngày?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'90 độ';
    SET @A2 = N'2 nhân pi nhân bán kính';
    SET @A3 = N'366 ngày';
    SET @A4 = N'12';
    SET @Dung = N'366 ngày';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: một năm nhuận theo lịch Gregory có bao nhiêu ngày?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'25 phần trăm';
    SET @A2 = N'Chiều dài nhân chiều rộng';
    SET @A3 = N'12';
    SET @A4 = N'366 ngày';
    SET @Dung = N'366 ngày';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, một năm nhuận theo lịch Gregory có bao nhiêu ngày?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Chiều dài nhân chiều rộng';
    SET @A2 = N'366 ngày';
    SET @A3 = N'12';
    SET @A4 = N'55';
    SET @Dung = N'366 ngày';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? một năm nhuận theo lịch Gregory có bao nhiêu ngày?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'5';
    SET @A2 = N'Pi nhân bình phương bán kính';
    SET @A3 = N'3600 giây';
    SET @A4 = N'366 ngày';
    SET @Dung = N'366 ngày';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Toán học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Toán học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: một năm nhuận theo lịch Gregory có bao nhiêu ngày?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Chiều dài nhân chiều rộng';
    SET @A2 = N'366 ngày';
    SET @A3 = N'3600 giây';
    SET @A4 = N'7';
    SET @Dung = N'366 ngày';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Tuyên ngôn Độc lập của Việt Nam được Chủ tịch Hồ Chí Minh đọc ngày nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Năm 1930';
    SET @A2 = N'Ngày 2 tháng 9 năm 1945';
    SET @A3 = N'Nhà Lý';
    SET @A4 = N'Năm 1885';
    SET @Dung = N'Ngày 2 tháng 9 năm 1945';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: tuyên ngôn Độc lập của Việt Nam được Chủ tịch Hồ Chí Minh đọc ngày nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Ngày 30 tháng 4 năm 1975';
    SET @A2 = N'Năm 1954';
    SET @A3 = N'Ngày 2 tháng 9 năm 1945';
    SET @A4 = N'Nguyễn Huệ (Quang Trung)';
    SET @Dung = N'Ngày 2 tháng 9 năm 1945';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, tuyên ngôn Độc lập của Việt Nam được Chủ tịch Hồ Chí Minh đọc ngày nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Năm 1885';
    SET @A2 = N'Nguyễn Huệ (Quang Trung)';
    SET @A3 = N'Ngô Quyền';
    SET @A4 = N'Ngày 2 tháng 9 năm 1945';
    SET @Dung = N'Ngày 2 tháng 9 năm 1945';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? tuyên ngôn Độc lập của Việt Nam được Chủ tịch Hồ Chí Minh đọc ngày nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Bà Triệu';
    SET @A2 = N'Ngày 2 tháng 9 năm 1945';
    SET @A3 = N'Thế kỷ XIII';
    SET @A4 = N'Phong trào Tây Sơn';
    SET @Dung = N'Ngày 2 tháng 9 năm 1945';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: tuyên ngôn Độc lập của Việt Nam được Chủ tịch Hồ Chí Minh đọc ngày nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Lý Thánh Tông';
    SET @A2 = N'Ngày 2 tháng 9 năm 1945';
    SET @A3 = N'Nhà Lý';
    SET @A4 = N'An Dương Vương';
    SET @Dung = N'Ngày 2 tháng 9 năm 1945';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chiến thắng Điện Biên Phủ diễn ra năm nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Năm 1954';
    SET @A2 = N'Năm 1885';
    SET @A3 = N'Lê Lợi';
    SET @A4 = N'Nguyễn Huệ (Quang Trung)';
    SET @Dung = N'Năm 1954';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: chiến thắng Điện Biên Phủ diễn ra năm nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Nhà Lý';
    SET @A2 = N'Năm 1954';
    SET @A3 = N'Thế kỷ XIII';
    SET @A4 = N'Phong trào Tây Sơn';
    SET @Dung = N'Năm 1954';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, chiến thắng Điện Biên Phủ diễn ra năm nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Năm 1930';
    SET @A2 = N'Nhà Lý';
    SET @A3 = N'Lý Thánh Tông';
    SET @A4 = N'Năm 1954';
    SET @Dung = N'Năm 1954';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? chiến thắng Điện Biên Phủ diễn ra năm nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Nguyễn Huệ (Quang Trung)';
    SET @A2 = N'Ngày 30 tháng 4 năm 1975';
    SET @A3 = N'Năm 1954';
    SET @A4 = N'Phong trào Tây Sơn';
    SET @Dung = N'Năm 1954';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: chiến thắng Điện Biên Phủ diễn ra năm nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Ngô Quyền';
    SET @A2 = N'Lê Lợi';
    SET @A3 = N'Năm 1930';
    SET @A4 = N'Năm 1954';
    SET @Dung = N'Năm 1954';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Hiệp định Genève về Đông Dương được ký năm nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Lê Lợi';
    SET @A2 = N'Năm 1954';
    SET @A3 = N'Năm 1885';
    SET @A4 = N'Ngô Quyền';
    SET @Dung = N'Năm 1954';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: hiệp định Genève về Đông Dương được ký năm nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Năm 1930';
    SET @A2 = N'Năm 1954';
    SET @A3 = N'Lý Thánh Tông';
    SET @A4 = N'Thế kỷ XIII';
    SET @Dung = N'Năm 1954';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, hiệp định Genève về Đông Dương được ký năm nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Ngày 2 tháng 9 năm 1945';
    SET @A2 = N'Nhà Lý';
    SET @A3 = N'Năm 1954';
    SET @A4 = N'Ngày 30 tháng 4 năm 1975';
    SET @Dung = N'Năm 1954';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? hiệp định Genève về Đông Dương được ký năm nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Ngày 2 tháng 9 năm 1945';
    SET @A2 = N'Nhà Lý';
    SET @A3 = N'Năm 1885';
    SET @A4 = N'Năm 1954';
    SET @Dung = N'Năm 1954';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: hiệp định Genève về Đông Dương được ký năm nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'An Dương Vương';
    SET @A2 = N'Năm 1885';
    SET @A3 = N'Năm 1930';
    SET @A4 = N'Năm 1954';
    SET @Dung = N'Năm 1954';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chiến dịch Hồ Chí Minh kết thúc vào ngày nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Ngày 30 tháng 4 năm 1975';
    SET @A2 = N'Nhà Lý';
    SET @A3 = N'Lê Lợi';
    SET @A4 = N'An Dương Vương';
    SET @Dung = N'Ngày 30 tháng 4 năm 1975';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: chiến dịch Hồ Chí Minh kết thúc vào ngày nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Bà Triệu';
    SET @A2 = N'Nhà Lý';
    SET @A3 = N'Ngày 30 tháng 4 năm 1975';
    SET @A4 = N'Gia Long';
    SET @Dung = N'Ngày 30 tháng 4 năm 1975';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, chiến dịch Hồ Chí Minh kết thúc vào ngày nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Nguyễn Huệ (Quang Trung)';
    SET @A2 = N'Năm 1954';
    SET @A3 = N'Ngày 30 tháng 4 năm 1975';
    SET @A4 = N'Lê Lợi';
    SET @Dung = N'Ngày 30 tháng 4 năm 1975';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? chiến dịch Hồ Chí Minh kết thúc vào ngày nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Thế kỷ XIII';
    SET @A2 = N'Năm 1930';
    SET @A3 = N'Ngày 2 tháng 9 năm 1945';
    SET @A4 = N'Ngày 30 tháng 4 năm 1975';
    SET @Dung = N'Ngày 30 tháng 4 năm 1975';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: chiến dịch Hồ Chí Minh kết thúc vào ngày nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Bà Triệu';
    SET @A2 = N'Ngày 30 tháng 4 năm 1975';
    SET @A3 = N'Chủ tịch Hồ Chí Minh';
    SET @A4 = N'Lý Thánh Tông';
    SET @Dung = N'Ngày 30 tháng 4 năm 1975';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Ai là người lãnh đạo cuộc khởi nghĩa Lam Sơn?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Nhà Lý';
    SET @A2 = N'Nhà Lý';
    SET @A3 = N'Năm 1945';
    SET @A4 = N'Lê Lợi';
    SET @Dung = N'Lê Lợi';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: ai là người lãnh đạo cuộc khởi nghĩa Lam Sơn?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Năm 1945';
    SET @A2 = N'Lê Lợi';
    SET @A3 = N'Ngô Quyền';
    SET @A4 = N'Thế kỷ XIII';
    SET @Dung = N'Lê Lợi';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, ai là người lãnh đạo cuộc khởi nghĩa Lam Sơn?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Nhà Lý';
    SET @A2 = N'Lê Lợi';
    SET @A3 = N'Nguyễn Huệ (Quang Trung)';
    SET @A4 = N'Năm 1930';
    SET @Dung = N'Lê Lợi';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? ai là người lãnh đạo cuộc khởi nghĩa Lam Sơn?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Bà Triệu';
    SET @A2 = N'Ngày 30 tháng 4 năm 1975';
    SET @A3 = N'Năm 1945';
    SET @A4 = N'Lê Lợi';
    SET @Dung = N'Lê Lợi';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: ai là người lãnh đạo cuộc khởi nghĩa Lam Sơn?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Ngày 2 tháng 9 năm 1945';
    SET @A2 = N'Lê Lợi';
    SET @A3 = N'An Dương Vương';
    SET @A4 = N'Nhà Lý';
    SET @Dung = N'Lê Lợi';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Triều đại nào gắn với việc dời đô ra Thăng Long năm 1010?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Nhà Lý';
    SET @A2 = N'Năm 1945';
    SET @A3 = N'Chủ tịch Hồ Chí Minh';
    SET @A4 = N'Thế kỷ XIII';
    SET @Dung = N'Nhà Lý';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: triều đại nào gắn với việc dời đô ra Thăng Long năm 1010?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Năm 1941';
    SET @A2 = N'Nhà Lý';
    SET @A3 = N'Lê Lợi';
    SET @A4 = N'Ngày 30 tháng 4 năm 1975';
    SET @Dung = N'Nhà Lý';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, triều đại nào gắn với việc dời đô ra Thăng Long năm 1010?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Năm 1945';
    SET @A2 = N'Nhà Lý';
    SET @A3 = N'Thế kỷ XIII';
    SET @A4 = N'Ngày 30 tháng 4 năm 1975';
    SET @Dung = N'Nhà Lý';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? triều đại nào gắn với việc dời đô ra Thăng Long năm 1010?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Nhà Lý';
    SET @A2 = N'Gia Long';
    SET @A3 = N'Lý Thánh Tông';
    SET @A4 = N'Năm 1941';
    SET @Dung = N'Nhà Lý';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: triều đại nào gắn với việc dời đô ra Thăng Long năm 1010?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Chủ tịch Hồ Chí Minh';
    SET @A2 = N'Năm 1930';
    SET @A3 = N'Nhà Lý';
    SET @A4 = N'Nguyễn Huệ (Quang Trung)';
    SET @Dung = N'Nhà Lý';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Ai là vị vua đầu tiên của triều Nguyễn?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Phong trào Tây Sơn';
    SET @A2 = N'Năm 1945';
    SET @A3 = N'Năm 1954';
    SET @A4 = N'Gia Long';
    SET @Dung = N'Gia Long';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: ai là vị vua đầu tiên của triều Nguyễn?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Năm 1954';
    SET @A2 = N'Gia Long';
    SET @A3 = N'Ngày 2 tháng 9 năm 1945';
    SET @A4 = N'An Dương Vương';
    SET @Dung = N'Gia Long';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, ai là vị vua đầu tiên của triều Nguyễn?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Năm 1945';
    SET @A2 = N'Gia Long';
    SET @A3 = N'Thế kỷ XIII';
    SET @A4 = N'An Dương Vương';
    SET @Dung = N'Gia Long';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? ai là vị vua đầu tiên của triều Nguyễn?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Năm 1930';
    SET @A2 = N'Năm 1941';
    SET @A3 = N'Gia Long';
    SET @A4 = N'Nhà Lý';
    SET @Dung = N'Gia Long';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: ai là vị vua đầu tiên của triều Nguyễn?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Lý Thánh Tông';
    SET @A2 = N'Gia Long';
    SET @A3 = N'Năm 1954';
    SET @A4 = N'Chủ tịch Hồ Chí Minh';
    SET @Dung = N'Gia Long';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Nhà Trần ba lần đánh bại quân xâm lược Mông - Nguyên vào thế kỷ nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Lê Lợi';
    SET @A2 = N'Nhà Lý';
    SET @A3 = N'Thế kỷ XIII';
    SET @A4 = N'Bà Triệu';
    SET @Dung = N'Thế kỷ XIII';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: nhà Trần ba lần đánh bại quân xâm lược Mông - Nguyên vào thế kỷ nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Thế kỷ XIII';
    SET @A2 = N'Nhà Lý';
    SET @A3 = N'Bà Triệu';
    SET @A4 = N'Lý Thánh Tông';
    SET @Dung = N'Thế kỷ XIII';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, nhà Trần ba lần đánh bại quân xâm lược Mông - Nguyên vào thế kỷ nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Lý Thánh Tông';
    SET @A2 = N'Phong trào Tây Sơn';
    SET @A3 = N'Nhà Lý';
    SET @A4 = N'Thế kỷ XIII';
    SET @Dung = N'Thế kỷ XIII';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? nhà Trần ba lần đánh bại quân xâm lược Mông - Nguyên vào thế kỷ nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Thế kỷ XIII';
    SET @A2 = N'Năm 1954';
    SET @A3 = N'An Dương Vương';
    SET @A4 = N'Ngày 2 tháng 9 năm 1945';
    SET @Dung = N'Thế kỷ XIII';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: nhà Trần ba lần đánh bại quân xâm lược Mông - Nguyên vào thế kỷ nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Bà Triệu';
    SET @A2 = N'Thế kỷ XIII';
    SET @A3 = N'Năm 1885';
    SET @A4 = N'Nhà Lý';
    SET @Dung = N'Thế kỷ XIII';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Hội nghị thành lập Đảng Cộng sản Việt Nam diễn ra năm nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Năm 1930';
    SET @A2 = N'Ngày 30 tháng 4 năm 1975';
    SET @A3 = N'Năm 1885';
    SET @A4 = N'Lý Thánh Tông';
    SET @Dung = N'Năm 1930';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: hội nghị thành lập Đảng Cộng sản Việt Nam diễn ra năm nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Thế kỷ XIII';
    SET @A2 = N'Gia Long';
    SET @A3 = N'Năm 1930';
    SET @A4 = N'Nguyễn Huệ (Quang Trung)';
    SET @Dung = N'Năm 1930';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, hội nghị thành lập Đảng Cộng sản Việt Nam diễn ra năm nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Nhà Lý';
    SET @A2 = N'Năm 1930';
    SET @A3 = N'Bà Triệu';
    SET @A4 = N'Nguyễn Huệ (Quang Trung)';
    SET @Dung = N'Năm 1930';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? hội nghị thành lập Đảng Cộng sản Việt Nam diễn ra năm nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Năm 1930';
    SET @A2 = N'Năm 1945';
    SET @A3 = N'Nhà Lý';
    SET @A4 = N'Ngày 30 tháng 4 năm 1975';
    SET @Dung = N'Năm 1930';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: hội nghị thành lập Đảng Cộng sản Việt Nam diễn ra năm nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Bà Triệu';
    SET @A2 = N'Ngô Quyền';
    SET @A3 = N'Ngày 30 tháng 4 năm 1975';
    SET @A4 = N'Năm 1930';
    SET @Dung = N'Năm 1930';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Mặt trận Việt Minh được thành lập năm nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Nhà Lý';
    SET @A2 = N'Năm 1941';
    SET @A3 = N'Ngày 30 tháng 4 năm 1975';
    SET @A4 = N'Ngày 2 tháng 9 năm 1945';
    SET @Dung = N'Năm 1941';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: mặt trận Việt Minh được thành lập năm nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Năm 1941';
    SET @A2 = N'Lê Lợi';
    SET @A3 = N'Nguyễn Huệ (Quang Trung)';
    SET @A4 = N'Chủ tịch Hồ Chí Minh';
    SET @Dung = N'Năm 1941';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, mặt trận Việt Minh được thành lập năm nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Chủ tịch Hồ Chí Minh';
    SET @A2 = N'Năm 1941';
    SET @A3 = N'Năm 1954';
    SET @A4 = N'Bà Triệu';
    SET @Dung = N'Năm 1941';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? mặt trận Việt Minh được thành lập năm nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Năm 1941';
    SET @A2 = N'Thế kỷ XIII';
    SET @A3 = N'Bà Triệu';
    SET @A4 = N'Năm 1945';
    SET @Dung = N'Năm 1941';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: mặt trận Việt Minh được thành lập năm nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Năm 1954';
    SET @A2 = N'Năm 1930';
    SET @A3 = N'Ngày 2 tháng 9 năm 1945';
    SET @A4 = N'Năm 1941';
    SET @Dung = N'Năm 1941';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Cách mạng tháng Tám ở Việt Nam diễn ra năm nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Năm 1930';
    SET @A2 = N'Năm 1945';
    SET @A3 = N'Lê Lợi';
    SET @A4 = N'Nhà Lý';
    SET @Dung = N'Năm 1945';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: cách mạng tháng Tám ở Việt Nam diễn ra năm nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Ngày 2 tháng 9 năm 1945';
    SET @A2 = N'Nhà Lý';
    SET @A3 = N'Năm 1945';
    SET @A4 = N'Năm 1941';
    SET @Dung = N'Năm 1945';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, cách mạng tháng Tám ở Việt Nam diễn ra năm nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Năm 1945';
    SET @A2 = N'Bà Triệu';
    SET @A3 = N'An Dương Vương';
    SET @A4 = N'Ngày 2 tháng 9 năm 1945';
    SET @Dung = N'Năm 1945';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? cách mạng tháng Tám ở Việt Nam diễn ra năm nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Năm 1954';
    SET @A2 = N'Ngày 2 tháng 9 năm 1945';
    SET @A3 = N'Năm 1945';
    SET @A4 = N'Ngô Quyền';
    SET @Dung = N'Năm 1945';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: cách mạng tháng Tám ở Việt Nam diễn ra năm nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Năm 1885';
    SET @A2 = N'Nhà Lý';
    SET @A3 = N'Năm 1945';
    SET @A4 = N'Nhà Lý';
    SET @Dung = N'Năm 1945';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phong trào Cần Vương bùng nổ vào năm nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Nhà Lý';
    SET @A2 = N'Lê Lợi';
    SET @A3 = N'Năm 1885';
    SET @A4 = N'Năm 1954';
    SET @Dung = N'Năm 1885';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: phong trào Cần Vương bùng nổ vào năm nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Chủ tịch Hồ Chí Minh';
    SET @A2 = N'Phong trào Tây Sơn';
    SET @A3 = N'Ngày 2 tháng 9 năm 1945';
    SET @A4 = N'Năm 1885';
    SET @Dung = N'Năm 1885';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, phong trào Cần Vương bùng nổ vào năm nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Nhà Lý';
    SET @A2 = N'Năm 1885';
    SET @A3 = N'Ngày 30 tháng 4 năm 1975';
    SET @A4 = N'Năm 1930';
    SET @Dung = N'Năm 1885';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? phong trào Cần Vương bùng nổ vào năm nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Chủ tịch Hồ Chí Minh';
    SET @A2 = N'Ngày 2 tháng 9 năm 1945';
    SET @A3 = N'Bà Triệu';
    SET @A4 = N'Năm 1885';
    SET @Dung = N'Năm 1885';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: phong trào Cần Vương bùng nổ vào năm nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Ngô Quyền';
    SET @A2 = N'Bà Triệu';
    SET @A3 = N'Năm 1885';
    SET @A4 = N'Năm 1945';
    SET @Dung = N'Năm 1885';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Ai đọc lời kêu gọi toàn quốc kháng chiến tháng 12 năm 1946?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Năm 1941';
    SET @A2 = N'Năm 1945';
    SET @A3 = N'Năm 1954';
    SET @A4 = N'Chủ tịch Hồ Chí Minh';
    SET @Dung = N'Chủ tịch Hồ Chí Minh';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: ai đọc lời kêu gọi toàn quốc kháng chiến tháng 12 năm 1946?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Lý Thánh Tông';
    SET @A2 = N'Phong trào Tây Sơn';
    SET @A3 = N'Ngô Quyền';
    SET @A4 = N'Chủ tịch Hồ Chí Minh';
    SET @Dung = N'Chủ tịch Hồ Chí Minh';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, ai đọc lời kêu gọi toàn quốc kháng chiến tháng 12 năm 1946?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Gia Long';
    SET @A2 = N'Nguyễn Huệ (Quang Trung)';
    SET @A3 = N'Chủ tịch Hồ Chí Minh';
    SET @A4 = N'Thế kỷ XIII';
    SET @Dung = N'Chủ tịch Hồ Chí Minh';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? ai đọc lời kêu gọi toàn quốc kháng chiến tháng 12 năm 1946?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Thế kỷ XIII';
    SET @A2 = N'Nguyễn Huệ (Quang Trung)';
    SET @A3 = N'Chủ tịch Hồ Chí Minh';
    SET @A4 = N'Năm 1954';
    SET @Dung = N'Chủ tịch Hồ Chí Minh';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: ai đọc lời kêu gọi toàn quốc kháng chiến tháng 12 năm 1946?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Gia Long';
    SET @A2 = N'Ngày 30 tháng 4 năm 1975';
    SET @A3 = N'Ngày 2 tháng 9 năm 1945';
    SET @A4 = N'Chủ tịch Hồ Chí Minh';
    SET @Dung = N'Chủ tịch Hồ Chí Minh';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trận Bạch Đằng năm 938 gắn với tên tuổi ai?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Ngày 2 tháng 9 năm 1945';
    SET @A2 = N'Ngô Quyền';
    SET @A3 = N'Nhà Lý';
    SET @A4 = N'Năm 1941';
    SET @Dung = N'Ngô Quyền';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: trận Bạch Đằng năm 938 gắn với tên tuổi ai?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Năm 1941';
    SET @A2 = N'Ngô Quyền';
    SET @A3 = N'Ngày 30 tháng 4 năm 1975';
    SET @A4 = N'Chủ tịch Hồ Chí Minh';
    SET @Dung = N'Ngô Quyền';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, trận Bạch Đằng năm 938 gắn với tên tuổi ai?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Ngày 30 tháng 4 năm 1975';
    SET @A2 = N'Nhà Lý';
    SET @A3 = N'Ngô Quyền';
    SET @A4 = N'Năm 1954';
    SET @Dung = N'Ngô Quyền';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? trận Bạch Đằng năm 938 gắn với tên tuổi ai?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Nhà Lý';
    SET @A2 = N'Bà Triệu';
    SET @A3 = N'Ngô Quyền';
    SET @A4 = N'Nguyễn Huệ (Quang Trung)';
    SET @Dung = N'Ngô Quyền';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: trận Bạch Đằng năm 938 gắn với tên tuổi ai?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Ngày 30 tháng 4 năm 1975';
    SET @A2 = N'Nhà Lý';
    SET @A3 = N'Năm 1945';
    SET @A4 = N'Ngô Quyền';
    SET @Dung = N'Ngô Quyền';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Ai là nữ tướng gắn với cuộc khởi nghĩa chống Đông Ngô năm 248?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Thế kỷ XIII';
    SET @A2 = N'Năm 1954';
    SET @A3 = N'Bà Triệu';
    SET @A4 = N'Lý Thánh Tông';
    SET @Dung = N'Bà Triệu';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: ai là nữ tướng gắn với cuộc khởi nghĩa chống Đông Ngô năm 248?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Nhà Lý';
    SET @A2 = N'Bà Triệu';
    SET @A3 = N'Năm 1954';
    SET @A4 = N'Ngày 2 tháng 9 năm 1945';
    SET @Dung = N'Bà Triệu';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, ai là nữ tướng gắn với cuộc khởi nghĩa chống Đông Ngô năm 248?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Nhà Lý';
    SET @A2 = N'Năm 1941';
    SET @A3 = N'Ngày 30 tháng 4 năm 1975';
    SET @A4 = N'Bà Triệu';
    SET @Dung = N'Bà Triệu';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? ai là nữ tướng gắn với cuộc khởi nghĩa chống Đông Ngô năm 248?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Năm 1941';
    SET @A2 = N'Bà Triệu';
    SET @A3 = N'Gia Long';
    SET @A4 = N'Ngô Quyền';
    SET @Dung = N'Bà Triệu';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: ai là nữ tướng gắn với cuộc khởi nghĩa chống Đông Ngô năm 248?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Bà Triệu';
    SET @A2 = N'Gia Long';
    SET @A3 = N'Năm 1954';
    SET @A4 = N'Lý Thánh Tông';
    SET @Dung = N'Bà Triệu';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Văn Miếu - Quốc Tử Giám được xây dựng dưới triều đại nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Nguyễn Huệ (Quang Trung)';
    SET @A2 = N'Lý Thánh Tông';
    SET @A3 = N'Nhà Lý';
    SET @A4 = N'Chủ tịch Hồ Chí Minh';
    SET @Dung = N'Nhà Lý';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: văn Miếu - Quốc Tử Giám được xây dựng dưới triều đại nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Nhà Lý';
    SET @A2 = N'Năm 1945';
    SET @A3 = N'Năm 1941';
    SET @A4 = N'Năm 1930';
    SET @Dung = N'Nhà Lý';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, văn Miếu - Quốc Tử Giám được xây dựng dưới triều đại nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Chủ tịch Hồ Chí Minh';
    SET @A2 = N'Nguyễn Huệ (Quang Trung)';
    SET @A3 = N'Gia Long';
    SET @A4 = N'Nhà Lý';
    SET @Dung = N'Nhà Lý';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? văn Miếu - Quốc Tử Giám được xây dựng dưới triều đại nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Phong trào Tây Sơn';
    SET @A2 = N'Ngô Quyền';
    SET @A3 = N'Nhà Lý';
    SET @A4 = N'Thế kỷ XIII';
    SET @Dung = N'Nhà Lý';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: văn Miếu - Quốc Tử Giám được xây dựng dưới triều đại nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'An Dương Vương';
    SET @A2 = N'Năm 1954';
    SET @A3 = N'Nhà Lý';
    SET @A4 = N'Thế kỷ XIII';
    SET @Dung = N'Nhà Lý';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Nhà nước Âu Lạc gắn với vị vua nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Nhà Lý';
    SET @A2 = N'Lê Lợi';
    SET @A3 = N'Ngày 30 tháng 4 năm 1975';
    SET @A4 = N'An Dương Vương';
    SET @Dung = N'An Dương Vương';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: nhà nước Âu Lạc gắn với vị vua nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Thế kỷ XIII';
    SET @A2 = N'Bà Triệu';
    SET @A3 = N'An Dương Vương';
    SET @A4 = N'Phong trào Tây Sơn';
    SET @Dung = N'An Dương Vương';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, nhà nước Âu Lạc gắn với vị vua nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'An Dương Vương';
    SET @A2 = N'Ngày 30 tháng 4 năm 1975';
    SET @A3 = N'Phong trào Tây Sơn';
    SET @A4 = N'Năm 1945';
    SET @Dung = N'An Dương Vương';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? nhà nước Âu Lạc gắn với vị vua nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'An Dương Vương';
    SET @A2 = N'Nhà Lý';
    SET @A3 = N'Năm 1941';
    SET @A4 = N'Bà Triệu';
    SET @Dung = N'An Dương Vương';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: nhà nước Âu Lạc gắn với vị vua nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Ngày 2 tháng 9 năm 1945';
    SET @A2 = N'An Dương Vương';
    SET @A3 = N'Chủ tịch Hồ Chí Minh';
    SET @A4 = N'Năm 1885';
    SET @Dung = N'An Dương Vương';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chiến thắng Ngọc Hồi - Đống Đa gắn với phong trào nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Năm 1945';
    SET @A2 = N'Lê Lợi';
    SET @A3 = N'Phong trào Tây Sơn';
    SET @A4 = N'Năm 1941';
    SET @Dung = N'Phong trào Tây Sơn';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: chiến thắng Ngọc Hồi - Đống Đa gắn với phong trào nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Ngô Quyền';
    SET @A2 = N'Lê Lợi';
    SET @A3 = N'Phong trào Tây Sơn';
    SET @A4 = N'Ngày 30 tháng 4 năm 1975';
    SET @Dung = N'Phong trào Tây Sơn';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, chiến thắng Ngọc Hồi - Đống Đa gắn với phong trào nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Năm 1885';
    SET @A2 = N'Nhà Lý';
    SET @A3 = N'Phong trào Tây Sơn';
    SET @A4 = N'Năm 1954';
    SET @Dung = N'Phong trào Tây Sơn';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? chiến thắng Ngọc Hồi - Đống Đa gắn với phong trào nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Nguyễn Huệ (Quang Trung)';
    SET @A2 = N'Phong trào Tây Sơn';
    SET @A3 = N'Năm 1954';
    SET @A4 = N'Nhà Lý';
    SET @Dung = N'Phong trào Tây Sơn';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: chiến thắng Ngọc Hồi - Đống Đa gắn với phong trào nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Phong trào Tây Sơn';
    SET @A2 = N'Nhà Lý';
    SET @A3 = N'Năm 1885';
    SET @A4 = N'Nhà Lý';
    SET @Dung = N'Phong trào Tây Sơn';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Ai là người chỉ huy quân Tây Sơn đại phá quân Thanh năm 1789?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Thế kỷ XIII';
    SET @A2 = N'Lê Lợi';
    SET @A3 = N'Nguyễn Huệ (Quang Trung)';
    SET @A4 = N'Năm 1945';
    SET @Dung = N'Nguyễn Huệ (Quang Trung)';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: ai là người chỉ huy quân Tây Sơn đại phá quân Thanh năm 1789?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Nhà Lý';
    SET @A2 = N'Ngày 2 tháng 9 năm 1945';
    SET @A3 = N'An Dương Vương';
    SET @A4 = N'Nguyễn Huệ (Quang Trung)';
    SET @Dung = N'Nguyễn Huệ (Quang Trung)';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, ai là người chỉ huy quân Tây Sơn đại phá quân Thanh năm 1789?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Ngày 30 tháng 4 năm 1975';
    SET @A2 = N'Năm 1930';
    SET @A3 = N'Năm 1945';
    SET @A4 = N'Nguyễn Huệ (Quang Trung)';
    SET @Dung = N'Nguyễn Huệ (Quang Trung)';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? ai là người chỉ huy quân Tây Sơn đại phá quân Thanh năm 1789?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Nguyễn Huệ (Quang Trung)';
    SET @A2 = N'Năm 1954';
    SET @A3 = N'Lê Lợi';
    SET @A4 = N'Năm 1954';
    SET @Dung = N'Nguyễn Huệ (Quang Trung)';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: ai là người chỉ huy quân Tây Sơn đại phá quân Thanh năm 1789?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Nguyễn Huệ (Quang Trung)';
    SET @A2 = N'An Dương Vương';
    SET @A3 = N'Ngày 30 tháng 4 năm 1975';
    SET @A4 = N'Lý Thánh Tông';
    SET @Dung = N'Nguyễn Huệ (Quang Trung)';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Quốc hiệu Đại Việt được đặt dưới triều vua nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Năm 1954';
    SET @A2 = N'Năm 1945';
    SET @A3 = N'Lý Thánh Tông';
    SET @A4 = N'Ngô Quyền';
    SET @Dung = N'Lý Thánh Tông';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: quốc hiệu Đại Việt được đặt dưới triều vua nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Lý Thánh Tông';
    SET @A2 = N'Bà Triệu';
    SET @A3 = N'Thế kỷ XIII';
    SET @A4 = N'Nhà Lý';
    SET @Dung = N'Lý Thánh Tông';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, quốc hiệu Đại Việt được đặt dưới triều vua nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Năm 1885';
    SET @A2 = N'Lý Thánh Tông';
    SET @A3 = N'Năm 1954';
    SET @A4 = N'Ngô Quyền';
    SET @Dung = N'Lý Thánh Tông';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? quốc hiệu Đại Việt được đặt dưới triều vua nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Ngô Quyền';
    SET @A2 = N'Lý Thánh Tông';
    SET @A3 = N'Nhà Lý';
    SET @A4 = N'Năm 1941';
    SET @Dung = N'Lý Thánh Tông';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Lịch sử
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Lịch sử';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: quốc hiệu Đại Việt được đặt dưới triều vua nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Năm 1954';
    SET @A2 = N'Ngô Quyền';
    SET @A3 = N'Phong trào Tây Sơn';
    SET @A4 = N'Lý Thánh Tông';
    SET @Dung = N'Lý Thánh Tông';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Đỉnh núi cao nhất thế giới so với mực nước biển là đỉnh nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Sumatra';
    SET @A2 = N'Everest';
    SET @A3 = N'Fansipan';
    SET @A4 = N'Bán cầu Bắc và bán cầu Nam';
    SET @Dung = N'Everest';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: đỉnh núi cao nhất thế giới so với mực nước biển là đỉnh nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Dòng biển Gulf Stream (Bắc Đại Tây Dương)';
    SET @A2 = N'Kênh đào Suez';
    SET @A3 = N'Everest';
    SET @A4 = N'Châu Nam Cực';
    SET @Dung = N'Everest';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, đỉnh núi cao nhất thế giới so với mực nước biển là đỉnh nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Hà Nội';
    SET @A2 = N'Everest';
    SET @A3 = N'Kênh đào Suez';
    SET @A4 = N'Đồng bằng sông Cửu Long';
    SET @Dung = N'Everest';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? đỉnh núi cao nhất thế giới so với mực nước biển là đỉnh nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Everest';
    SET @A2 = N'Mông Cổ và Trung Quốc';
    SET @A3 = N'Đồng bằng sông Cửu Long';
    SET @A4 = N'Châu Á';
    SET @Dung = N'Everest';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: đỉnh núi cao nhất thế giới so với mực nước biển là đỉnh nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Châu Nam Cực';
    SET @A2 = N'Everest';
    SET @A3 = N'Địa Trung Hải';
    SET @A4 = N'Fansipan';
    SET @Dung = N'Everest';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Đại dương có diện tích lớn nhất Trái Đất là đại dương nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Thái Bình Dương';
    SET @A2 = N'Fansipan';
    SET @A3 = N'Tokyo';
    SET @A4 = N'Hồ Superior';
    SET @Dung = N'Thái Bình Dương';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: đại dương có diện tích lớn nhất Trái Đất là đại dương nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Hồ Superior';
    SET @A2 = N'Đông Nam Á';
    SET @A3 = N'Thái Bình Dương';
    SET @A4 = N'Tokyo';
    SET @Dung = N'Thái Bình Dương';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, đại dương có diện tích lớn nhất Trái Đất là đại dương nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Kênh đào Suez';
    SET @A2 = N'Thái Bình Dương';
    SET @A3 = N'Địa Trung Hải';
    SET @A4 = N'Đông Nam Á';
    SET @Dung = N'Thái Bình Dương';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? đại dương có diện tích lớn nhất Trái Đất là đại dương nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Everest';
    SET @A2 = N'Thái Bình Dương';
    SET @A3 = N'Kênh đào Suez';
    SET @A4 = N'Sahara';
    SET @Dung = N'Thái Bình Dương';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: đại dương có diện tích lớn nhất Trái Đất là đại dương nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Châu Nam Cực';
    SET @A2 = N'Kênh đào Suez';
    SET @A3 = N'Thái Bình Dương';
    SET @A4 = N'Fansipan';
    SET @Dung = N'Thái Bình Dương';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Châu lục nào có diện tích lớn nhất?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Châu Á';
    SET @A2 = N'Sumatra';
    SET @A3 = N'Châu Nam Cực';
    SET @A4 = N'Hồ Superior';
    SET @Dung = N'Châu Á';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: châu lục nào có diện tích lớn nhất?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Thái Bình Dương';
    SET @A2 = N'Đông Nam Á';
    SET @A3 = N'Sahara';
    SET @A4 = N'Châu Á';
    SET @Dung = N'Châu Á';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, châu lục nào có diện tích lớn nhất?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Mông Cổ và Trung Quốc';
    SET @A2 = N'Châu Á';
    SET @A3 = N'Thái Bình Dương';
    SET @A4 = N'Sahara';
    SET @Dung = N'Châu Á';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? châu lục nào có diện tích lớn nhất?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Hồ Superior';
    SET @A2 = N'Tokyo';
    SET @A3 = N'Châu Á';
    SET @A4 = N'Vịnh Bắc Bộ';
    SET @Dung = N'Châu Á';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: châu lục nào có diện tích lớn nhất?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Vịnh Bắc Bộ';
    SET @A2 = N'Thái Bình Dương';
    SET @A3 = N'Châu Á';
    SET @A4 = N'Everest';
    SET @Dung = N'Châu Á';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Sa mạc nóng lớn nhất thế giới là sa mạc nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Châu Á';
    SET @A2 = N'Sahara';
    SET @A3 = N'Thái Bình Dương';
    SET @A4 = N'Mông Cổ và Trung Quốc';
    SET @Dung = N'Sahara';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: sa mạc nóng lớn nhất thế giới là sa mạc nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Sahara';
    SET @A2 = N'Mông Cổ và Trung Quốc';
    SET @A3 = N'Canberra';
    SET @A4 = N'Địa Trung Hải';
    SET @Dung = N'Sahara';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, sa mạc nóng lớn nhất thế giới là sa mạc nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Châu Á';
    SET @A2 = N'Hồ Superior';
    SET @A3 = N'Châu Á';
    SET @A4 = N'Sahara';
    SET @Dung = N'Sahara';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? sa mạc nóng lớn nhất thế giới là sa mạc nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Sahara';
    SET @A2 = N'Canberra';
    SET @A3 = N'Châu Á';
    SET @A4 = N'Thái Bình Dương';
    SET @Dung = N'Sahara';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: sa mạc nóng lớn nhất thế giới là sa mạc nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Kênh đào Suez';
    SET @A2 = N'Sahara';
    SET @A3 = N'Đồng bằng sông Cửu Long';
    SET @A4 = N'Vịnh Bắc Bộ';
    SET @Dung = N'Sahara';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Dãy núi Himalaya nằm chủ yếu ở châu lục nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Địa Trung Hải';
    SET @A2 = N'Châu Á';
    SET @A3 = N'Sumatra';
    SET @A4 = N'Kênh đào Suez';
    SET @Dung = N'Châu Á';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: dãy núi Himalaya nằm chủ yếu ở châu lục nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Châu Á';
    SET @A2 = N'Đồng bằng sông Cửu Long';
    SET @A3 = N'Hà Nội';
    SET @A4 = N'Thái Bình Dương';
    SET @Dung = N'Châu Á';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, dãy núi Himalaya nằm chủ yếu ở châu lục nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Canberra';
    SET @A2 = N'Everest';
    SET @A3 = N'Châu Nam Cực';
    SET @A4 = N'Châu Á';
    SET @Dung = N'Châu Á';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? dãy núi Himalaya nằm chủ yếu ở châu lục nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Thái Bình Dương';
    SET @A2 = N'Sahara';
    SET @A3 = N'Vịnh Bắc Bộ';
    SET @A4 = N'Châu Á';
    SET @Dung = N'Châu Á';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: dãy núi Himalaya nằm chủ yếu ở châu lục nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Hà Nội';
    SET @A2 = N'Châu Á';
    SET @A3 = N'Đông Nam Á';
    SET @A4 = N'Bán cầu Bắc và bán cầu Nam';
    SET @Dung = N'Châu Á';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Thủ đô của Nhật Bản là thành phố nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Mông Cổ và Trung Quốc';
    SET @A2 = N'Vịnh Bắc Bộ';
    SET @A3 = N'Sumatra';
    SET @A4 = N'Tokyo';
    SET @Dung = N'Tokyo';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: thủ đô của Nhật Bản là thành phố nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Châu Á';
    SET @A2 = N'Dòng biển Gulf Stream (Bắc Đại Tây Dương)';
    SET @A3 = N'Tokyo';
    SET @A4 = N'Canberra';
    SET @Dung = N'Tokyo';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, thủ đô của Nhật Bản là thành phố nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Tokyo';
    SET @A2 = N'Châu Á';
    SET @A3 = N'Châu Á';
    SET @A4 = N'Đồng bằng sông Cửu Long';
    SET @Dung = N'Tokyo';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? thủ đô của Nhật Bản là thành phố nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Địa Trung Hải';
    SET @A2 = N'Dòng biển Gulf Stream (Bắc Đại Tây Dương)';
    SET @A3 = N'Đồng bằng sông Cửu Long';
    SET @A4 = N'Tokyo';
    SET @Dung = N'Tokyo';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: thủ đô của Nhật Bản là thành phố nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Thái Bình Dương';
    SET @A2 = N'Đông Nam Á';
    SET @A3 = N'Canberra';
    SET @A4 = N'Tokyo';
    SET @Dung = N'Tokyo';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Thủ đô của Australia là thành phố nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Địa Trung Hải';
    SET @A2 = N'Canberra';
    SET @A3 = N'Vịnh Bắc Bộ';
    SET @A4 = N'Mông Cổ và Trung Quốc';
    SET @Dung = N'Canberra';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: thủ đô của Australia là thành phố nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Sahara';
    SET @A2 = N'Vịnh Bắc Bộ';
    SET @A3 = N'Canberra';
    SET @A4 = N'Đông Nam Á';
    SET @Dung = N'Canberra';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, thủ đô của Australia là thành phố nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Hồ Superior';
    SET @A2 = N'Canberra';
    SET @A3 = N'Fansipan';
    SET @A4 = N'Địa Trung Hải';
    SET @Dung = N'Canberra';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? thủ đô của Australia là thành phố nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Hồ Superior';
    SET @A2 = N'Đồng bằng sông Cửu Long';
    SET @A3 = N'Bán cầu Bắc và bán cầu Nam';
    SET @A4 = N'Canberra';
    SET @Dung = N'Canberra';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: thủ đô của Australia là thành phố nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Dòng biển Gulf Stream (Bắc Đại Tây Dương)';
    SET @A2 = N'Vịnh Bắc Bộ';
    SET @A3 = N'Fansipan';
    SET @A4 = N'Canberra';
    SET @Dung = N'Canberra';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Sông Nile đổ ra biển nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Canberra';
    SET @A2 = N'Châu Á';
    SET @A3 = N'Hồ Superior';
    SET @A4 = N'Địa Trung Hải';
    SET @Dung = N'Địa Trung Hải';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: sông Nile đổ ra biển nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Châu Á';
    SET @A2 = N'Bán cầu Bắc và bán cầu Nam';
    SET @A3 = N'Địa Trung Hải';
    SET @A4 = N'Dòng biển Gulf Stream (Bắc Đại Tây Dương)';
    SET @Dung = N'Địa Trung Hải';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, sông Nile đổ ra biển nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Everest';
    SET @A2 = N'Mông Cổ và Trung Quốc';
    SET @A3 = N'Địa Trung Hải';
    SET @A4 = N'Châu Á';
    SET @Dung = N'Địa Trung Hải';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? sông Nile đổ ra biển nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Đông Nam Á';
    SET @A2 = N'Địa Trung Hải';
    SET @A3 = N'Đồng bằng sông Cửu Long';
    SET @A4 = N'Hồ Superior';
    SET @Dung = N'Địa Trung Hải';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: sông Nile đổ ra biển nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Bán cầu Bắc và bán cầu Nam';
    SET @A2 = N'Địa Trung Hải';
    SET @A3 = N'Sumatra';
    SET @A4 = N'Châu Nam Cực';
    SET @Dung = N'Địa Trung Hải';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Đường xích đạo chia Trái Đất thành hai bán cầu nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Kênh đào Suez';
    SET @A2 = N'Bán cầu Bắc và bán cầu Nam';
    SET @A3 = N'Châu Á';
    SET @A4 = N'Dòng biển Gulf Stream (Bắc Đại Tây Dương)';
    SET @Dung = N'Bán cầu Bắc và bán cầu Nam';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: đường xích đạo chia Trái Đất thành hai bán cầu nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Châu Á';
    SET @A2 = N'Thái Bình Dương';
    SET @A3 = N'Châu Nam Cực';
    SET @A4 = N'Bán cầu Bắc và bán cầu Nam';
    SET @Dung = N'Bán cầu Bắc và bán cầu Nam';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, đường xích đạo chia Trái Đất thành hai bán cầu nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Bán cầu Bắc và bán cầu Nam';
    SET @A2 = N'Sumatra';
    SET @A3 = N'Vịnh Bắc Bộ';
    SET @A4 = N'Châu Nam Cực';
    SET @Dung = N'Bán cầu Bắc và bán cầu Nam';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? đường xích đạo chia Trái Đất thành hai bán cầu nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Châu Nam Cực';
    SET @A2 = N'Bán cầu Bắc và bán cầu Nam';
    SET @A3 = N'Hồ Superior';
    SET @A4 = N'Vịnh Bắc Bộ';
    SET @Dung = N'Bán cầu Bắc và bán cầu Nam';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: đường xích đạo chia Trái Đất thành hai bán cầu nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Kênh đào Suez';
    SET @A2 = N'Bán cầu Bắc và bán cầu Nam';
    SET @A3 = N'Sumatra';
    SET @A4 = N'Hà Nội';
    SET @Dung = N'Bán cầu Bắc và bán cầu Nam';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Việt Nam nằm ở khu vực nào của châu Á?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Đông Nam Á';
    SET @A2 = N'Hồ Superior';
    SET @A3 = N'Hà Nội';
    SET @A4 = N'Kênh đào Suez';
    SET @Dung = N'Đông Nam Á';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: việt Nam nằm ở khu vực nào của châu Á?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Tokyo';
    SET @A2 = N'Sahara';
    SET @A3 = N'Đông Nam Á';
    SET @A4 = N'Bán cầu Bắc và bán cầu Nam';
    SET @Dung = N'Đông Nam Á';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, việt Nam nằm ở khu vực nào của châu Á?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Đông Nam Á';
    SET @A2 = N'Dòng biển Gulf Stream (Bắc Đại Tây Dương)';
    SET @A3 = N'Kênh đào Suez';
    SET @A4 = N'Sahara';
    SET @Dung = N'Đông Nam Á';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? việt Nam nằm ở khu vực nào của châu Á?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Canberra';
    SET @A2 = N'Đông Nam Á';
    SET @A3 = N'Bán cầu Bắc và bán cầu Nam';
    SET @A4 = N'Thái Bình Dương';
    SET @Dung = N'Đông Nam Á';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: việt Nam nằm ở khu vực nào của châu Á?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Sumatra';
    SET @A2 = N'Địa Trung Hải';
    SET @A3 = N'Đông Nam Á';
    SET @A4 = N'Châu Á';
    SET @Dung = N'Đông Nam Á';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Vịnh lớn nằm ở phía đông bắc Việt Nam là vịnh nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Hồ Superior';
    SET @A2 = N'Đông Nam Á';
    SET @A3 = N'Vịnh Bắc Bộ';
    SET @A4 = N'Canberra';
    SET @Dung = N'Vịnh Bắc Bộ';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: vịnh lớn nằm ở phía đông bắc Việt Nam là vịnh nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Châu Á';
    SET @A2 = N'Vịnh Bắc Bộ';
    SET @A3 = N'Sahara';
    SET @A4 = N'Canberra';
    SET @Dung = N'Vịnh Bắc Bộ';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, vịnh lớn nằm ở phía đông bắc Việt Nam là vịnh nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Địa Trung Hải';
    SET @A2 = N'Canberra';
    SET @A3 = N'Vịnh Bắc Bộ';
    SET @A4 = N'Hồ Superior';
    SET @Dung = N'Vịnh Bắc Bộ';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? vịnh lớn nằm ở phía đông bắc Việt Nam là vịnh nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Vịnh Bắc Bộ';
    SET @A2 = N'Châu Nam Cực';
    SET @A3 = N'Địa Trung Hải';
    SET @A4 = N'Sahara';
    SET @Dung = N'Vịnh Bắc Bộ';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: vịnh lớn nằm ở phía đông bắc Việt Nam là vịnh nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Đồng bằng sông Cửu Long';
    SET @A2 = N'Châu Á';
    SET @A3 = N'Everest';
    SET @A4 = N'Vịnh Bắc Bộ';
    SET @Dung = N'Vịnh Bắc Bộ';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Đồng bằng lớn nhất Việt Nam là đồng bằng nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Đồng bằng sông Cửu Long';
    SET @A2 = N'Dòng biển Gulf Stream (Bắc Đại Tây Dương)';
    SET @A3 = N'Thái Bình Dương';
    SET @A4 = N'Hồ Superior';
    SET @Dung = N'Đồng bằng sông Cửu Long';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: đồng bằng lớn nhất Việt Nam là đồng bằng nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Bán cầu Bắc và bán cầu Nam';
    SET @A2 = N'Châu Á';
    SET @A3 = N'Đồng bằng sông Cửu Long';
    SET @A4 = N'Tokyo';
    SET @Dung = N'Đồng bằng sông Cửu Long';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, đồng bằng lớn nhất Việt Nam là đồng bằng nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Đông Nam Á';
    SET @A2 = N'Đồng bằng sông Cửu Long';
    SET @A3 = N'Châu Á';
    SET @A4 = N'Sahara';
    SET @Dung = N'Đồng bằng sông Cửu Long';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? đồng bằng lớn nhất Việt Nam là đồng bằng nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Đồng bằng sông Cửu Long';
    SET @A2 = N'Châu Á';
    SET @A3 = N'Mông Cổ và Trung Quốc';
    SET @A4 = N'Sahara';
    SET @Dung = N'Đồng bằng sông Cửu Long';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: đồng bằng lớn nhất Việt Nam là đồng bằng nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Canberra';
    SET @A2 = N'Vịnh Bắc Bộ';
    SET @A3 = N'Đồng bằng sông Cửu Long';
    SET @A4 = N'Đông Nam Á';
    SET @Dung = N'Đồng bằng sông Cửu Long';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Đỉnh núi cao nhất Việt Nam là đỉnh nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Bán cầu Bắc và bán cầu Nam';
    SET @A2 = N'Hà Nội';
    SET @A3 = N'Thái Bình Dương';
    SET @A4 = N'Fansipan';
    SET @Dung = N'Fansipan';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: đỉnh núi cao nhất Việt Nam là đỉnh nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Sumatra';
    SET @A2 = N'Kênh đào Suez';
    SET @A3 = N'Đồng bằng sông Cửu Long';
    SET @A4 = N'Fansipan';
    SET @Dung = N'Fansipan';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, đỉnh núi cao nhất Việt Nam là đỉnh nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Fansipan';
    SET @A2 = N'Canberra';
    SET @A3 = N'Địa Trung Hải';
    SET @A4 = N'Mông Cổ và Trung Quốc';
    SET @Dung = N'Fansipan';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? đỉnh núi cao nhất Việt Nam là đỉnh nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Vịnh Bắc Bộ';
    SET @A2 = N'Sumatra';
    SET @A3 = N'Châu Á';
    SET @A4 = N'Fansipan';
    SET @Dung = N'Fansipan';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: đỉnh núi cao nhất Việt Nam là đỉnh nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Fansipan';
    SET @A2 = N'Vịnh Bắc Bộ';
    SET @A3 = N'Thái Bình Dương';
    SET @A4 = N'Châu Á';
    SET @Dung = N'Fansipan';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Thủ đô của Việt Nam là thành phố nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Đồng bằng sông Cửu Long';
    SET @A2 = N'Everest';
    SET @A3 = N'Kênh đào Suez';
    SET @A4 = N'Hà Nội';
    SET @Dung = N'Hà Nội';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: thủ đô của Việt Nam là thành phố nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Dòng biển Gulf Stream (Bắc Đại Tây Dương)';
    SET @A2 = N'Mông Cổ và Trung Quốc';
    SET @A3 = N'Fansipan';
    SET @A4 = N'Hà Nội';
    SET @Dung = N'Hà Nội';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, thủ đô của Việt Nam là thành phố nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Dòng biển Gulf Stream (Bắc Đại Tây Dương)';
    SET @A2 = N'Hà Nội';
    SET @A3 = N'Thái Bình Dương';
    SET @A4 = N'Everest';
    SET @Dung = N'Hà Nội';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? thủ đô của Việt Nam là thành phố nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Châu Á';
    SET @A2 = N'Hà Nội';
    SET @A3 = N'Fansipan';
    SET @A4 = N'Canberra';
    SET @Dung = N'Hà Nội';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: thủ đô của Việt Nam là thành phố nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Châu Nam Cực';
    SET @A2 = N'Thái Bình Dương';
    SET @A3 = N'Dòng biển Gulf Stream (Bắc Đại Tây Dương)';
    SET @A4 = N'Hà Nội';
    SET @Dung = N'Hà Nội';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Hoang mạc Gobi nằm ở hai quốc gia/khu vực nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Mông Cổ và Trung Quốc';
    SET @A2 = N'Đông Nam Á';
    SET @A3 = N'Hà Nội';
    SET @A4 = N'Tokyo';
    SET @Dung = N'Mông Cổ và Trung Quốc';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: hoang mạc Gobi nằm ở hai quốc gia/khu vực nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Vịnh Bắc Bộ';
    SET @A2 = N'Mông Cổ và Trung Quốc';
    SET @A3 = N'Sahara';
    SET @A4 = N'Dòng biển Gulf Stream (Bắc Đại Tây Dương)';
    SET @Dung = N'Mông Cổ và Trung Quốc';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, hoang mạc Gobi nằm ở hai quốc gia/khu vực nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Châu Nam Cực';
    SET @A2 = N'Thái Bình Dương';
    SET @A3 = N'Mông Cổ và Trung Quốc';
    SET @A4 = N'Địa Trung Hải';
    SET @Dung = N'Mông Cổ và Trung Quốc';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? hoang mạc Gobi nằm ở hai quốc gia/khu vực nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Châu Á';
    SET @A2 = N'Mông Cổ và Trung Quốc';
    SET @A3 = N'Đồng bằng sông Cửu Long';
    SET @A4 = N'Sumatra';
    SET @Dung = N'Mông Cổ và Trung Quốc';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: hoang mạc Gobi nằm ở hai quốc gia/khu vực nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Đông Nam Á';
    SET @A2 = N'Mông Cổ và Trung Quốc';
    SET @A3 = N'Kênh đào Suez';
    SET @A4 = N'Hà Nội';
    SET @Dung = N'Mông Cổ và Trung Quốc';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Kênh đào nối Địa Trung Hải với Biển Đỏ là kênh nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Everest';
    SET @A2 = N'Sumatra';
    SET @A3 = N'Hồ Superior';
    SET @A4 = N'Kênh đào Suez';
    SET @Dung = N'Kênh đào Suez';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: kênh đào nối Địa Trung Hải với Biển Đỏ là kênh nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Kênh đào Suez';
    SET @A2 = N'Sumatra';
    SET @A3 = N'Mông Cổ và Trung Quốc';
    SET @A4 = N'Fansipan';
    SET @Dung = N'Kênh đào Suez';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, kênh đào nối Địa Trung Hải với Biển Đỏ là kênh nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Kênh đào Suez';
    SET @A2 = N'Đồng bằng sông Cửu Long';
    SET @A3 = N'Sumatra';
    SET @A4 = N'Everest';
    SET @Dung = N'Kênh đào Suez';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? kênh đào nối Địa Trung Hải với Biển Đỏ là kênh nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Vịnh Bắc Bộ';
    SET @A2 = N'Sumatra';
    SET @A3 = N'Kênh đào Suez';
    SET @A4 = N'Hà Nội';
    SET @Dung = N'Kênh đào Suez';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: kênh đào nối Địa Trung Hải với Biển Đỏ là kênh nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Sahara';
    SET @A2 = N'Kênh đào Suez';
    SET @A3 = N'Tokyo';
    SET @A4 = N'Thái Bình Dương';
    SET @Dung = N'Kênh đào Suez';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Eo biển Malacca nằm giữa bán đảo Mã Lai và đảo nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Canberra';
    SET @A2 = N'Sumatra';
    SET @A3 = N'Châu Á';
    SET @A4 = N'Hồ Superior';
    SET @Dung = N'Sumatra';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: eo biển Malacca nằm giữa bán đảo Mã Lai và đảo nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Vịnh Bắc Bộ';
    SET @A2 = N'Sumatra';
    SET @A3 = N'Thái Bình Dương';
    SET @A4 = N'Dòng biển Gulf Stream (Bắc Đại Tây Dương)';
    SET @Dung = N'Sumatra';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, eo biển Malacca nằm giữa bán đảo Mã Lai và đảo nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Sumatra';
    SET @A2 = N'Địa Trung Hải';
    SET @A3 = N'Sahara';
    SET @A4 = N'Fansipan';
    SET @Dung = N'Sumatra';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? eo biển Malacca nằm giữa bán đảo Mã Lai và đảo nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Tokyo';
    SET @A2 = N'Hồ Superior';
    SET @A3 = N'Hà Nội';
    SET @A4 = N'Sumatra';
    SET @Dung = N'Sumatra';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: eo biển Malacca nằm giữa bán đảo Mã Lai và đảo nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Hồ Superior';
    SET @A2 = N'Đông Nam Á';
    SET @A3 = N'Everest';
    SET @A4 = N'Sumatra';
    SET @Dung = N'Sumatra';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Hồ nước ngọt có diện tích bề mặt lớn nhất thế giới là hồ nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Sumatra';
    SET @A2 = N'Hồ Superior';
    SET @A3 = N'Địa Trung Hải';
    SET @A4 = N'Đồng bằng sông Cửu Long';
    SET @Dung = N'Hồ Superior';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: hồ nước ngọt có diện tích bề mặt lớn nhất thế giới là hồ nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Địa Trung Hải';
    SET @A2 = N'Hồ Superior';
    SET @A3 = N'Đồng bằng sông Cửu Long';
    SET @A4 = N'Sumatra';
    SET @Dung = N'Hồ Superior';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, hồ nước ngọt có diện tích bề mặt lớn nhất thế giới là hồ nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Hồ Superior';
    SET @A2 = N'Đồng bằng sông Cửu Long';
    SET @A3 = N'Châu Á';
    SET @A4 = N'Vịnh Bắc Bộ';
    SET @Dung = N'Hồ Superior';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? hồ nước ngọt có diện tích bề mặt lớn nhất thế giới là hồ nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Vịnh Bắc Bộ';
    SET @A2 = N'Bán cầu Bắc và bán cầu Nam';
    SET @A3 = N'Hồ Superior';
    SET @A4 = N'Tokyo';
    SET @Dung = N'Hồ Superior';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: hồ nước ngọt có diện tích bề mặt lớn nhất thế giới là hồ nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Châu Nam Cực';
    SET @A2 = N'Đông Nam Á';
    SET @A3 = N'Thái Bình Dương';
    SET @A4 = N'Hồ Superior';
    SET @Dung = N'Hồ Superior';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Châu lục nào không có dân cư bản địa thường trú?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Châu Nam Cực';
    SET @A2 = N'Hà Nội';
    SET @A3 = N'Địa Trung Hải';
    SET @A4 = N'Sahara';
    SET @Dung = N'Châu Nam Cực';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: châu lục nào không có dân cư bản địa thường trú?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Fansipan';
    SET @A2 = N'Châu Nam Cực';
    SET @A3 = N'Sumatra';
    SET @A4 = N'Bán cầu Bắc và bán cầu Nam';
    SET @Dung = N'Châu Nam Cực';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, châu lục nào không có dân cư bản địa thường trú?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Bán cầu Bắc và bán cầu Nam';
    SET @A2 = N'Tokyo';
    SET @A3 = N'Canberra';
    SET @A4 = N'Châu Nam Cực';
    SET @Dung = N'Châu Nam Cực';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? châu lục nào không có dân cư bản địa thường trú?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Đông Nam Á';
    SET @A2 = N'Châu Nam Cực';
    SET @A3 = N'Địa Trung Hải';
    SET @A4 = N'Everest';
    SET @Dung = N'Châu Nam Cực';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: châu lục nào không có dân cư bản địa thường trú?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Kênh đào Suez';
    SET @A2 = N'Đồng bằng sông Cửu Long';
    SET @A3 = N'Châu Nam Cực';
    SET @A4 = N'Dòng biển Gulf Stream (Bắc Đại Tây Dương)';
    SET @Dung = N'Châu Nam Cực';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Dòng biển nóng nổi tiếng ảnh hưởng khí hậu Tây Âu là dòng biển nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Bán cầu Bắc và bán cầu Nam';
    SET @A2 = N'Dòng biển Gulf Stream (Bắc Đại Tây Dương)';
    SET @A3 = N'Sahara';
    SET @A4 = N'Canberra';
    SET @Dung = N'Dòng biển Gulf Stream (Bắc Đại Tây Dương)';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: dòng biển nóng nổi tiếng ảnh hưởng khí hậu Tây Âu là dòng biển nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Hà Nội';
    SET @A2 = N'Bán cầu Bắc và bán cầu Nam';
    SET @A3 = N'Vịnh Bắc Bộ';
    SET @A4 = N'Dòng biển Gulf Stream (Bắc Đại Tây Dương)';
    SET @Dung = N'Dòng biển Gulf Stream (Bắc Đại Tây Dương)';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, dòng biển nóng nổi tiếng ảnh hưởng khí hậu Tây Âu là dòng biển nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Fansipan';
    SET @A2 = N'Dòng biển Gulf Stream (Bắc Đại Tây Dương)';
    SET @A3 = N'Everest';
    SET @A4 = N'Châu Nam Cực';
    SET @Dung = N'Dòng biển Gulf Stream (Bắc Đại Tây Dương)';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? dòng biển nóng nổi tiếng ảnh hưởng khí hậu Tây Âu là dòng biển nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Canberra';
    SET @A2 = N'Mông Cổ và Trung Quốc';
    SET @A3 = N'Dòng biển Gulf Stream (Bắc Đại Tây Dương)';
    SET @A4 = N'Châu Á';
    SET @Dung = N'Dòng biển Gulf Stream (Bắc Đại Tây Dương)';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Địa lý
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Địa lý';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: dòng biển nóng nổi tiếng ảnh hưởng khí hậu Tây Âu là dòng biển nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Tokyo';
    SET @A2 = N'Mông Cổ và Trung Quốc';
    SET @A3 = N'Châu Á';
    SET @A4 = N'Dòng biển Gulf Stream (Bắc Đại Tây Dương)';
    SET @Dung = N'Dòng biển Gulf Stream (Bắc Đại Tây Dương)';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Nước tinh khiết ở áp suất khí quyển tiêu chuẩn đóng băng ở nhiệt độ nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Electron';
    SET @A2 = N'Proton';
    SET @A3 = N'0 độ C';
    SET @A4 = N'Ampe';
    SET @Dung = N'0 độ C';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: nước tinh khiết ở áp suất khí quyển tiêu chuẩn đóng băng ở nhiệt độ nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Newton';
    SET @A2 = N'0 độ C';
    SET @A3 = N'Electron';
    SET @A4 = N'Proton';
    SET @Dung = N'0 độ C';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, nước tinh khiết ở áp suất khí quyển tiêu chuẩn đóng băng ở nhiệt độ nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Nitơ';
    SET @A2 = N'Ampe';
    SET @A3 = N'Chân không';
    SET @A4 = N'0 độ C';
    SET @Dung = N'0 độ C';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? nước tinh khiết ở áp suất khí quyển tiêu chuẩn đóng băng ở nhiệt độ nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Quang hợp';
    SET @A2 = N'Proton';
    SET @A3 = N'0 độ C';
    SET @A4 = N'Lực hấp dẫn';
    SET @Dung = N'0 độ C';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: nước tinh khiết ở áp suất khí quyển tiêu chuẩn đóng băng ở nhiệt độ nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Vitamin D';
    SET @A2 = N'Nitơ';
    SET @A3 = N'H2O';
    SET @A4 = N'0 độ C';
    SET @Dung = N'0 độ C';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Nước tinh khiết ở áp suất khí quyển tiêu chuẩn sôi ở nhiệt độ nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Chân không';
    SET @A2 = N'Tế bào';
    SET @A3 = N'100 độ C';
    SET @A4 = N'Tim';
    SET @Dung = N'100 độ C';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: nước tinh khiết ở áp suất khí quyển tiêu chuẩn sôi ở nhiệt độ nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Nitơ';
    SET @A2 = N'0 độ C';
    SET @A3 = N'100 độ C';
    SET @A4 = N'Tim';
    SET @Dung = N'100 độ C';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, nước tinh khiết ở áp suất khí quyển tiêu chuẩn sôi ở nhiệt độ nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Ampe';
    SET @A2 = N'100 độ C';
    SET @A3 = N'Oxy';
    SET @A4 = N'H2O';
    SET @Dung = N'100 độ C';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? nước tinh khiết ở áp suất khí quyển tiêu chuẩn sôi ở nhiệt độ nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Electron';
    SET @A2 = N'Chân không';
    SET @A3 = N'Proton';
    SET @A4 = N'100 độ C';
    SET @Dung = N'100 độ C';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: nước tinh khiết ở áp suất khí quyển tiêu chuẩn sôi ở nhiệt độ nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'100 độ C';
    SET @A2 = N'Sao Thủy';
    SET @A3 = N'0 độ C';
    SET @A4 = N'Electron';
    SET @Dung = N'100 độ C';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Công thức hóa học của nước là gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Oxy';
    SET @A2 = N'H2O';
    SET @A3 = N'Lực hấp dẫn';
    SET @A4 = N'Sự hóa hơi';
    SET @Dung = N'H2O';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: công thức hóa học của nước là gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Vitamin D';
    SET @A2 = N'Ampe';
    SET @A3 = N'Sự hóa hơi';
    SET @A4 = N'H2O';
    SET @Dung = N'H2O';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, công thức hóa học của nước là gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Chân không';
    SET @A2 = N'Lực hấp dẫn';
    SET @A3 = N'H2O';
    SET @A4 = N'Lưu giữ và truyền đạt thông tin di truyền';
    SET @Dung = N'H2O';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? công thức hóa học của nước là gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Chân không';
    SET @A2 = N'H2O';
    SET @A3 = N'Sự hóa hơi';
    SET @A4 = N'Oxy';
    SET @Dung = N'H2O';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: công thức hóa học của nước là gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Tim';
    SET @A2 = N'H2O';
    SET @A3 = N'Vitamin D';
    SET @A4 = N'Lưu giữ và truyền đạt thông tin di truyền';
    SET @Dung = N'H2O';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Khí chiếm tỉ lệ lớn nhất trong khí quyển Trái Đất là khí nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Ampe';
    SET @A2 = N'Nitơ';
    SET @A3 = N'Sao Thủy';
    SET @A4 = N'Quang hợp';
    SET @Dung = N'Nitơ';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: khí chiếm tỉ lệ lớn nhất trong khí quyển Trái Đất là khí nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Sự hóa hơi';
    SET @A2 = N'Oxy';
    SET @A3 = N'Nitơ';
    SET @A4 = N'Tế bào';
    SET @Dung = N'Nitơ';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, khí chiếm tỉ lệ lớn nhất trong khí quyển Trái Đất là khí nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'0 độ C';
    SET @A2 = N'100 độ C';
    SET @A3 = N'Nitơ';
    SET @A4 = N'Chân không';
    SET @Dung = N'Nitơ';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? khí chiếm tỉ lệ lớn nhất trong khí quyển Trái Đất là khí nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Chân không';
    SET @A2 = N'Ampe';
    SET @A3 = N'Sao Thủy';
    SET @A4 = N'Nitơ';
    SET @Dung = N'Nitơ';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: khí chiếm tỉ lệ lớn nhất trong khí quyển Trái Đất là khí nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'H2O';
    SET @A2 = N'Lực hấp dẫn';
    SET @A3 = N'Nitơ';
    SET @A4 = N'Chân không';
    SET @Dung = N'Nitơ';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Cơ quan nào bơm máu đi khắp cơ thể người?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Tim';
    SET @A2 = N'Sự hóa hơi';
    SET @A3 = N'Lực hấp dẫn';
    SET @A4 = N'Proton';
    SET @Dung = N'Tim';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: cơ quan nào bơm máu đi khắp cơ thể người?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Lưu giữ và truyền đạt thông tin di truyền';
    SET @A2 = N'Chân không';
    SET @A3 = N'Chân không';
    SET @A4 = N'Tim';
    SET @Dung = N'Tim';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, cơ quan nào bơm máu đi khắp cơ thể người?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Lưu giữ và truyền đạt thông tin di truyền';
    SET @A2 = N'Tim';
    SET @A3 = N'Tế bào';
    SET @A4 = N'Oxy';
    SET @Dung = N'Tim';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? cơ quan nào bơm máu đi khắp cơ thể người?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Chân không';
    SET @A2 = N'Tim';
    SET @A3 = N'Nitơ';
    SET @A4 = N'Vitamin D';
    SET @Dung = N'Tim';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: cơ quan nào bơm máu đi khắp cơ thể người?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Sao Mộc';
    SET @A2 = N'Proton';
    SET @A3 = N'Tim';
    SET @A4 = N'Lực hấp dẫn';
    SET @Dung = N'Tim';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Đơn vị cơ bản cấu tạo nên cơ thể sống là gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'H2O';
    SET @A2 = N'Tế bào';
    SET @A3 = N'Chân không';
    SET @A4 = N'Newton';
    SET @Dung = N'Tế bào';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: đơn vị cơ bản cấu tạo nên cơ thể sống là gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Chân không';
    SET @A2 = N'Oxy';
    SET @A3 = N'Tế bào';
    SET @A4 = N'Electron';
    SET @Dung = N'Tế bào';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, đơn vị cơ bản cấu tạo nên cơ thể sống là gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Sự hóa hơi';
    SET @A2 = N'Tế bào';
    SET @A3 = N'Sao Thủy';
    SET @A4 = N'Chân không';
    SET @Dung = N'Tế bào';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? đơn vị cơ bản cấu tạo nên cơ thể sống là gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Tế bào';
    SET @A2 = N'Nitơ';
    SET @A3 = N'Oxy';
    SET @A4 = N'Sao Mộc';
    SET @Dung = N'Tế bào';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: đơn vị cơ bản cấu tạo nên cơ thể sống là gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Tế bào';
    SET @A2 = N'H2O';
    SET @A3 = N'Tim';
    SET @A4 = N'Sao Thủy';
    SET @Dung = N'Tế bào';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Quá trình cây xanh sử dụng ánh sáng để tạo chất hữu cơ gọi là gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Oxy';
    SET @A2 = N'Vitamin D';
    SET @A3 = N'Ampe';
    SET @A4 = N'Quang hợp';
    SET @Dung = N'Quang hợp';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: quá trình cây xanh sử dụng ánh sáng để tạo chất hữu cơ gọi là gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Oxy';
    SET @A2 = N'Ampe';
    SET @A3 = N'Quang hợp';
    SET @A4 = N'Lực hấp dẫn';
    SET @Dung = N'Quang hợp';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, quá trình cây xanh sử dụng ánh sáng để tạo chất hữu cơ gọi là gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'H2O';
    SET @A2 = N'Nitơ';
    SET @A3 = N'Chân không';
    SET @A4 = N'Quang hợp';
    SET @Dung = N'Quang hợp';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? quá trình cây xanh sử dụng ánh sáng để tạo chất hữu cơ gọi là gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'100 độ C';
    SET @A2 = N'Ampe';
    SET @A3 = N'Quang hợp';
    SET @A4 = N'Tế bào';
    SET @Dung = N'Quang hợp';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: quá trình cây xanh sử dụng ánh sáng để tạo chất hữu cơ gọi là gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Ampe';
    SET @A2 = N'Newton';
    SET @A3 = N'Tế bào';
    SET @A4 = N'Quang hợp';
    SET @Dung = N'Quang hợp';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Hành tinh gần Mặt Trời nhất là hành tinh nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Sự hóa hơi';
    SET @A2 = N'Ampe';
    SET @A3 = N'Lưu giữ và truyền đạt thông tin di truyền';
    SET @A4 = N'Sao Thủy';
    SET @Dung = N'Sao Thủy';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: hành tinh gần Mặt Trời nhất là hành tinh nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Tim';
    SET @A2 = N'Lực hấp dẫn';
    SET @A3 = N'Sao Thủy';
    SET @A4 = N'H2O';
    SET @Dung = N'Sao Thủy';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, hành tinh gần Mặt Trời nhất là hành tinh nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Sao Thủy';
    SET @A2 = N'Sao Mộc';
    SET @A3 = N'Tế bào';
    SET @A4 = N'Lưu giữ và truyền đạt thông tin di truyền';
    SET @Dung = N'Sao Thủy';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? hành tinh gần Mặt Trời nhất là hành tinh nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Sao Thủy';
    SET @A2 = N'H2O';
    SET @A3 = N'Chân không';
    SET @A4 = N'Quang hợp';
    SET @Dung = N'Sao Thủy';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: hành tinh gần Mặt Trời nhất là hành tinh nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Sao Thủy';
    SET @A2 = N'Lực hấp dẫn';
    SET @A3 = N'Electron';
    SET @A4 = N'Nitơ';
    SET @Dung = N'Sao Thủy';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Hành tinh lớn nhất trong Hệ Mặt Trời là hành tinh nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Sao Mộc';
    SET @A2 = N'H2O';
    SET @A3 = N'Sao Thủy';
    SET @A4 = N'Lưu giữ và truyền đạt thông tin di truyền';
    SET @Dung = N'Sao Mộc';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: hành tinh lớn nhất trong Hệ Mặt Trời là hành tinh nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Sao Mộc';
    SET @A2 = N'Chân không';
    SET @A3 = N'Lưu giữ và truyền đạt thông tin di truyền';
    SET @A4 = N'Tim';
    SET @Dung = N'Sao Mộc';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, hành tinh lớn nhất trong Hệ Mặt Trời là hành tinh nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Lực hấp dẫn';
    SET @A2 = N'Tim';
    SET @A3 = N'Ampe';
    SET @A4 = N'Sao Mộc';
    SET @Dung = N'Sao Mộc';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? hành tinh lớn nhất trong Hệ Mặt Trời là hành tinh nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Chân không';
    SET @A2 = N'Sao Mộc';
    SET @A3 = N'Newton';
    SET @A4 = N'Oxy';
    SET @Dung = N'Sao Mộc';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: hành tinh lớn nhất trong Hệ Mặt Trời là hành tinh nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Sao Mộc';
    SET @A2 = N'Tim';
    SET @A3 = N'Chân không';
    SET @A4 = N'Lưu giữ và truyền đạt thông tin di truyền';
    SET @Dung = N'Sao Mộc';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Lực hút giữa các vật có khối lượng gọi là gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Lực hấp dẫn';
    SET @A2 = N'Chân không';
    SET @A3 = N'Chân không';
    SET @A4 = N'Lưu giữ và truyền đạt thông tin di truyền';
    SET @Dung = N'Lực hấp dẫn';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: lực hút giữa các vật có khối lượng gọi là gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Lực hấp dẫn';
    SET @A2 = N'Proton';
    SET @A3 = N'0 độ C';
    SET @A4 = N'Tim';
    SET @Dung = N'Lực hấp dẫn';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, lực hút giữa các vật có khối lượng gọi là gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'0 độ C';
    SET @A2 = N'Tế bào';
    SET @A3 = N'Lực hấp dẫn';
    SET @A4 = N'Proton';
    SET @Dung = N'Lực hấp dẫn';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? lực hút giữa các vật có khối lượng gọi là gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'100 độ C';
    SET @A2 = N'Lực hấp dẫn';
    SET @A3 = N'Oxy';
    SET @A4 = N'Tim';
    SET @Dung = N'Lực hấp dẫn';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: lực hút giữa các vật có khối lượng gọi là gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Chân không';
    SET @A2 = N'Nitơ';
    SET @A3 = N'Lực hấp dẫn';
    SET @A4 = N'Proton';
    SET @Dung = N'Lực hấp dẫn';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Đơn vị đo cường độ dòng điện trong hệ SI là gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Lực hấp dẫn';
    SET @A2 = N'100 độ C';
    SET @A3 = N'Chân không';
    SET @A4 = N'Ampe';
    SET @Dung = N'Ampe';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: đơn vị đo cường độ dòng điện trong hệ SI là gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Ampe';
    SET @A2 = N'Tim';
    SET @A3 = N'Oxy';
    SET @A4 = N'Newton';
    SET @Dung = N'Ampe';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, đơn vị đo cường độ dòng điện trong hệ SI là gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Newton';
    SET @A2 = N'Ampe';
    SET @A3 = N'Proton';
    SET @A4 = N'Quang hợp';
    SET @Dung = N'Ampe';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? đơn vị đo cường độ dòng điện trong hệ SI là gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Lưu giữ và truyền đạt thông tin di truyền';
    SET @A2 = N'Sao Thủy';
    SET @A3 = N'H2O';
    SET @A4 = N'Ampe';
    SET @Dung = N'Ampe';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: đơn vị đo cường độ dòng điện trong hệ SI là gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Quang hợp';
    SET @A2 = N'Ampe';
    SET @A3 = N'Chân không';
    SET @A4 = N'Tim';
    SET @Dung = N'Ampe';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Đơn vị đo lực trong hệ SI là gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Newton';
    SET @A2 = N'Sao Mộc';
    SET @A3 = N'Tim';
    SET @A4 = N'Lực hấp dẫn';
    SET @Dung = N'Newton';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: đơn vị đo lực trong hệ SI là gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Newton';
    SET @A2 = N'Proton';
    SET @A3 = N'Chân không';
    SET @A4 = N'Oxy';
    SET @Dung = N'Newton';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, đơn vị đo lực trong hệ SI là gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Proton';
    SET @A2 = N'Newton';
    SET @A3 = N'Sao Mộc';
    SET @A4 = N'0 độ C';
    SET @Dung = N'Newton';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? đơn vị đo lực trong hệ SI là gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Newton';
    SET @A2 = N'Lưu giữ và truyền đạt thông tin di truyền';
    SET @A3 = N'Lực hấp dẫn';
    SET @A4 = N'Quang hợp';
    SET @Dung = N'Newton';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: đơn vị đo lực trong hệ SI là gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Tim';
    SET @A2 = N'Oxy';
    SET @A3 = N'Newton';
    SET @A4 = N'H2O';
    SET @Dung = N'Newton';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Nguyên tử gồm hạt nhân và lớp vỏ chứa hạt nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Tế bào';
    SET @A2 = N'Electron';
    SET @A3 = N'0 độ C';
    SET @A4 = N'Newton';
    SET @Dung = N'Electron';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: nguyên tử gồm hạt nhân và lớp vỏ chứa hạt nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Nitơ';
    SET @A2 = N'Newton';
    SET @A3 = N'Lực hấp dẫn';
    SET @A4 = N'Electron';
    SET @Dung = N'Electron';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, nguyên tử gồm hạt nhân và lớp vỏ chứa hạt nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Tim';
    SET @A2 = N'Electron';
    SET @A3 = N'Lưu giữ và truyền đạt thông tin di truyền';
    SET @A4 = N'H2O';
    SET @Dung = N'Electron';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? nguyên tử gồm hạt nhân và lớp vỏ chứa hạt nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Lực hấp dẫn';
    SET @A2 = N'Vitamin D';
    SET @A3 = N'Electron';
    SET @A4 = N'H2O';
    SET @Dung = N'Electron';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: nguyên tử gồm hạt nhân và lớp vỏ chứa hạt nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Electron';
    SET @A2 = N'Sao Mộc';
    SET @A3 = N'Oxy';
    SET @A4 = N'100 độ C';
    SET @Dung = N'Electron';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Hạt mang điện tích dương trong hạt nhân nguyên tử là gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'0 độ C';
    SET @A2 = N'Tim';
    SET @A3 = N'Vitamin D';
    SET @A4 = N'Proton';
    SET @Dung = N'Proton';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: hạt mang điện tích dương trong hạt nhân nguyên tử là gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Sao Mộc';
    SET @A2 = N'Chân không';
    SET @A3 = N'Proton';
    SET @A4 = N'H2O';
    SET @Dung = N'Proton';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, hạt mang điện tích dương trong hạt nhân nguyên tử là gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Chân không';
    SET @A2 = N'Chân không';
    SET @A3 = N'Sự hóa hơi';
    SET @A4 = N'Proton';
    SET @Dung = N'Proton';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? hạt mang điện tích dương trong hạt nhân nguyên tử là gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Sao Mộc';
    SET @A2 = N'Chân không';
    SET @A3 = N'Proton';
    SET @A4 = N'H2O';
    SET @Dung = N'Proton';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: hạt mang điện tích dương trong hạt nhân nguyên tử là gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'0 độ C';
    SET @A2 = N'Proton';
    SET @A3 = N'Chân không';
    SET @A4 = N'Sao Thủy';
    SET @Dung = N'Proton';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Khí cần thiết cho phần lớn quá trình hô hấp hiếu khí là khí nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Newton';
    SET @A2 = N'Oxy';
    SET @A3 = N'H2O';
    SET @A4 = N'0 độ C';
    SET @Dung = N'Oxy';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: khí cần thiết cho phần lớn quá trình hô hấp hiếu khí là khí nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'100 độ C';
    SET @A2 = N'Vitamin D';
    SET @A3 = N'0 độ C';
    SET @A4 = N'Oxy';
    SET @Dung = N'Oxy';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, khí cần thiết cho phần lớn quá trình hô hấp hiếu khí là khí nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Chân không';
    SET @A2 = N'100 độ C';
    SET @A3 = N'Proton';
    SET @A4 = N'Oxy';
    SET @Dung = N'Oxy';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? khí cần thiết cho phần lớn quá trình hô hấp hiếu khí là khí nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Proton';
    SET @A2 = N'Oxy';
    SET @A3 = N'H2O';
    SET @A4 = N'100 độ C';
    SET @Dung = N'Oxy';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: khí cần thiết cho phần lớn quá trình hô hấp hiếu khí là khí nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Tế bào';
    SET @A2 = N'Oxy';
    SET @A3 = N'Lưu giữ và truyền đạt thông tin di truyền';
    SET @A4 = N'100 độ C';
    SET @Dung = N'Oxy';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Vitamin nào được da tổng hợp khi tiếp xúc với ánh nắng phù hợp?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Sự hóa hơi';
    SET @A2 = N'0 độ C';
    SET @A3 = N'Lưu giữ và truyền đạt thông tin di truyền';
    SET @A4 = N'Vitamin D';
    SET @Dung = N'Vitamin D';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: vitamin nào được da tổng hợp khi tiếp xúc với ánh nắng phù hợp?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Sự hóa hơi';
    SET @A2 = N'Chân không';
    SET @A3 = N'Oxy';
    SET @A4 = N'Vitamin D';
    SET @Dung = N'Vitamin D';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, vitamin nào được da tổng hợp khi tiếp xúc với ánh nắng phù hợp?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Sao Mộc';
    SET @A2 = N'Newton';
    SET @A3 = N'Lưu giữ và truyền đạt thông tin di truyền';
    SET @A4 = N'Vitamin D';
    SET @Dung = N'Vitamin D';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? vitamin nào được da tổng hợp khi tiếp xúc với ánh nắng phù hợp?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Vitamin D';
    SET @A2 = N'H2O';
    SET @A3 = N'Nitơ';
    SET @A4 = N'Tế bào';
    SET @Dung = N'Vitamin D';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: vitamin nào được da tổng hợp khi tiếp xúc với ánh nắng phù hợp?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'100 độ C';
    SET @A2 = N'Chân không';
    SET @A3 = N'Vitamin D';
    SET @A4 = N'Electron';
    SET @Dung = N'Vitamin D';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'DNA có vai trò nổi bật nào trong tế bào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Tim';
    SET @A2 = N'Vitamin D';
    SET @A3 = N'100 độ C';
    SET @A4 = N'Lưu giữ và truyền đạt thông tin di truyền';
    SET @Dung = N'Lưu giữ và truyền đạt thông tin di truyền';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: dNA có vai trò nổi bật nào trong tế bào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'0 độ C';
    SET @A2 = N'Proton';
    SET @A3 = N'Tim';
    SET @A4 = N'Lưu giữ và truyền đạt thông tin di truyền';
    SET @Dung = N'Lưu giữ và truyền đạt thông tin di truyền';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, dNA có vai trò nổi bật nào trong tế bào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Lưu giữ và truyền đạt thông tin di truyền';
    SET @A2 = N'Newton';
    SET @A3 = N'Vitamin D';
    SET @A4 = N'Sự hóa hơi';
    SET @Dung = N'Lưu giữ và truyền đạt thông tin di truyền';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? dNA có vai trò nổi bật nào trong tế bào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Lưu giữ và truyền đạt thông tin di truyền';
    SET @A2 = N'Tim';
    SET @A3 = N'Nitơ';
    SET @A4 = N'0 độ C';
    SET @Dung = N'Lưu giữ và truyền đạt thông tin di truyền';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: dNA có vai trò nổi bật nào trong tế bào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Vitamin D';
    SET @A2 = N'Lưu giữ và truyền đạt thông tin di truyền';
    SET @A3 = N'Lực hấp dẫn';
    SET @A4 = N'Quang hợp';
    SET @Dung = N'Lưu giữ và truyền đạt thông tin di truyền';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Âm thanh không truyền được trong môi trường nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Lưu giữ và truyền đạt thông tin di truyền';
    SET @A2 = N'Sự hóa hơi';
    SET @A3 = N'Chân không';
    SET @A4 = N'Tim';
    SET @Dung = N'Chân không';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: âm thanh không truyền được trong môi trường nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Chân không';
    SET @A2 = N'100 độ C';
    SET @A3 = N'Nitơ';
    SET @A4 = N'Quang hợp';
    SET @Dung = N'Chân không';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, âm thanh không truyền được trong môi trường nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Chân không';
    SET @A2 = N'Lực hấp dẫn';
    SET @A3 = N'Tim';
    SET @A4 = N'Quang hợp';
    SET @Dung = N'Chân không';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? âm thanh không truyền được trong môi trường nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Lực hấp dẫn';
    SET @A2 = N'Chân không';
    SET @A3 = N'Tế bào';
    SET @A4 = N'Ampe';
    SET @Dung = N'Chân không';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: âm thanh không truyền được trong môi trường nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Lực hấp dẫn';
    SET @A2 = N'Quang hợp';
    SET @A3 = N'Proton';
    SET @A4 = N'Chân không';
    SET @Dung = N'Chân không';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Ánh sáng truyền nhanh nhất trong môi trường nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Tim';
    SET @A2 = N'Chân không';
    SET @A3 = N'Nitơ';
    SET @A4 = N'Proton';
    SET @Dung = N'Chân không';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: ánh sáng truyền nhanh nhất trong môi trường nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'100 độ C';
    SET @A2 = N'Lưu giữ và truyền đạt thông tin di truyền';
    SET @A3 = N'Nitơ';
    SET @A4 = N'Chân không';
    SET @Dung = N'Chân không';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, ánh sáng truyền nhanh nhất trong môi trường nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Chân không';
    SET @A2 = N'Electron';
    SET @A3 = N'Vitamin D';
    SET @A4 = N'Lưu giữ và truyền đạt thông tin di truyền';
    SET @Dung = N'Chân không';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? ánh sáng truyền nhanh nhất trong môi trường nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Tế bào';
    SET @A2 = N'Chân không';
    SET @A3 = N'Quang hợp';
    SET @A4 = N'Newton';
    SET @Dung = N'Chân không';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: ánh sáng truyền nhanh nhất trong môi trường nào?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Newton';
    SET @A2 = N'Nitơ';
    SET @A3 = N'Chân không';
    SET @A4 = N'Sao Thủy';
    SET @Dung = N'Chân không';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Hiện tượng nước chuyển từ thể lỏng sang thể khí gọi là gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Vitamin D';
    SET @A2 = N'Lực hấp dẫn';
    SET @A3 = N'Sự hóa hơi';
    SET @A4 = N'Sao Mộc';
    SET @Dung = N'Sự hóa hơi';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Chọn nhận định đúng: hiện tượng nước chuyển từ thể lỏng sang thể khí gọi là gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Sự hóa hơi';
    SET @A2 = N'0 độ C';
    SET @A3 = N'Nitơ';
    SET @A4 = N'Electron';
    SET @Dung = N'Sự hóa hơi';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Trong kiến thức phổ thông, hiện tượng nước chuyển từ thể lỏng sang thể khí gọi là gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Sao Thủy';
    SET @A2 = N'Ampe';
    SET @A3 = N'Sao Mộc';
    SET @A4 = N'Sự hóa hơi';
    SET @Dung = N'Sự hóa hơi';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Phát biểu nào sau đây đúng? hiện tượng nước chuyển từ thể lỏng sang thể khí gọi là gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Lưu giữ và truyền đạt thông tin di truyền';
    SET @A2 = N'Chân không';
    SET @A3 = N'Sự hóa hơi';
    SET @A4 = N'H2O';
    SET @Dung = N'Sự hóa hơi';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    -- Khoa học
    SELECT @MaChuDe = MaChuDe FROM @TopicMap WHERE TenChuDe = N'Khoa học';
    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi) VALUES (@MaChuDe, N'Câu hỏi kiểm tra kiến thức: hiện tượng nước chuyển từ thể lỏng sang thể khí gọi là gì?');
    SET @MaCauHoi = CONVERT(INT, SCOPE_IDENTITY());
    SET @A1 = N'Sao Thủy';
    SET @A2 = N'Proton';
    SET @A3 = N'Sự hóa hơi';
    SET @A4 = N'Lưu giữ và truyền đạt thông tin di truyền';
    SET @Dung = N'Sự hóa hơi';
    INSERT INTO dbo.DapAn (MaCauHoi, NoiDungDapAn, LaDapAnDung)
    VALUES
      (@MaCauHoi, @A1, CASE WHEN @A1 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A2, CASE WHEN @A2 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A3, CASE WHEN @A3 = @Dung THEN 1 ELSE 0 END),
      (@MaCauHoi, @A4, CASE WHEN @A4 = @Dung THEN 1 ELSE 0 END);

    COMMIT TRANSACTION;
    PRINT N'Đã thêm 500 câu hỏi và 2.000 đáp án.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO

-- KIEM TRA SO LUONG CAU HOI THEO CHU DE
SELECT cd.TenChuDe, COUNT(ch.MaCauHoi) AS SoCauHoi
FROM dbo.ChuDe cd
LEFT JOIN dbo.CauHoi ch ON ch.MaChuDe = cd.MaChuDe
WHERE cd.TenChuDe IN (N'Tin học', N'Toán học', N'Lịch sử', N'Địa lý', N'Khoa học')
GROUP BY cd.TenChuDe
ORDER BY cd.TenChuDe;

-- KIEM TRA CAU HOI KHONG CO DUNG 4 DAP AN HOAC KHONG CO DUNG 1 DAP AN DUNG
SELECT ch.MaCauHoi, ch.NoiDungCauHoi, COUNT(da.MaDapAn) AS SoDapAn,
       SUM(CASE WHEN da.LaDapAnDung = 1 THEN 1 ELSE 0 END) AS SoDapAnDung
FROM dbo.CauHoi ch
LEFT JOIN dbo.DapAn da ON da.MaCauHoi = ch.MaCauHoi
GROUP BY ch.MaCauHoi, ch.NoiDungCauHoi
HAVING COUNT(da.MaDapAn) <> 4
    OR SUM(CASE WHEN da.LaDapAnDung = 1 THEN 1 ELSE 0 END) <> 1;

;
/*
    DU LIEU MAU DA DANG - GIOI HAN 10-20 CAU HOI MOI USER

    - CaiDat: du 7 User + 2 Admin, co ca giao dien Sang va Toi.
    - Moi User co tong so 1-20 cau hoi.
    - Moi bai lam co toi da 5 cau; so bai lam tu 1-4 tuy tong so cau.
    - Cac bai lam duoc phan bo qua cac chu de Tin hoc, Toan hoc,
      Lich su, Dia ly, Khoa hoc.
    - Dap an duoc chon co ca dung va sai.
    - Diem danh: 10-30 ngay / User.
    - ThongKeNguoiDung va XepHangChuDe duoc tinh lai tu du lieu tao ra.
    Yeu cau: da co NguoiDung, CapBac, ChuDe, CauHoi, DapAn.
    Nen chay mot lan tren bo du lieu mau chua tao bai lam.
    Script khong xoa du lieu cu.
*/

SET NOCOUNT ON;
SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    ------------------------------------------------------------
    -- KIEM TRA DU LIEU DAU VAO
    ------------------------------------------------------------
    IF (SELECT COUNT(*) FROM dbo.NguoiDung WHERE QuyenTruyCap=N'User') < 7
        THROW 50401, N'Can co it nhat 7 tai khoan User.', 1;

    IF (SELECT COUNT(*) FROM dbo.NguoiDung WHERE QuyenTruyCap=N'Admin') < 2
        THROW 50402, N'Can co it nhat 2 tai khoan Admin.', 1;

    IF (SELECT COUNT(DISTINCT TenChuDe)
        FROM dbo.ChuDe
        WHERE TenChuDe IN (N'Tin học',N'Toán học',N'Lịch sử',N'Địa lý',N'Khoa học')) <> 5
        THROW 50403, N'Bang ChuDe phai co du 5 chu de yeu cau.', 1;

    IF EXISTS (
        SELECT cd.MaChuDe
        FROM dbo.ChuDe cd
        WHERE cd.TenChuDe IN (N'Tin học',N'Toán học',N'Lịch sử',N'Địa lý',N'Khoa học')
          AND (
              SELECT COUNT(*) FROM (
                  SELECT ch.MaCauHoi
                  FROM dbo.CauHoi ch
                  JOIN dbo.DapAn da ON da.MaCauHoi=ch.MaCauHoi
                  WHERE ch.MaChuDe=cd.MaChuDe
                  GROUP BY ch.MaCauHoi
                  HAVING COUNT(*)=4
                     AND SUM(CASE WHEN da.LaDapAnDung=1 THEN 1 ELSE 0 END)=1
              ) q
          ) < 5
    )
        THROW 50404, N'Moi chu de can it nhat 5 cau hoi co du 4 dap an va 1 dap an dung.', 1;

    ------------------------------------------------------------
    --  CAI DAT CHO 7 USER + 2 ADMIN
    ------------------------------------------------------------
    UPDATE c
    SET GiaoDien = CASE WHEN nd.MaNguoiDung % 2 = 0 THEN N'Tối' ELSE N'Sáng' END
    FROM dbo.CaiDat c
    JOIN dbo.NguoiDung nd ON nd.MaNguoiDung=c.MaNguoiDung
    WHERE nd.QuyenTruyCap IN (N'User',N'Admin');

    INSERT INTO dbo.CaiDat(MaNguoiDung,GiaoDien)
    SELECT nd.MaNguoiDung,
           CASE WHEN nd.MaNguoiDung % 2 = 0 THEN N'Tối' ELSE N'Sáng' END
    FROM dbo.NguoiDung nd
    WHERE nd.QuyenTruyCap IN (N'User',N'Admin')
      AND NOT EXISTS (
          SELECT 1 FROM dbo.CaiDat c WHERE c.MaNguoiDung=nd.MaNguoiDung
      );

    ------------------------------------------------------------
    -- LAP KE HOACH: MOI USER CO TONG 1-20 CAU HOI
    --    Moi bai toi da 5 cau; so bai lam tu 1 den 4.
    ------------------------------------------------------------
    DECLARE @Topics TABLE(
        STT INT PRIMARY KEY,
        MaChuDe INT NOT NULL
    );

    INSERT INTO @Topics(STT,MaChuDe)
    SELECT ROW_NUMBER() OVER(ORDER BY MaChuDe),MaChuDe
    FROM dbo.ChuDe
    WHERE TenChuDe IN (N'Tin học',N'Toán học',N'Lịch sử',N'Địa lý',N'Khoa học');

    DECLARE @Plan TABLE(
        MaNguoiDung INT NOT NULL,
        LanThu INT NOT NULL,
        MaChuDe INT NOT NULL,
        SoCau INT NOT NULL,
        PRIMARY KEY(MaNguoiDung,LanThu)
    );

    -- Tong cau cua moi User duoc phan bo tu 1 den 20.
    -- Vi du: 1-5 cau = 1 bai; 6-10 cau = 2 bai; ...; 16-20 cau = 4 bai.
    INSERT INTO @Plan(MaNguoiDung,LanThu,MaChuDe,SoCau)
    SELECT nd.MaNguoiDung,n.LanThu,t.MaChuDe,
           CASE
               WHEN target.SoCauTong - ((n.LanThu-1)*5) >= 5 THEN 5
               ELSE target.SoCauTong - ((n.LanThu-1)*5)
           END AS SoCau
    FROM dbo.NguoiDung nd
    CROSS APPLY (
        SELECT 1 + ((nd.MaNguoiDung*3) % 20) AS SoCauTong
    ) target
    CROSS APPLY (
        SELECT TOP ((target.SoCauTong + 4) / 5)
               ROW_NUMBER() OVER(ORDER BY (SELECT NULL)) AS LanThu
        FROM sys.all_objects
    ) n
    JOIN @Topics t
      ON t.STT = ((nd.MaNguoiDung + n.LanThu - 2) % 5) + 1
    WHERE nd.QuyenTruyCap=N'User';

    ------------------------------------------------------------
    --CHON 5 CAU HOI / BAI LAM VA TAO DAP AN DA CHON
    ------------------------------------------------------------
    DECLARE @Answers TABLE(
        MaNguoiDung INT NOT NULL,
        LanThu INT NOT NULL,
        MaChuDe INT NOT NULL,
        MaCauHoi INT NOT NULL,
        ThuTuCau INT NOT NULL,
        MaDapAn INT NOT NULL,
        Dung BIT NOT NULL,
        PRIMARY KEY(MaNguoiDung,LanThu,MaCauHoi)
    );

    ;WITH ValidQuestions AS (
        SELECT ch.MaChuDe,ch.MaCauHoi
        FROM dbo.CauHoi ch
        JOIN dbo.DapAn da ON da.MaCauHoi=ch.MaCauHoi
        GROUP BY ch.MaChuDe,ch.MaCauHoi
        HAVING COUNT(da.MaDapAn)=4
           AND SUM(CASE WHEN da.LaDapAnDung=1 THEN 1 ELSE 0 END)=1
    ),
    RankedQuestions AS (
        SELECT p.MaNguoiDung,p.LanThu,p.MaChuDe,p.SoCau,vq.MaCauHoi,
               ROW_NUMBER() OVER(
                   PARTITION BY p.MaNguoiDung,p.LanThu
                   ORDER BY CHECKSUM(p.MaNguoiDung,p.LanThu,vq.MaCauHoi)
               ) AS ThuTuCau
        FROM @Plan p
        JOIN ValidQuestions vq ON vq.MaChuDe=p.MaChuDe
    )
    INSERT INTO @Answers
        (MaNguoiDung,LanThu,MaChuDe,MaCauHoi,ThuTuCau,MaDapAn,Dung)
    SELECT rq.MaNguoiDung,rq.LanThu,rq.MaChuDe,rq.MaCauHoi,
           CONVERT(INT,rq.ThuTuCau),picked.MaDapAn,picked.LaDapAnDung
    FROM RankedQuestions rq
    CROSS APPLY (
        SELECT TOP (1) da.MaDapAn,da.LaDapAnDung
        FROM dbo.DapAn da
        WHERE da.MaCauHoi=rq.MaCauHoi
          AND da.LaDapAnDung =
              CASE
                  WHEN (rq.MaNguoiDung + rq.LanThu + rq.ThuTuCau) % 4 = 0
                  THEN 0 ELSE 1
              END
        ORDER BY CHECKSUM(da.MaDapAn,rq.MaNguoiDung,rq.LanThu)
    ) picked
    JOIN @Plan p
      ON p.MaNguoiDung=rq.MaNguoiDung
     AND p.LanThu=rq.LanThu
    WHERE rq.ThuTuCau <= rq.SoCau;

    IF EXISTS (
        SELECT p.MaNguoiDung,p.LanThu
        FROM @Plan p
        LEFT JOIN @Answers a
          ON a.MaNguoiDung=p.MaNguoiDung AND a.LanThu=p.LanThu
        GROUP BY p.MaNguoiDung,p.LanThu,p.SoCau
        HAVING COUNT(a.MaCauHoi) <> p.SoCau
    )
        THROW 50405, N'Khong chon du so cau hoi theo ke hoach cho mot bai lam. Kiem tra ngan hang cau hoi cua tung chu de.', 1;

    ------------------------------------------------------------
    -- TAO BAI LAM, CHI TIET VA LICH SU TRA LOI
    ------------------------------------------------------------
    DECLARE @NewAttempts TABLE(
        MaBaiLam INT PRIMARY KEY,
        MaNguoiDung INT NOT NULL,
        LanThu INT NOT NULL,
        MaChuDe INT NOT NULL
    );

    DECLARE @AttemptStats TABLE(
        MaNguoiDung INT NOT NULL,
        LanThu INT NOT NULL,
        MaChuDe INT NOT NULL,
        SoDung INT NOT NULL,
        SoSai INT NOT NULL,
        TongDiem INT NOT NULL,
        PRIMARY KEY(MaNguoiDung,LanThu)
    );

    INSERT INTO @AttemptStats
        (MaNguoiDung,LanThu,MaChuDe,SoDung,SoSai,TongDiem)
    SELECT MaNguoiDung,LanThu,MaChuDe,
           SUM(CASE WHEN Dung=1 THEN 1 ELSE 0 END),
           SUM(CASE WHEN Dung=0 THEN 1 ELSE 0 END),
           SUM(CASE WHEN Dung=1 THEN 10 ELSE 0 END)
    FROM @Answers
    GROUP BY MaNguoiDung,LanThu,MaChuDe;

    MERGE dbo.BaiLam AS target
    USING (
        SELECT s.*,
               DATEADD(MINUTE,-(s.MaNguoiDung*13+s.LanThu*19),
                   DATEADD(DAY,-((s.MaNguoiDung+s.LanThu*3)%25),GETDATE())) AS BatDau
        FROM @AttemptStats s
    ) AS src
    ON 1=0
    WHEN NOT MATCHED THEN
        INSERT(MaNguoiDung,MaChuDe,SoCauDung,SoCauSai,TongDiem,ThoiGianBatDau,ThoiGianKetThuc)
        VALUES(src.MaNguoiDung,src.MaChuDe,src.SoDung,src.SoSai,src.TongDiem,
               src.BatDau,DATEADD(MINUTE,5+(src.LanThu%7),src.BatDau))
    OUTPUT inserted.MaBaiLam,src.MaNguoiDung,src.LanThu,src.MaChuDe
        INTO @NewAttempts(MaBaiLam,MaNguoiDung,LanThu,MaChuDe);

    INSERT INTO dbo.ChiTietLamBai(MaBaiLam,MaCauHoi,ThuTuCau)
    SELECT na.MaBaiLam,a.MaCauHoi,a.ThuTuCau
    FROM @NewAttempts na
    JOIN @Answers a
      ON a.MaNguoiDung=na.MaNguoiDung
     AND a.LanThu=na.LanThu;

    INSERT INTO dbo.LichSuTraLoi
        (MaBaiLam,MaNguoiDung,MaCauHoi,MaDapAnDaChon,TrangThaiDungSai,ThoiGianTraLoi)
    SELECT na.MaBaiLam,na.MaNguoiDung,a.MaCauHoi,a.MaDapAn,a.Dung,
           DATEADD(MINUTE,a.ThuTuCau,DATEADD(DAY,-((na.MaNguoiDung+na.LanThu*3)%25),GETDATE()))
    FROM @NewAttempts na
    JOIN @Answers a
      ON a.MaNguoiDung=na.MaNguoiDung
     AND a.LanThu=na.LanThu;

    ------------------------------------------------------------
    --  THONG KE CHO 7 USER (TINH TU LICH SU TRA LOI)
    ------------------------------------------------------------
    ;WITH S AS (
        SELECT nd.MaNguoiDung,COUNT(ls.MaLichSu) AS DaTraLoi,
               COALESCE(SUM(CASE WHEN ls.TrangThaiDungSai=1 THEN 1 ELSE 0 END),0) AS Dung,
               COALESCE(SUM(CASE WHEN ls.TrangThaiDungSai=0 THEN 1 ELSE 0 END),0) AS Sai
        FROM dbo.NguoiDung nd
        LEFT JOIN dbo.LichSuTraLoi ls ON ls.MaNguoiDung=nd.MaNguoiDung
        WHERE nd.QuyenTruyCap=N'User'
        GROUP BY nd.MaNguoiDung
    )
    UPDATE tk
    SET SoCauDaTraLoi=s.DaTraLoi,TongCauDung=s.Dung,TongCauSai=s.Sai
    FROM dbo.ThongKeNguoiDung tk
    JOIN S s ON s.MaNguoiDung=tk.MaNguoiDung;

    ;WITH S AS (
        SELECT nd.MaNguoiDung,COUNT(ls.MaLichSu) AS DaTraLoi,
               COALESCE(SUM(CASE WHEN ls.TrangThaiDungSai=1 THEN 1 ELSE 0 END),0) AS Dung,
               COALESCE(SUM(CASE WHEN ls.TrangThaiDungSai=0 THEN 1 ELSE 0 END),0) AS Sai
        FROM dbo.NguoiDung nd
        LEFT JOIN dbo.LichSuTraLoi ls ON ls.MaNguoiDung=nd.MaNguoiDung
        WHERE nd.QuyenTruyCap=N'User'
        GROUP BY nd.MaNguoiDung
    )
    INSERT INTO dbo.ThongKeNguoiDung(MaNguoiDung,SoCauDaTraLoi,TongCauDung,TongCauSai)
    SELECT s.MaNguoiDung,s.DaTraLoi,s.Dung,s.Sai
    FROM S s
    WHERE NOT EXISTS(
        SELECT 1 FROM dbo.ThongKeNguoiDung tk WHERE tk.MaNguoiDung=s.MaNguoiDung
    );

    ------------------------------------------------------------
    -- DIEM DANH: 10-30 NGAY / USER
    ------------------------------------------------------------
    ;WITH N AS (
        SELECT 0 AS n UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL
        SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL
        SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL
        SELECT 9 UNION ALL SELECT 10 UNION ALL SELECT 11 UNION ALL
        SELECT 12 UNION ALL SELECT 13 UNION ALL SELECT 14 UNION ALL
        SELECT 15 UNION ALL SELECT 16 UNION ALL SELECT 17 UNION ALL
        SELECT 18 UNION ALL SELECT 19 UNION ALL SELECT 20 UNION ALL
        SELECT 21 UNION ALL SELECT 22 UNION ALL SELECT 23 UNION ALL
        SELECT 24 UNION ALL SELECT 25 UNION ALL SELECT 26 UNION ALL
        SELECT 27 UNION ALL SELECT 28 UNION ALL SELECT 29
    ),
    UserDays AS (
        SELECT MaNguoiDung,10+(MaNguoiDung*7%21) AS SoNgay
        FROM dbo.NguoiDung
        WHERE QuyenTruyCap=N'User'
    )
    INSERT INTO dbo.DiemDanhHangNgay(MaNguoiDung,NgayDiemDanh,DiemNhan,ChuoiDiemDanh)
    SELECT ud.MaNguoiDung,DATEADD(DAY,-n.n,CONVERT(DATE,GETDATE())),
           CASE WHEN n.n%5=0 THEN 10 WHEN n.n%3=0 THEN 8 ELSE 5 END,
           1+(n.n%8)
    FROM UserDays ud CROSS JOIN N
    WHERE n.n<ud.SoNgay
      AND NOT EXISTS(
          SELECT 1 FROM dbo.DiemDanhHangNgay d
          WHERE d.MaNguoiDung=ud.MaNguoiDung
            AND d.NgayDiemDanh=DATEADD(DAY,-n.n,CONVERT(DATE,GETDATE()))
      );

    ------------------------------------------------------------
    -- XEP HANG CHU DE CHO 7 USER
    ------------------------------------------------------------
    ;WITH Scores AS (
        SELECT nd.MaNguoiDung,cd.MaChuDe,
               COALESCE(SUM(bl.TongDiem),0) AS Diem
        FROM dbo.NguoiDung nd
        CROSS JOIN dbo.ChuDe cd
        LEFT JOIN dbo.BaiLam bl
          ON bl.MaNguoiDung=nd.MaNguoiDung AND bl.MaChuDe=cd.MaChuDe
        WHERE nd.QuyenTruyCap=N'User'
          AND cd.TenChuDe IN (N'Tin học',N'Toán học',N'Lịch sử',N'Địa lý',N'Khoa học')
        GROUP BY nd.MaNguoiDung,cd.MaChuDe
    )
    UPDATE xh
    SET DiemSo=s.Diem,
        MaCapBac=(SELECT TOP(1) cb.MaCapBac
                  FROM dbo.CapBac cb
                  WHERE cb.DiemYeuCau<=s.Diem
                  ORDER BY cb.DiemYeuCau DESC)
    FROM dbo.XepHangChuDe xh
    JOIN Scores s ON s.MaNguoiDung=xh.MaNguoiDung AND s.MaChuDe=xh.MaChuDe;

    ;WITH Scores AS (
        SELECT nd.MaNguoiDung,cd.MaChuDe,
               COALESCE(SUM(bl.TongDiem),0) AS Diem
        FROM dbo.NguoiDung nd
        CROSS JOIN dbo.ChuDe cd
        LEFT JOIN dbo.BaiLam bl
          ON bl.MaNguoiDung=nd.MaNguoiDung AND bl.MaChuDe=cd.MaChuDe
        WHERE nd.QuyenTruyCap=N'User'
          AND cd.TenChuDe IN (N'Tin học',N'Toán học',N'Lịch sử',N'Địa lý',N'Khoa học')
        GROUP BY nd.MaNguoiDung,cd.MaChuDe
    )
    INSERT INTO dbo.XepHangChuDe(MaNguoiDung,MaChuDe,DiemSo,MaCapBac)
    SELECT s.MaNguoiDung,s.MaChuDe,s.Diem,
           (SELECT TOP(1) cb.MaCapBac FROM dbo.CapBac cb
            WHERE cb.DiemYeuCau<=s.Diem ORDER BY cb.DiemYeuCau DESC)
    FROM Scores s
    WHERE NOT EXISTS(
        SELECT 1 FROM dbo.XepHangChuDe xh
        WHERE xh.MaNguoiDung=s.MaNguoiDung AND xh.MaChuDe=s.MaChuDe
    );
	
    COMMIT TRANSACTION;
    PRINT N'Da tao du lieu: moi User co tong 1-20 cau hoi; CaiDat du 7 User va 2 Admin.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT>0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO
-- DONG BO DIEM VA CAP BAC VAO BANG NGUOIDUNG
;WITH TongDiem AS
(
    SELECT
        nd.MaNguoiDung,
        ISNULL(SUM(bl.TongDiem), 0) AS Diem
    FROM NguoiDung nd
    LEFT JOIN BaiLam bl
        ON nd.MaNguoiDung = bl.MaNguoiDung
    WHERE nd.QuyenTruyCap = N'User'
    GROUP BY nd.MaNguoiDung
)
UPDATE nd
SET
    nd.DiemSo = td.Diem,
    nd.MaCapBac = cb.MaCapBac
FROM NguoiDung nd
JOIN TongDiem td
    ON nd.MaNguoiDung = td.MaNguoiDung
OUTER APPLY
(
    SELECT TOP 1 MaCapBac
    FROM CapBac
    WHERE DiemYeuCau <= td.Diem
    ORDER BY DiemYeuCau DESC
) cb
WHERE nd.QuyenTruyCap = N'User';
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