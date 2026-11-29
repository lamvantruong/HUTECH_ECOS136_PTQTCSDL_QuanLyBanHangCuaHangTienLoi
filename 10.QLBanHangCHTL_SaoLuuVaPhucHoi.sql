USE master;
GO

-- Mở lại chế độ đa người dùng phòng trường hợp lần chạy lỗi trước đã khóa SINGLE_USER
ALTER DATABASE QLBanHangCHTL SET MULTI_USER;
GO

-- Chuyển sang Full Recovery Model để hỗ trợ sao lưu Transaction Log
ALTER DATABASE QLBanHangCHTL SET RECOVERY FULL;
GO

-- 1. Sao lưu toàn phần (đã bỏ COMPRESSION để tương thích SQL Server Express)
BACKUP DATABASE QLBanHangCHTL
TO DISK = N'D:\SQLBackup\QLBanHangCHTL_Full_20261018.bak'
WITH INIT, STATS = 10,
     NAME = N'QLBanHangCHTL - Full Database Backup';
GO

-- 2. Sao lưu khác biệt (Differential Backup)
BACKUP DATABASE QLBanHangCHTL
TO DISK = N'D:\SQLBackup\QLBanHangCHTL_Diff_20261019.bak'
WITH DIFFERENTIAL, INIT, STATS = 10,
     NAME = N'QLBanHangCHTL - Differential Backup';
GO

-- 3. Sao lưu nhật ký giao dịch (Transaction Log Backup)
BACKUP LOG QLBanHangCHTL
TO DISK = N'D:\SQLBackup\QLBanHangCHTL_Log_20261019_1800.trn'
WITH INIT,
     NAME = N'QLBanHangCHTL - Transaction Log Backup';
GO

-- 4. Quy trình phục hồi (Restore)
ALTER DATABASE QLBanHangCHTL SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
GO

-- Bước 4a: Nạp bản Full Backup với NORECOVERY
RESTORE DATABASE QLBanHangCHTL
FROM DISK = N'D:\SQLBackup\QLBanHangCHTL_Full_20261018.bak'
WITH REPLACE, NORECOVERY;

-- Bước 4b: Nạp bản Differential Backup với NORECOVERY
RESTORE DATABASE QLBanHangCHTL
FROM DISK = N'D:\SQLBackup\QLBanHangCHTL_Diff_20261019.bak'
WITH NORECOVERY;

-- Bước 4c: Nạp Transaction Log cuối cùng và mở lại CSDL (RECOVERY)
RESTORE LOG QLBanHangCHTL
FROM DISK = N'D:\SQLBackup\QLBanHangCHTL_Log_20261019_1800.trn'
WITH RECOVERY;
GO

ALTER DATABASE QLBanHangCHTL SET MULTI_USER;
GO