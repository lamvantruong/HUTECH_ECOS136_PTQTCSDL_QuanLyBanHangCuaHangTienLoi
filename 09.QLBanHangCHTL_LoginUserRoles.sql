USE QLBanHangCHTL;
GO
-- 1. Tạo tài khoản Login ở cấp SQL Server Instance
USE master;
GO
CREATE LOGIN login_quanly  WITH PASSWORD = N'QuanLy@2026#Hutech', CHECK_POLICY = ON;
CREATE LOGIN login_thungan WITH PASSWORD = N'ThuNgan@2026#Pos',   CHECK_POLICY = ON;
CREATE LOGIN login_nhankho WITH PASSWORD = N'KhoHang@2026#Inv',   CHECK_POLICY = ON;
GO

-- 2. Tạo User và Database Role trong cơ sở dữ liệu QLBanHangCHTL
USE QLBanHangCHTL;
GO
CREATE USER user_quanly  FOR LOGIN login_quanly;
CREATE USER user_thungan FOR LOGIN login_thungan;
CREATE USER user_nhankho FOR LOGIN login_nhankho;

CREATE ROLE role_ThuNgan;
CREATE ROLE role_NhanVienKho;

-- Gán thành viên vào từng Role
ALTER ROLE db_owner         ADD MEMBER user_quanly;
ALTER ROLE role_ThuNgan     ADD MEMBER user_thungan;
ALTER ROLE role_NhanVienKho ADD MEMBER user_nhankho;

-- 3. Cấp quyền và chặn quyền cho nhóm Thu ngân
GRANT SELECT ON DANHMUC TO role_ThuNgan;
GRANT SELECT ON SANPHAM TO role_ThuNgan;
GRANT SELECT, INSERT, UPDATE ON KHACHHANG TO role_ThuNgan;
GRANT SELECT, INSERT ON HOADON TO role_ThuNgan;
GRANT SELECT, INSERT ON CHITIETHOADON TO role_ThuNgan;
GRANT EXECUTE ON OBJECT::dbo.sp_TaoHoaDonBanHang TO role_ThuNgan;
DENY DELETE ON HOADON TO role_ThuNgan;
DENY DELETE ON CHITIETHOADON TO role_ThuNgan;

-- 4. Cấp quyền và chặn quyền cho nhóm Nhân viên kho
GRANT SELECT ON DANHMUC TO role_NhanVienKho;
GRANT SELECT ON SANPHAM TO role_NhanVienKho;
GRANT SELECT, INSERT, UPDATE ON NHACUNGCAP TO role_NhanVienKho;
GRANT SELECT, INSERT ON PHIEUNHAP TO role_NhanVienKho;
GRANT SELECT, INSERT ON CHITIETPHIEUNHAP TO role_NhanVienKho;
GRANT SELECT ON vw_CanhBaoTonKhoThap TO role_NhanVienKho;
GRANT EXECUTE ON OBJECT::dbo.sp_BaoCaoLoHangCanDate TO role_NhanVienKho;
DENY DELETE ON PHIEUNHAP TO role_NhanVienKho;
GO
