USE QLBanHangCHTL;
GO

-- 1. Thêm dữ liệu bảng DANHMUC
INSERT INTO DANHMUC (MaDM, TenDM, MoTa) VALUES
('DM01', N'Đồ uống đóng chai', N'Nước tinh khiết, trà đóng chai, nước ngọt có ga và nước tăng lực'),
('DM02', N'Mì ăn liền và thực phẩm khô', N'Mì gói, mì ly, phở ăn liền và đồ hộp dùng ngay'),
('DM03', N'Sữa và chế phẩm sữa', N'Sữa tươi tiệt trùng, sữa chua ăn và sữa hạt đóng hộp'),
('DM04', N'Bánh kẹo và đồ ăn vặt', N'Bánh quy, snack khoai tây, kẹo ngậm và sô-cô-la'),
('DM05', N'Hóa mỹ phẩm và đồ dùng cá nhân', N'Khăn giấy, bàn chải, dầu gội gói và dung dịch sát khuẩn');

-- 2. Thêm dữ liệu bảng NHACUNGCAP
INSERT INTO NHACUNGCAP (MaNCC, TenNCC, DienThoai, DiaChi, Email) VALUES
('NCC01', N'Công ty TNHH Nước Giải Khát Suntory PepsiCo VN', '02838219437', N'88 Đồng Khởi, Quận 1, TP.HCM', 'banhang@suntorypepsico.vn'),
('NCC02', N'Công ty CP Acecook Việt Nam', '02838154064', N'Lô II-3, KCN Tân Bình, Quận Tân Phú, TP.HCM', 'cskh@acecookvietnam.com'),
('NCC03', N'Công ty CP Sữa Việt Nam Vinamilk', '02854155555', N'10 Tân Trào, Phường Tân Phú, Quận 7, TP.HCM', 'vinamilk@vinamilk.com.vn'),
('NCC04', N'Công ty CP Mondelez Kinh Đô Việt Nam', '02838270838', N'138-142 Hai Bà Trưng, Quận 1, TP.HCM', 'lienhe@mdlz.com'),
('NCC05', N'Công ty TNHH Quốc tế Unilever Việt Nam', '02854135686', N'156 Nguyễn Lương Bằng, Quận 7, TP.HCM', 'tuvan@unilever.com');

-- 3. Thêm dữ liệu bảng SANPHAM (tồn kho ban đầu = 0 trước khi nhập hàng)
INSERT INTO SANPHAM (MaSP, MaVach, TenSP, DonViTinh, GiaBan, SoLuongTon, MucTonToiThieu, TrangThai, MaDM) VALUES
('SP001', '8934588012112', N'Nước tinh khiết Aquafina 500ml', N'Chai', 6000, 0, 24, N'Đang kinh doanh', 'DM01'),
('SP002', '8934588023057', N'Trà Ô Long TEA+ Plus 450ml', N'Chai', 11000, 0, 20, N'Đang kinh doanh', 'DM01'),
('SP003', '8934588063121', N'Nước tăng lực Sting Dâu 330ml', N'Chai', 12000, 0, 20, N'Đang kinh doanh', 'DM01'),
('SP004', '8934563138165', N'Mì Hảo Hảo Tôm Chua Cay 75g', N'Gói', 4500, 0, 30, N'Đang kinh doanh', 'DM02'),
('SP005', '8934563192044', N'Mì ly Modern Lẩu Thái Tôm 65g', N'Ly', 10000, 0, 15, N'Đang kinh doanh', 'DM02'),
('SP006', '8934673100120', N'Sữa tươi Vinamilk 100% Có đường 180ml', N'Hộp', 9000, 0, 24, N'Đang kinh doanh', 'DM03'),
('SP007', '8934673501149', N'Sữa chua ăn Vinamilk Có đường 100g', N'Hũ', 7000, 0, 16, N'Đang kinh doanh', 'DM03'),
('SP008', '8934680012058', N'Bánh quy Oreo Vani 119.6g', N'Gói', 18000, 0, 12, N'Đang kinh doanh', 'DM04'),
('SP009', '8934680035118', N'Bánh bông lan Solite Vị Bơ Sữa 180g', N'Hộp', 26000, 0, 10, N'Đang kinh doanh', 'DM04'),
('SP010', '8934868112044', N'Khăn giấy ướt bỏ túi 20 tờ', N'Gói', 15000, 0, 15, N'Đang kinh doanh', 'DM05'),
('SP011', '8934868145028', N'Nước rửa tay Lifebuoy Bảo vệ 180g', N'Chai', 42000, 0, 10, N'Đang kinh doanh', 'DM05'),
('SP012', '8934588091155', N'Nước ngọt Pepsi Không Calo 320ml', N'Lon', 11000, 0, 20, N'Đang kinh doanh', 'DM01');

