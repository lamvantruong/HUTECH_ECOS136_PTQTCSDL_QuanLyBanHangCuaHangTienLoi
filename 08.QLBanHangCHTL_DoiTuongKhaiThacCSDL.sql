USE QLBanHangCHTL;
GO
--==============================================================================================
-- INDEX - Xây dựng chỉ mục
--==============================================================================================
--Cau1:
CREATE NONCLUSTERED INDEX IX_SANPHAM_MaDM_TenSP
ON SANPHAM (MaDM, TenSP)
INCLUDE (GiaBan, SoLuongTon, TrangThai);
GO
-- Truy vấn kiểm chứng (tận dụng trực tiếp Index Seek trên IX_SANPHAM_MaDM_TenSP)
SELECT MaSP, TenSP, GiaBan, SoLuongTon
FROM SANPHAM
WHERE MaDM = 'DM01' AND TenSP LIKE N'Nước%';

---------------------------------
--Cau2:
CREATE NONCLUSTERED INDEX IX_HOADON_NgayLap_TrangThai
ON HOADON (NgayLap, TrangThaiHD)
INCLUDE (MaNV, MaKH, PhuongThucTT, GiamGia, TongThanhToan);
GO

-- Bật thống kê I/O để kiểm tra số trang dữ liệu đọc thực tế (tùy chọn)
SET STATISTICS IO ON;
GO

-- Truy vấn kiểm chứng tận dụng Index Seek trên IX_HOADON_NgayLap_TrangThai
SELECT
    MaHD,
    NgayLap,
    MaNV,
    MaKH,
    PhuongThucTT,
    GiamGia,
    TongThanhToan
FROM HOADON
WHERE NgayLap >= '2026-10-10'
  AND NgayLap <  '2026-10-16'
  AND TrangThaiHD = N'Hoàn tất'
ORDER BY NgayLap ASC;


---------------------------------
--Cau3:
CREATE NONCLUSTERED INDEX IX_CTPN_HanSuDung
ON CHITIETPHIEUNHAP (HanSuDung ASC)
INCLUDE (MaSP, SoLuongNhap, DonGiaNhap);
GO

-- Bật thống kê I/O để theo dõi số trang đọc (tùy chọn)
SET STATISTICS IO ON;
GO

-- Lọc các lô hàng sắp hết hạn trong vòng 30 ngày tính từ mốc 20/10/2026
SELECT
    MaPN,
    MaSP,
    SoLuongNhap,
    DonGiaNhap,
    HanSuDung
FROM CHITIETPHIEUNHAP
WHERE HanSuDung >= '2026-10-20'
  AND HanSuDung <= '2026-11-19'
ORDER BY HanSuDung ASC;



--==============================================================================================
-- VIEW - Xây dựng khung nhìn
--==============================================================================================
--Cau1:
CREATE OR ALTER VIEW vw_CanhBaoTonKhoThap
AS
SELECT
    sp.MaSP,
    sp.TenSP,
    dm.TenDM,
    sp.SoLuongTon,
    sp.MucTonToiThieu,
    (sp.MucTonToiThieu * 2 - sp.SoLuongTon) AS DeXuatNhapThem
FROM SANPHAM sp
JOIN DANHMUC dm ON sp.MaDM = dm.MaDM
WHERE sp.TrangThai = N'Đang kinh doanh'
  AND sp.SoLuongTon <= sp.MucTonToiThieu;
GO

-- Truy vấn kiểm chứng View 1
SELECT * FROM vw_CanhBaoTonKhoThap
ORDER BY SoLuongTon ASC;

---------------------------------
--Cau2:
CREATE OR ALTER VIEW vw_DoanhThuTheoNgay
AS
SELECT
    CAST(NgayLap AS DATE) AS NgayBan,
    COUNT(MaHD)           AS SoHoaDon,
    SUM(GiamGia)          AS TongGiamGia,
    SUM(TongThanhToan)    AS DoanhThuThucThu
