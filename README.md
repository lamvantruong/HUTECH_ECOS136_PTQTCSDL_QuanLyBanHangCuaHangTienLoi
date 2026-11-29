# Hệ Thống Quản Lý Bán Hàng Cửa Hàng Tiện Lợi (QLBanHangCHTL)

![SQL Server](https://img.shields.io/badge/Database-Microsoft%20SQL%20Server-CC2927?style=for-the-badge&logo=microsoftsqlserver&logoColor=white)
![T-SQL](https://img.shields.io/badge/Language-T--SQL-0078D4?style=for-the-badge)
![Normalization](https://img.shields.io/badge/Schema-3NF%20Normalized-2EA44F?style=for-the-badge)
![HUTECH](https://img.shields.io/badge/HUTECH-Đồ%20Án%20Môn%20Học-005BAC?style=for-the-badge)

> **Đồ án môn học:** Phân tích Thiết kế Hệ thống  
> **Đơn vị đào tạo:** Viện Hợp tác và Phát triển Đào tạo — Trường Đại học Công nghệ TP. Hồ Chí Minh (HUTECH)  
> **Năm thực hiện:** 2026

---

## Thông Tin Nhóm Thực Hiện

| Vai trò | Họ và tên | Mã số sinh viên |
| :--- | :--- | :--- |
| **Giảng viên hướng dẫn** | ThS. Nguyễn Văn Danh | — |
| **Sinh viên thực hiện** | Lâm Văn Trường | `2410060447` |
| **Sinh viên thực hiện** | Trần Lại Gia Khánh | `2410060403` |

---

## 1. Giới Thiệu Đề Tài

Các cửa hàng tiện lợi vận hành với tần suất giao dịch lớn và danh mục hàng tiêu dùng nhanh đa dạng (đồ uống, mì ăn liền, sữa có hạn sử dụng ngắn, bánh kẹo, hóa mỹ phẩm). Bài toán cốt lõi cần giải quyết gồm hai điểm nghẽn: **tốc độ xử lý thanh toán chính xác vào giờ cao điểm** và **kiểm soát tồn kho gắn chặt với hạn sử dụng từng lô hàng**.

Đồ án tập trung phân tích quy trình nghiệp vụ thực tế, chuẩn hóa mô hình dữ liệu quan hệ đạt **dạng chuẩn 3 (3NF)** và triển khai hoàn chỉnh cơ sở dữ liệu `QLBanHangCHTL` trên **Microsoft SQL Server**, tích hợp đầy đủ các đối tượng lập trình T-SQL, tối ưu truy vấn, phân quyền người dùng và sao lưu phục hồi dữ liệu.

### Phạm vi nghiệp vụ cốt lõi
* **Quản lý danh mục & sản phẩm:** Phân nhóm hàng hóa, định danh bằng mã vạch chuẩn EAN-13, thiết lập giá bán lẻ, ngưỡng tồn kho tối thiểu và trạng thái kinh doanh.
* **Quản lý nhà cung cấp & nhập kho theo lô:** Tiếp nhận hàng hóa, lưu trữ giá vốn và ngày hết hạn (`HanSuDung`) riêng biệt cho từng lô nhập để cảnh báo hàng cận date.
* **Bán hàng tại quầy POS & khách hàng thành viên:** Hỗ trợ 4 phương thức thanh toán (*Tiền mặt, Chuyển khoản, Ví điện tử, Thẻ ngân hàng*), chiết khấu theo từng dòng hàng, giảm giá hóa đơn, tự động trừ kho, quy đổi điểm tích lũy (`10.000 VNĐ = 1 điểm`) và nâng hạng hội viên (*Thường $\rightarrow$ Bạc $\rightarrow$ Vàng*).
* **Kiểm soát hủy hóa đơn & báo cáo:** Cấm xóa vật lý chứng từ; thao tác hủy hóa đơn chuyển trạng thái sang `Đã hủy` và tự động hoàn trả tồn kho trong một giao dịch an toàn (`Transaction`).

---

## 2. Thiết Kế Cơ Sở Dữ Liệu

Cơ sở dữ liệu `QLBanHangCHTL` gồm **9 bảng quan hệ** sau khi phân rã 2 mối quan hệ nhiều - nhiều (`PHIEUNHAP` – `SANPHAM` và `HOADON` – `SANPHAM`).

### Sơ đồ thực thể kết hợp (ERD)

```mermaid
erDiagram
    DANHMUC ||--o{ SANPHAM : "thuoc danh muc"
    NHACUNGCAP ||--o{ PHIEUNHAP : "cung cap"
    NHANVIEN ||--o{ PHIEUNHAP : "lap phieu nhap"
    NHANVIEN ||--o{ HOADON : "lap hoa don"
    KHACHHANG ||--o{ HOADON : "mua hang"
    PHIEUNHAP ||--|{ CHITIETPHIEUNHAP : "chi tiet nhap"
    SANPHAM ||--o{ CHITIETPHIEUNHAP : "duoc nhap"
    HOADON ||--|{ CHITIETHOADON : "chi tiet ban"
    SANPHAM ||--o{ CHITIETHOADON : "duoc ban"

    DANHMUC {
        varchar(10) MaDM PK
        nvarchar(100) TenDM UK
        nvarchar(255) MoTa
    }
    NHACUNGCAP {
        varchar(10) MaNCC PK
        nvarchar(150) TenNCC
        varchar(15) DienThoai UK
        nvarchar(255) DiaChi
        varchar(100) Email
    }
    SANPHAM {
        varchar(10) MaSP PK
        varchar(20) MaVach UK
        nvarchar(150) TenSP
        nvarchar(30) DonViTinh
        decimal GiaBan
        int SoLuongTon
        int MucTonToiThieu
        nvarchar(30) TrangThai
        varchar(10) MaDM FK
    }
    NHANVIEN {
        varchar(10) MaNV PK
        nvarchar(100) HoTen
        nvarchar(10) GioiTinh
        date NgaySinh
        varchar(15) DienThoai UK
        nvarchar(50) ChucVu
        date NgayVaoLam
        nvarchar(30) TrangThai
    }
    KHACHHANG {
        varchar(10) MaKH PK
        nvarchar(100) HoTen
        varchar(15) DienThoai UK
        date NgayDangKy
        int DiemTichLuy
        nvarchar(20) HangThanhVien
    }
    PHIEUNHAP {
        varchar(12) MaPN PK
        datetime NgayNhap
        varchar(10) MaNCC FK
        varchar(10) MaNV FK
        decimal TongTienNhap
        nvarchar(255) GhiChu
    }
    CHITIETPHIEUNHAP {
        varchar(12) MaPN PK,FK
        varchar(10) MaSP PK,FK
        int SoLuongNhap
        decimal DonGiaNhap
        date HanSuDung
    }
    HOADON {
        varchar(12) MaHD PK
        datetime NgayLap
        varchar(10) MaNV FK
        varchar(10) MaKH FK
        nvarchar(30) PhuongThucTT
        decimal GiamGia
        decimal TongThanhToan
        nvarchar(30) TrangThaiHD
    }
    CHITIETHOADON {
        varchar(12) MaHD PK,FK
        varchar(10) MaSP PK,FK
        int SoLuongBan
        decimal DonGiaBan
        decimal ChietKhau
    }
```

### Tóm tắt danh sách bảng

| STT | Tên bảng | Khóa chính (PK) | Vai trò nghiệp vụ |
| :-: | :--- | :--- | :--- |
| 1 | `DANHMUC` | `MaDM` | Phân loại nhóm sản phẩm kinh doanh |
| 2 | `NHACUNGCAP` | `MaNCC` | Lưu hồ sơ đơn vị phân phối hàng hóa |
| 3 | `SANPHAM` | `MaSP` | Thông tin hàng hóa, mã vạch EAN-13, giá bán và tồn kho |
| 4 | `NHANVIEN` | `MaNV` | Hồ sơ nhân sự (*Quản lý, Thu ngân, Nhân viên kho*) |
| 5 | `KHACHHANG` | `MaKH` | Khách vãng lai (`KH000`) và khách hàng thành viên tích điểm |
| 6 | `PHIEUNHAP` | `MaPN` | Chứng từ nhập hàng từ nhà cung cấp |
| 7 | `CHITIETPHIEUNHAP` | `(MaPN, MaSP)` | Chi tiết số lượng, giá vốn và hạn sử dụng từng lô nhập |
| 8 | `HOADON` | `MaHD` | Chứng từ bán hàng tại quầy POS và trạng thái hóa đơn |
| 9 | `CHITIETHOADON` | `(MaHD, MaSP)` | Chi tiết sản phẩm bán, đơn giá lưu cứng tại thời điểm bán và chiết khấu |

---

## 3. Các Đối Tượng Khai Thác & Lập Trình CSDL (T-SQL)

### 3.1. Chỉ mục tối ưu truy vấn (Covering Indexes)
Tất cả chỉ mục đều bổ sung mệnh đề `INCLUDE` nhằm loại bỏ thao tác `Key Lookup` về trang dữ liệu gốc:
* `IX_SANPHAM_MaDM_TenSP`: Tăng tốc tra cứu nhanh sản phẩm theo danh mục và tên hàng kèm giá bán, tồn kho.
* `IX_HOADON_NgayLap_TrangThai`: Tối ưu lọc báo cáo doanh thu theo khoảng ngày lập và trạng thái `Hoàn tất`.
* `IX_CTPN_HanSuDung`: Sắp xếp tăng dần theo `HanSuDung` để định vị nhanh các lô hàng cận date.

### 3.2. Khung nhìn (Views)
* `vw_CanhBaoTonKhoThap`: Lọc danh sách sản phẩm đang kinh doanh có tồn kho $\le$ mức tối thiểu kèm số lượng đề xuất nhập bổ sung.
* `vw_DoanhThuTheoNgay`: Tổng hợp số hóa đơn hoàn tất, tổng giảm giá và doanh thu thực thu theo ngày.
* `vw_TopSanPhamBanChay`: Thống kê tổng sản lượng bán ra và doanh thu đóng góp theo từng mặt hàng.

### 3.3. Thủ tục lưu trữ (Stored Procedures)
* `sp_TaoHoaDonBanHang`: Lập hóa đơn và dòng chi tiết đầu tiên trong `TRANSACTION`, có khóa dòng (`UPDLOCK`) kiểm tra trạng thái sản phẩm và tồn kho.
* `sp_ThongKeDoanhThuTheoKhoangThoiGian`: Thống kê số lượng hóa đơn và doanh thu theo từng phương thức thanh toán giữa `@TuNgay` và `@DenNgay`.
* `sp_HuyHoaDonVaHoanTonKho`: Chuyển trạng thái hóa đơn từ `Hoàn tất` sang `Đã hủy` và hoàn trả tồn kho an toàn, chống hủy trùng lặp.
* `sp_BaoCaoLoHangCanDate`: Liệt kê các lô hàng có số ngày sử dụng còn lại nằm trong ngưỡng cảnh báo (mặc định 30 ngày).

### 3.4. Hàm người dùng định nghĩa (Functions)
* `fn_TinhThanhTienDongHD` *(Scalar)*: Tính thành tiền sau chiết khấu cho một dòng chi tiết hóa đơn.
* `fn_TinhTongChiTieuKhachHang` *(Scalar)*: Tính tổng chi tiêu thực tế của khách hàng trên các hóa đơn hoàn tất.
* `fn_LayLichSuMuaHangKhachHang` *(Inline Table-Valued)*: Tra cứu lịch sử hóa đơn của một mã khách hàng kèm tên nhân viên thu ngân.

### 3.5. Bộ kích hoạt (Set-based Triggers)
Các Trigger xử lý theo tập hợp trên hai bảng ảo `inserted` và `deleted`, hỗ trợ thao tác đồng thời nhiều dòng dữ liệu:
* `trg_CTHD_KiemTraVaCapNhatTonKho`: Chặn xuất bán âm kho, tự động điều chỉnh `SANPHAM.SoLuongTon` và tính lại `HOADON.TongThanhToan`.
* `trg_CTPN_CapNhatTonVaTongNhap`: Tự động cộng dồn tồn kho và cập nhật `PHIEUNHAP.TongTienNhap` khi thêm/xóa chi tiết nhập.
* `trg_HD_TichDiemVaNangHangKH`: Tự động quy đổi điểm tích lũy và nâng hạng thành viên (*Thường $\rightarrow$ Bạc $\ge 50$ $\rightarrow$ Vàng $\ge 150$*) khi thanh toán hóa đơn.

---

## 4. Quản Trị Bảo Mật & Sao Lưu Phục Hồi

### Ma trận phân quyền (Least Privilege)

| Vai trò | Login / User / Role | Quyền được cấp (`GRANT`) | Quyền bị chặn (`DENY`) |
| :--- | :--- | :--- | :--- |
| **Quản lý cửa hàng** | `login_quanly` / `user_quanly` (`db_owner`) | Toàn quyền quản trị, báo cáo, hủy hóa đơn và sao lưu trong `QLBanHangCHTL` | Không giới hạn trong phạm vi CSDL |
| **Thu ngân** | `login_thungan` / `user_thungan` (`role_ThuNgan`) | `SELECT` danh mục, sản phẩm; `SELECT/INSERT/UPDATE` khách hàng; `SELECT/INSERT` hóa đơn; `EXEC sp_TaoHoaDonBanHang` | `DENY DELETE` trên `HOADON`, `CHITIETHOADON`; không truy cập `PHIEUNHAP`, `NHANVIEN` |
| **Nhân viên kho** | `login_nhankho` / `user_nhankho` (`role_NhanVienKho`) | `SELECT` sản phẩm, danh mục; `SELECT/INSERT` phiếu nhập; xem `vw_CanhBaoTonKhoThap`; `EXEC sp_BaoCaoLoHangCanDate` | `DENY DELETE` trên `PHIEUNHAP`; không truy cập `HOADON`, `KHACHHANG` |

### Chiến lược sao lưu & phục hồi (Full Recovery Model)
* **Full Backup:** Định kỳ cuối tuần (`WITH INIT, COMPRESSION`).
* **Differential Backup:** Cuối mỗi ngày làm việc (`WITH DIFFERENTIAL`).
* **Transaction Log Backup:** Định kỳ mỗi 4 giờ để phục hồi theo mốc thời gian (`Point-in-Time Recovery`).
* **Restore Sequence:** `RESTORE DATABASE (Full, NORECOVERY)` $\rightarrow$ `RESTORE DATABASE (Diff, NORECOVERY)` $\rightarrow$ `RESTORE LOG (RECOVERY)`.

---

## 5. Cấu Trúc Thư Mục Đề Xuất Trên GitHub

```text
QLBanHang-CuaHangTienLoi-HUTECH/
├── README.md                                       # Tài liệu giới thiệu dự án
├── docs/
│   ├── DoAn_PTTKHT_QuanLyBanHangCuaHangTienLoi.docx # Báo cáo đồ án đầy đủ (chuẩn HUTECH)
│   └── images/
│       ├── fig2_1_thucthe.png                      # Sơ đồ 7 thực thể cốt lõi
│       ├── fig2_2_erd_casestudio.png               # Mô hình ERD chuẩn Case Studio 2
│       └── fig3_1_ssms_diagram.png                 # Database Diagram trên SSMS
└── sql/
    ├── 01_create_database_and_tables.sql           # Khởi tạo CSDL QLBanHangCHTL và 9 bảng
    ├── 02_insert_sample_data.sql                   # Nạp dữ liệu mẫu & đồng bộ tồn kho
    ├── 03_indexes_views_sp_func_triggers.sql       # Index, View, SP, Function, Trigger & kiểm thử
    └── 04_security_and_backup_restore.sql          # Login, User, Role, GRANT/DENY & Backup/Restore
```

---

## 6. Hướng Dẫn Triển Khai Trên SQL Server (SSMS)

### Yêu cầu môi trường
* **Microsoft SQL Server 2019** trở lên (Express, Developer hoặc Standard Edition).
* **SQL Server Management Studio (SSMS)** phiên bản 18.x / 19.x / 20.x.

### Các bước chạy kịch bản
1. Clone repository về máy:
   ```bash
   git clone https://github.com/<ten-tai-khoan>/QLBanHang-CuaHangTienLoi-HUTECH.git
   ```
2. Mở **SQL Server Management Studio (SSMS)** và kết nối tới SQL Server Instance với quyền `sysadmin`.
3. Thực thi tuần tự các tệp trong thư mục `sql/` (hoặc sao chép trực tiếp tập lệnh T-SQL từ Chương 3 trong tệp báo cáo `.docx`):
   * Chạy `01_create_database_and_tables.sql` để khởi tạo `QLBanHangCHTL` và toàn bộ ràng buộc.
   * Chạy `02_insert_sample_data.sql` để nạp 5 danh mục, 5 nhà cung cấp, 12 sản phẩm, 5 nhân viên, 6 khách hàng, 5 phiếu nhập và 8 hóa đơn mẫu.
   * Chạy `03_indexes_views_sp_func_triggers.sql` để tạo và kiểm chứng Index, View, Stored Procedure, Function và Trigger.
   * *(Tùy chọn)* Tạo sẵn thư mục `D:\SQLBackup\` trước khi chạy phần `BACKUP`/`RESTORE` trong `04_security_and_backup_restore.sql`.
4. Kiểm tra nhanh **Execution Plan** của các Covering Index bằng cách nhấn `Ctrl + M` (*Include Actual Execution Plan*) trong SSMS trước khi chạy truy vấn kiểm thử.

---

## 7. Tài Liệu Tham Khảo

1. Khoa Công nghệ Thông tin, Trường Đại học Công nghệ TP. Hồ Chí Minh (HUTECH). *Giáo trình Phân tích và Thiết kế Hệ thống Thông tin*.
2. Khoa Công nghệ Thông tin, Trường Đại học Công nghệ TP. Hồ Chí Minh (HUTECH). *Giáo trình Hệ quản trị Cơ sở dữ liệu SQL Server*.
3. Ramez Elmasri & Shamkant B. Navathe (2016). *Fundamentals of Database Systems (7th Edition)*. Pearson Education.
4. Abraham Silberschatz, Henry F. Korth & S. Sudarshan (2020). *Database System Concepts (7th Edition)*. McGraw-Hill Education.
5. Microsoft Learn. *SQL Server Technical Documentation* — https://learn.microsoft.com/en-us/sql/sql-server/