-- 4. Thêm dữ liệu bảng NHANVIEN
INSERT INTO NHANVIEN (MaNV, HoTen, GioiTinh, NgaySinh, DienThoai, ChucVu, NgayVaoLam, TrangThai) VALUES
('NV01', N'Nguyễn Minh Tuấn', N'Nam', '1993-05-14', '0903112233', N'Quản lý', '2023-03-01', N'Đang làm việc'),
('NV02', N'Lê Thị Ngọc Hân', N'Nữ', '2001-08-22', '0918445566', N'Thu ngân', '2024-06-15', N'Đang làm việc'),
('NV03', N'Phạm Quốc Bảo', N'Nam', '2000-11-03', '0937778899', N'Thu ngân', '2024-09-01', N'Đang làm việc'),
('NV04', N'Trần Thu Thảo', N'Nữ', '2002-02-19', '0976223344', N'Thu ngân', '2025-01-10', N'Đang làm việc'),
('NV05', N'Võ Hoàng Nam', N'Nam', '1998-09-27', '0982556677', N'Nhân viên kho', '2024-02-20', N'Đang làm việc');

-- 5. Thêm dữ liệu bảng KHACHHANG
INSERT INTO KHACHHANG (MaKH, HoTen, DienThoai, NgayDangKy, DiemTichLuy, HangThanhVien) VALUES
('KH000', N'Khách vãng lai', '0000000000', '2024-01-01', 0, N'Vãng lai'),
('KH001', N'Đặng Văn Hùng', '0909123456', '2025-03-12', 42, N'Thường'),
('KH002', N'Ngô Mỹ Linh', '0912345678', '2024-11-05', 115, N'Bạc'),
('KH003', N'Bùi Anh Khoa', '0938654321', '2024-07-18', 180, N'Vàng'),
('KH004', N'Huỳnh Thị Kim Oanh', '0979888777', '2025-08-25', 25, N'Thường'),
('KH005', N'Phan Thanh Tùng', '0965111222', '2025-05-30', 68, N'Bạc');

-- 6. Thêm dữ liệu bảng PHIEUNHAP
INSERT INTO PHIEUNHAP (MaPN, NgayNhap, MaNCC, MaNV, TongTienNhap, GhiChu) VALUES
('PN20261001', '2026-10-01 07:30:00', 'NCC01', 'NV05', 0, N'Nhập đồ uống định kỳ đầu tháng 10'),
('PN20261002', '2026-10-02 08:15:00', 'NCC02', 'NV05', 0, N'Nhập mì ăn liền đợt 1'),
('PN20261003', '2026-10-03 06:45:00', 'NCC03', 'NV01', 0, N'Nhập sữa tươi và sữa chua hàng lạnh'),
('PN20261004', '2026-10-04 09:00:00', 'NCC04', 'NV05', 0, N'Nhập bánh quy và bánh bông lan'),
('PN20261005', '2026-10-05 08:30:00', 'NCC05', 'NV05', 0, N'Nhập khăn giấy và nước rửa tay');

-- 7. Thêm dữ liệu bảng CHITIETPHIEUNHAP
INSERT INTO CHITIETPHIEUNHAP (MaPN, MaSP, SoLuongNhap, DonGiaNhap, HanSuDung) VALUES
('PN20261001', 'SP001', 60, 4000,  '2027-04-01'),
('PN20261001', 'SP002', 48, 8200,  '2027-03-15'),
('PN20261001', 'SP003', 48, 9000,  '2027-02-28'),
('PN20261001', 'SP012', 48, 8000,  '2027-03-20'),
('PN20261002', 'SP004', 90, 3400,  '2027-03-01'),
('PN20261002', 'SP005', 36, 7600,  '2027-01-15'),
('PN20261003', 'SP006', 48, 6800,  '2026-11-10'),
('PN20261003', 'SP007', 24, 5200,  '2026-11-02'),
('PN20261004', 'SP008', 30, 14000, '2027-02-10'),
('PN20261004', 'SP009', 15, 20500, '2026-11-12'),
('PN20261005', 'SP010', 35, 10500, '2028-05-01'),
('PN20261005', 'SP011', 15, 33000, '2028-04-15');