FROM HOADON
WHERE TrangThaiHD = N'Hoàn tất'
GROUP BY CAST(NgayLap AS DATE);
GO

-- Truy vấn kiểm chứng View 2
SELECT * FROM vw_DoanhThuTheoNgay
ORDER BY NgayBan ASC;

---------------------------------
--Cau3:
CREATE OR ALTER VIEW vw_TopSanPhamBanChay
AS
SELECT
    sp.MaSP,
    sp.TenSP,
    dm.TenDM,
    SUM(ct.SoLuongBan) AS TongSoLuongBan,
    CAST(ROUND(SUM(ct.SoLuongBan * ct.DonGiaBan * (1 - ct.ChietKhau / 100.0)), 0) AS DECIMAL(18,0)) AS DoanhThuSP
FROM CHITIETHOADON ct
JOIN HOADON hd ON ct.MaHD = hd.MaHD
JOIN SANPHAM sp ON ct.MaSP = sp.MaSP
JOIN DANHMUC dm ON sp.MaDM = dm.MaDM
WHERE hd.TrangThaiHD = N'Hoàn tất'
GROUP BY sp.MaSP, sp.TenSP, dm.TenDM;
GO

-- Truy vấn kiểm chứng View 3 (lấy 6 sản phẩm bán chạy nhất)
SELECT TOP 6 * FROM vw_TopSanPhamBanChay
ORDER BY TongSoLuongBan DESC, DoanhThuSP DESC;



--==============================================================================================
-- STORRE PROCEDURE - Xây dựng thủ tục lưu trữ
--==============================================================================================
--Cau1:
CREATE OR ALTER PROCEDURE sp_TaoHoaDonBanHang
    @MaHD         VARCHAR(12),
    @MaNV         VARCHAR(10),
    @MaKH         VARCHAR(10) = 'KH000',
    @PhuongThucTT NVARCHAR(30),
    @GiamGia      DECIMAL(18,0) = 0,
    @MaSP         VARCHAR(10),
    @SoLuongBan   INT,
    @ChietKhau    DECIMAL(5,2) = 0
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @GiaBan DECIMAL(18,0), @TonHienTai INT, @TrangThaiSP NVARCHAR(30);

        SELECT @GiaBan = GiaBan, @TonHienTai = SoLuongTon, @TrangThaiSP = TrangThai
        FROM SANPHAM WITH (UPDLOCK)
        WHERE MaSP = @MaSP;

        IF @GiaBan IS NULL
            THROW 50001, N'Mã sản phẩm không tồn tại trong hệ thống.', 1;

        IF @TrangThaiSP <> N'Đang kinh doanh'
            THROW 50002, N'Sản phẩm hiện đã tạm ngưng hoặc ngừng bán.', 1;

        IF @TonHienTai < @SoLuongBan
            THROW 50003, N'Số lượng tồn kho không đủ đáp ứng yêu cầu bán hàng.', 1;

        INSERT INTO HOADON (MaHD, NgayLap, MaNV, MaKH, PhuongThucTT, GiamGia, TongThanhToan, TrangThaiHD)
        VALUES (@MaHD, GETDATE(), @MaNV, @MaKH, @PhuongThucTT, @GiamGia, 0, N'Hoàn tất');

        -- Trigger trên CHITIETHOADON sẽ tự động trừ tồn kho và cập nhật TongThanhToan
        INSERT INTO CHITIETHOADON (MaHD, MaSP, SoLuongBan, DonGiaBan, ChietKhau)
        VALUES (@MaHD, @MaSP, @SoLuongBan, @GiaBan, @ChietKhau);

        COMMIT TRANSACTION;
        PRINT N'Lập hóa đơn ' + @MaHD + N' thành công.';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

