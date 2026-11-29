--Cau1:
CREATE NONCLUSTERED INDEX IX_SANPHAM_MaDM_TenSP
ON SANPHAM (MaDM, TenSP)
INCLUDE (GiaBan, SoLuongTon, TrangThai);
GO
-- Truy vấn kiểm chứng (tận dụng trực tiếp Index Seek trên IX_SANPHAM_MaDM_TenSP)
SELECT MaSP, TenSP, GiaBan, SoLuongTon
FROM SANPHAM
WHERE MaDM = 'DM01' AND TenSP LIKE N'Nước%';



--==============================================================================================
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



--==============================================================================================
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