-- 8. Thêm dữ liệu bảng HOADON
INSERT INTO HOADON (MaHD, NgayLap, MaNV, MaKH, PhuongThucTT, GiamGia, TongThanhToan, TrangThaiHD) VALUES
('HD20261001', '2026-10-10 07:42:00', 'NV02', 'KH001', N'Tiền mặt',      0,     0, N'Hoàn tất'),
('HD20261002', '2026-10-10 12:15:00', 'NV02', 'KH002', N'Ví điện tử',    5000,  0, N'Hoàn tất'),
('HD20261003', '2026-10-11 18:05:00', 'NV03', 'KH003', N'Chuyển khoản',  10000, 0, N'Hoàn tất'),
('HD20261004', '2026-10-12 08:20:00', 'NV04', 'KH000', N'Tiền mặt',      0,     0, N'Hoàn tất'),
('HD20261005', '2026-10-12 19:30:00', 'NV03', 'KH004', N'Ví điện tử',    0,     0, N'Hoàn tất'),
('HD20261006', '2026-10-13 17:45:00', 'NV02', 'KH005', N'Thẻ ngân hàng', 5000,  0, N'Hoàn tất'),
('HD20261007', '2026-10-14 20:10:00', 'NV04', 'KH002', N'Chuyển khoản',  0,     0, N'Hoàn tất'),
('HD20261008', '2026-10-15 09:05:00', 'NV03', 'KH001', N'Tiền mặt',      0,     0, N'Đã hủy');

-- 9. Thêm dữ liệu bảng CHITIETHOADON
INSERT INTO CHITIETHOADON (MaHD, MaSP, SoLuongBan, DonGiaBan, ChietKhau) VALUES
('HD20261001', 'SP001', 10, 6000,  0),
('HD20261001', 'SP004', 15, 4500,  0),
('HD20261001', 'SP006', 6,  9000,  0),
('HD20261002', 'SP002', 8,  11000, 0),
('HD20261002', 'SP007', 10, 7000,  0),
('HD20261002', 'SP008', 4,  18000, 5),
('HD20261003', 'SP003', 14, 12000, 0),
('HD20261003', 'SP005', 12, 10000, 0),
('HD20261003', 'SP009', 6,  26000, 0),
('HD20261003', 'SP011', 6,  42000, 5),
('HD20261004', 'SP001', 12, 6000,  0),
('HD20261004', 'SP012', 8,  11000, 0),
('HD20261005', 'SP004', 20, 4500,  0),
('HD20261005', 'SP006', 12, 9000,  0),
('HD20261005', 'SP010', 12, 15000, 0),
('HD20261006', 'SP002', 10, 11000, 0),
('HD20261006', 'SP008', 5,  18000, 0),
('HD20261006', 'SP011', 2,  42000, 0),
('HD20261007', 'SP001', 20, 6000,  0),
('HD20261007', 'SP007', 4,  7000,  0),
('HD20261007', 'SP009', 3,  26000, 0),
('HD20261008', 'SP012', 4,  11000, 0);

-- Đồng bộ TongTienNhap, TongThanhToan và SoLuongTon cho dữ liệu khởi tạo
UPDATE pn
SET TongTienNhap = ISNULL(t.Tong, 0)
FROM PHIEUNHAP pn
LEFT JOIN (
    SELECT MaPN, SUM(SoLuongNhap * DonGiaNhap) AS Tong
    FROM CHITIETPHIEUNHAP GROUP BY MaPN
) t ON pn.MaPN = t.MaPN;

UPDATE hd
SET TongThanhToan = CASE
    WHEN ISNULL(t.TongHang, 0) - hd.GiamGia < 0 THEN 0
    ELSE ISNULL(t.TongHang, 0) - hd.GiamGia
END
FROM HOADON hd
LEFT JOIN (
    SELECT MaHD, CAST(ROUND(SUM(SoLuongBan * DonGiaBan * (1 - ChietKhau / 100.0)), 0) AS DECIMAL(18,0)) AS TongHang
    FROM CHITIETHOADON GROUP BY MaHD
) t ON hd.MaHD = t.MaHD;

UPDATE sp
SET SoLuongTon = ISNULL(nhap.TongNhap, 0) - ISNULL(ban.TongBan, 0)
FROM SANPHAM sp
LEFT JOIN (
    SELECT MaSP, SUM(SoLuongNhap) AS TongNhap
    FROM CHITIETPHIEUNHAP GROUP BY MaSP
) nhap ON sp.MaSP = nhap.MaSP
LEFT JOIN (
    SELECT ct.MaSP, SUM(ct.SoLuongBan) AS TongBan
    FROM CHITIETHOADON ct
    JOIN HOADON hd ON ct.MaHD = hd.MaHD
    WHERE hd.TrangThaiHD = N'Hoàn tất'
    GROUP BY ct.MaSP
) ban ON sp.MaSP = ban.MaSP;
GO