-- Gọi thủ tục kiểm chứng
EXEC sp_TaoHoaDonBanHang
    @MaHD = 'HD20261009', @MaNV = 'NV02', @MaKH = 'KH001',
    @PhuongThucTT = N'Ví điện tử', @GiamGia = 0,
    @MaSP = 'SP004', @SoLuongBan = 5, @ChietKhau = 0;



---------------------------------
--Cau2:
CREATE OR ALTER PROCEDURE sp_ThongKeDoanhThuTheoKhoangThoiGian
    @TuNgay  DATE,
    @DenNgay DATE
AS
BEGIN
    SET NOCOUNT ON;

    IF @TuNgay > @DenNgay
    BEGIN
        RAISERROR(N'Ngày bắt đầu không được lớn hơn ngày kết thúc.', 16, 1);
        RETURN;
    END;

    SELECT
        PhuongThucTT,
        COUNT(MaHD)        AS SoLuongHD,
        SUM(GiamGia)       AS TongGiamGia,
        SUM(TongThanhToan) AS TongDoanhThu
    FROM HOADON
    WHERE TrangThaiHD = N'Hoàn tất'
      AND CAST(NgayLap AS DATE) BETWEEN @TuNgay AND @DenNgay
    GROUP BY PhuongThucTT
    ORDER BY TongDoanhThu DESC;
END;
GO

-- Gọi thủ tục kiểm chứng giai đoạn 10/10/2026 - 14/10/2026
EXEC sp_ThongKeDoanhThuTheoKhoangThoiGian '2026-10-10', '2026-10-14';


---------------------------------
--Cau3:
CREATE OR ALTER PROCEDURE sp_HuyHoaDonVaHoanTonKho
    @MaHD VARCHAR(12)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @TrangThaiHienTai NVARCHAR(30);
        SELECT @TrangThaiHienTai = TrangThaiHD
        FROM HOADON WITH (UPDLOCK)
        WHERE MaHD = @MaHD;

        IF @TrangThaiHienTai IS NULL
            THROW 50010, N'Không tìm thấy mã hóa đơn cần hủy.', 1;

        IF @TrangThaiHienTai = N'Đã hủy'
            THROW 50011, N'Hóa đơn này đã ở trạng thái Đã hủy trước đó.', 1;

        -- Cập nhật trạng thái hóa đơn
        UPDATE HOADON
        SET TrangThaiHD = N'Đã hủy'
        WHERE MaHD = @MaHD;

        -- Hoàn trả số lượng tồn kho cho tất cả sản phẩm trên hóa đơn
        UPDATE sp
        SET sp.SoLuongTon = sp.SoLuongTon + ct.SoLuongBan
        FROM SANPHAM sp
        JOIN CHITIETHOADON ct ON sp.MaSP = ct.MaSP
        WHERE ct.MaHD = @MaHD;

        COMMIT TRANSACTION;
        PRINT N'Đã hủy hóa đơn ' + @MaHD + N' và hoàn tồn kho đầy đủ.';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

-- Gọi thủ tục kiểm chứng trên hóa đơn vừa tạo HD20261009
EXEC sp_HuyHoaDonVaHoanTonKho @MaHD = 'HD20261009';



---------------------------------
--Cau4:
CREATE OR ALTER PROCEDURE sp_BaoCaoLoHangCanDate
    @NgayKiemTra   DATE = NULL,
    @SoNgayCanhBao INT  = 30
AS
BEGIN
    SET NOCOUNT ON;
    IF @NgayKiemTra IS NULL SET @NgayKiemTra = CAST(GETDATE() AS DATE);

    SELECT
        pn.MaPN,
        sp.MaSP,
        sp.TenSP,
        ncc.TenNCC,
        ct.SoLuongNhap,
        ct.HanSuDung,
        DATEDIFF(DAY, @NgayKiemTra, ct.HanSuDung) AS SoNgayConLai
    FROM CHITIETPHIEUNHAP ct
    JOIN PHIEUNHAP pn   ON ct.MaPN = pn.MaPN
    JOIN SANPHAM sp     ON ct.MaSP = sp.MaSP
    JOIN NHACUNGCAP ncc ON pn.MaNCC = ncc.MaNCC
    WHERE DATEDIFF(DAY, @NgayKiemTra, ct.HanSuDung) BETWEEN 0 AND @SoNgayCanhBao
    ORDER BY SoNgayConLai ASC;
END;
GO

-- Gọi thủ tục kiểm chứng tại mốc ngày 20/10/2026 với ngưỡng cảnh báo 30 ngày
EXEC sp_BaoCaoLoHangCanDate @NgayKiemTra = '2026-10-20', @SoNgayCanhBao = 30;



--==============================================================================================
-- FUNCTION - Xây dựng hàm người dùng định nghĩa
--==============================================================================================
--Cau1:
CREATE OR ALTER FUNCTION fn_TinhThanhTienDongHD
(
    @SoLuong   INT,
    @DonGia    DECIMAL(18,0),
    @ChietKhau DECIMAL(5,2)
)
RETURNS DECIMAL(18,0)
AS
BEGIN
    DECLARE @KetQua DECIMAL(18,0);
    IF @SoLuong <= 0 OR @DonGia <= 0 RETURN 0;
    IF @ChietKhau < 0 SET @ChietKhau = 0;
    IF @ChietKhau > 100 SET @ChietKhau = 100;

    SET @KetQua = CAST(ROUND(@SoLuong * @DonGia * (1 - @ChietKhau / 100.0), 0) AS DECIMAL(18,0));
    RETURN @KetQua;
END;
GO

-- Gọi hàm kiểm chứng trên hóa đơn HD20261003
SELECT
    ct.MaHD, ct.MaSP, sp.TenSP, ct.SoLuongBan, ct.DonGiaBan, ct.ChietKhau,
    dbo.fn_TinhThanhTienDongHD(ct.SoLuongBan, ct.DonGiaBan, ct.ChietKhau) AS ThanhTien
FROM CHITIETHOADON ct
JOIN SANPHAM sp ON ct.MaSP = sp.MaSP
WHERE ct.MaHD = 'HD20261003';



---------------------------------
--Cau2:
CREATE OR ALTER FUNCTION fn_TinhTongChiTieuKhachHang
(
    @MaKH VARCHAR(10)
)
RETURNS DECIMAL(18,0)
AS
BEGIN
    DECLARE @TongChiTieu DECIMAL(18,0);

    SELECT @TongChiTieu = ISNULL(SUM(TongThanhToan), 0)
    FROM HOADON
    WHERE MaKH = @MaKH
      AND TrangThaiHD = N'Hoàn tất';

    RETURN @TongChiTieu;
END;
GO

-- Gọi hàm xếp hạng chi tiêu của các khách hàng thành viên
SELECT
    MaKH, HoTen, HangThanhVien,
    dbo.fn_TinhTongChiTieuKhachHang(MaKH) AS TongChiTieu
FROM KHACHHANG
WHERE MaKH <> 'KH000'
ORDER BY TongChiTieu DESC;


---------------------------------
--Cau3:
CREATE OR ALTER FUNCTION fn_LayLichSuMuaHangKhachHang
(
    @MaKH VARCHAR(10)
)
RETURNS TABLE
AS
RETURN
(
    SELECT
        hd.MaHD,
        hd.NgayLap,
        nv.HoTen AS ThuNgan,
        hd.PhuongThucTT,
        hd.GiamGia,
        hd.TongThanhToan,
        hd.TrangThaiHD
    FROM HOADON hd
    JOIN NHANVIEN nv ON hd.MaNV = nv.MaNV
    WHERE hd.MaKH = @MaKH
);
GO

-- Gọi hàm kiểm chứng lịch sử mua hàng của khách hàng KH002 (Ngô Mỹ Linh)
SELECT * FROM dbo.fn_LayLichSuMuaHangKhachHang('KH002')
ORDER BY NgayLap DESC;



--==============================================================================================
-- TRIGGER - Xây dựng bộ kích hoạt
--==============================================================================================
--Cau1:
CREATE OR ALTER TRIGGER trg_CTHD_KiemTraVaCapNhatTonKho
ON CHITIETHOADON
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    -- Lưu độ lệch tồn kho cần điều chỉnh vào biến bảng
    DECLARE @BienDong TABLE (
        MaSP        VARCHAR(10) PRIMARY KEY,
        TongThayDoi INT
    );

    INSERT INTO @BienDong (MaSP, TongThayDoi)
    SELECT MaSP, SUM(Delta)
    FROM (
        SELECT i.MaSP, -i.SoLuongBan AS Delta
        FROM inserted i
        JOIN HOADON hd ON i.MaHD = hd.MaHD
        WHERE hd.TrangThaiHD = N'Hoàn tất'
        UNION ALL
        SELECT d.MaSP, d.SoLuongBan AS Delta
        FROM deleted d
        JOIN HOADON hd ON d.MaHD = hd.MaHD
        WHERE hd.TrangThaiHD = N'Hoàn tất'
    ) x
    GROUP BY MaSP;

    -- Kiểm tra trường hợp xuất bán vượt quá tồn kho hiện có
    IF EXISTS (
        SELECT 1
        FROM SANPHAM sp
        JOIN @BienDong bd ON sp.MaSP = bd.MaSP
        WHERE sp.SoLuongTon + bd.TongThayDoi < 0
    )
    BEGIN
        RAISERROR(N'Lỗi nghiệp vụ: Số lượng bán vượt quá tồn kho hiện tại.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END;

    -- Cập nhật tồn kho mới trên SANPHAM
    UPDATE sp
    SET sp.SoLuongTon = sp.SoLuongTon + bd.TongThayDoi
    FROM SANPHAM sp
    JOIN @BienDong bd ON sp.MaSP = bd.MaSP;

    -- Tính lại TongThanhToan cho các hóa đơn bị ảnh hưởng
    ;WITH HDAnhHuong AS (
        SELECT MaHD FROM inserted
        UNION
        SELECT MaHD FROM deleted
    )
    UPDATE hd
    SET hd.TongThanhToan = CASE
        WHEN ISNULL(t.TongHang, 0) - hd.GiamGia < 0 THEN 0
        ELSE ISNULL(t.TongHang, 0) - hd.GiamGia
    END
    FROM HOADON hd
    JOIN HDAnhHuong a ON hd.MaHD = a.MaHD
    LEFT JOIN (
        SELECT
            MaHD,
            CAST(ROUND(SUM(SoLuongBan * DonGiaBan * (1 - ChietKhau / 100.0)), 0) AS DECIMAL(18,0)) AS TongHang
        FROM CHITIETHOADON
        GROUP BY MaHD
    ) t ON hd.MaHD = t.MaHD;
END;
GO

-- Chạy lại kịch bản kiểm thử
INSERT INTO CHITIETHOADON (MaHD, MaSP, SoLuongBan, DonGiaBan, ChietKhau)
VALUES ('HD20261004', 'SP002', 2, 11000, 0);

-- Kiểm tra lại kết quả tồn kho SP002 (giảm từ 30 xuống 28) và tổng tiền HD20261004 (tăng từ 160.000 lên 182.000)
SELECT MaSP, TenSP, SoLuongTon FROM SANPHAM WHERE MaSP = 'SP002';
SELECT MaHD, TongThanhToan FROM HOADON WHERE MaHD = 'HD20261004';



---------------------------
--Cau2:
CREATE OR ALTER TRIGGER trg_CTPN_CapNhatTonVaTongNhap
ON CHITIETPHIEUNHAP
AFTER INSERT, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    -- Cập nhật tồn kho trên bảng SANPHAM
    ;WITH BienDongNhap AS (
        SELECT MaSP, SUM(Delta) AS TongDelta
        FROM (
            SELECT MaSP, SoLuongNhap AS Delta FROM inserted
            UNION ALL
            SELECT MaSP, -SoLuongNhap AS Delta FROM deleted
        ) x
        GROUP BY MaSP
    )
    UPDATE sp
    SET sp.SoLuongTon = sp.SoLuongTon + bd.TongDelta
    FROM SANPHAM sp
    JOIN BienDongNhap bd ON sp.MaSP = bd.MaSP;

    -- Cập nhật lại TongTienNhap của phiếu nhập liên quan
    ;WITH PNAnhHuong AS (
        SELECT MaPN FROM inserted
        UNION
        SELECT MaPN FROM deleted
    )
    UPDATE pn
    SET pn.TongTienNhap = ISNULL(t.Tong, 0)
    FROM PHIEUNHAP pn
    JOIN PNAnhHuong a ON pn.MaPN = a.MaPN
    LEFT JOIN (
        SELECT MaPN, SUM(SoLuongNhap * DonGiaNhap) AS Tong
        FROM CHITIETPHIEUNHAP GROUP BY MaPN
    ) t ON pn.MaPN = t.MaPN;
END;
GO

-- Kịch bản kiểm thử: nhập bổ sung 24 chai Aquafina (SP001) vào phiếu nhập mới PN20261006
INSERT INTO PHIEUNHAP (MaPN, NgayNhap, MaNCC, MaNV, TongTienNhap, GhiChu)
VALUES ('PN20261006', '2026-10-16 07:30:00', 'NCC01', 'NV05', 0, N'Nhập bổ sung nước tinh khiết');

INSERT INTO CHITIETPHIEUNHAP (MaPN, MaSP, SoLuongNhap, DonGiaNhap, HanSuDung)
VALUES ('PN20261006', 'SP001', 24, 4000, '2027-06-01');



-------------------------------------
--Cau3:
CREATE OR ALTER TRIGGER trg_HD_TichDiemVaNangHangKH
ON HOADON
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT UPDATE(TongThanhToan) RETURN;

    -- Cộng phần điểm chênh lệch phát sinh cho khách hàng thành viên (loại trừ KH000)
    ;WITH DiemCong AS (
        SELECT
            i.MaKH,
            SUM(CAST((i.TongThanhToan - d.TongThanhToan) / 10000 AS INT)) AS DiemThem
        FROM inserted i
        JOIN deleted d ON i.MaHD = d.MaHD
        WHERE i.TrangThaiHD = N'Hoàn tất'
          AND i.MaKH <> 'KH000'
          AND i.TongThanhToan > d.TongThanhToan
        GROUP BY i.MaKH
    )
    UPDATE kh
    SET
        kh.DiemTichLuy = kh.DiemTichLuy + dc.DiemThem,
        kh.HangThanhVien = CASE
            WHEN kh.DiemTichLuy + dc.DiemThem >= 150 THEN N'Vàng'
            WHEN kh.DiemTichLuy + dc.DiemThem >= 50  THEN N'Bạc'
            ELSE N'Thường'
        END
    FROM KHACHHANG kh
    JOIN DiemCong dc ON kh.MaKH = dc.MaKH;
END;
GO

-- Kịch bản kiểm thử: lập hóa đơn 100.000 VNĐ cho khách hàng KH001 (đang có 42 điểm, hạng Thường)
INSERT INTO HOADON (MaHD, NgayLap, MaNV, MaKH, PhuongThucTT, GiamGia, TongThanhToan, TrangThaiHD)
VALUES ('HD20261010', '2026-10-16 14:10:00', 'NV02', 'KH001', N'Tiền mặt', 0, 0, N'Hoàn tất');

UPDATE HOADON SET TongThanhToan = 100000 WHERE MaHD = 'HD20261010';
SELECT MaKH, HoTen, DiemTichLuy, HangThanhVien FROM KHACHHANG WHERE MaKH = 'KH001';
