/* =====================================================================
   ĐỒ ÁN CƠ SỞ NGÀNH: XÂY DỰNG CƠ SỞ DỮ LIỆU QUẢN LÝ ĐIỂM DU LỊCH SINH THÁI VÀ VIẾT CÁC CÂU TRUY VẤN MINH HỌA
   SV: Kim Minh Nhã - MSSV 110124134 - Lớp DA24TTD
   Hệ quản trị: Microsoft SQL Server (chạy trong SSMS)
   
   ===================================================================== */

-- =====================================================================
-- PHẦN 1. TẠO DATABASE 
-- =====================================================================
USE master;
GO
IF DB_ID(N'QL_DuLichSinhThai') IS NOT NULL
BEGIN
    ALTER DATABASE QL_DuLichSinhThai SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE QL_DuLichSinhThai;
END
GO
CREATE DATABASE QL_DuLichSinhThai;
GO
USE QL_DuLichSinhThai;
GO

-- =====================================================================
-- PHẦN 2. TẠO BẢNG, KHÓA CHÍNH, KHÓA NGOẠI, RÀNG BUỘC
-- =====================================================================

-- Bảng địa phương
CREATE TABLE DiaPhuong (
    MaDP    CHAR(5)       NOT NULL,
    TenDP   NVARCHAR(100) NOT NULL,
    Tinh    NVARCHAR(100) NOT NULL,
    CONSTRAINT PK_DiaPhuong PRIMARY KEY (MaDP)
);

-- Bảng loại hình du lịch
CREATE TABLE LoaiHinh (
    MaLH    CHAR(5)       NOT NULL,
    TenLH   NVARCHAR(100) NOT NULL,
    MoTa    NVARCHAR(255) NULL,
    CONSTRAINT PK_LoaiHinh PRIMARY KEY (MaLH),
    CONSTRAINT UQ_LoaiHinh_Ten UNIQUE (TenLH)
);

-- Bảng điểm du lịch
CREATE TABLE DiemDuLich (
    MaDiem   CHAR(6)       NOT NULL,
    TenDiem  NVARCHAR(150) NOT NULL,
    DiaChi   NVARCHAR(255) NULL,
    MaDP     CHAR(5)       NOT NULL,
    MaLH     CHAR(5)       NOT NULL,
    GiaVe    DECIMAL(10,0) NOT NULL DEFAULT 0,
    MoTa     NVARCHAR(500) NULL,
    CONSTRAINT PK_DiemDuLich PRIMARY KEY (MaDiem),
    CONSTRAINT FK_Diem_DiaPhuong FOREIGN KEY (MaDP) REFERENCES DiaPhuong(MaDP),
    CONSTRAINT FK_Diem_LoaiHinh  FOREIGN KEY (MaLH) REFERENCES LoaiHinh(MaLH),
    CONSTRAINT CK_Diem_GiaVe CHECK (GiaVe >= 0)
);

-- Bảng dịch vụ
CREATE TABLE DichVu (
    MaDV    CHAR(5)       NOT NULL,
    TenDV   NVARCHAR(100) NOT NULL,
    MoTa    NVARCHAR(255) NULL,
    CONSTRAINT PK_DichVu PRIMARY KEY (MaDV),
    CONSTRAINT UQ_DichVu_Ten UNIQUE (TenDV)
);

-- Bảng trung gian: điểm du lịch cung cấp dịch vụ (quan hệ N-N)
CREATE TABLE DiemDuLich_DichVu (
    MaDiem  CHAR(6)       NOT NULL,
    MaDV    CHAR(5)       NOT NULL,
    DonGia  DECIMAL(10,0) NOT NULL DEFAULT 0,
    CONSTRAINT PK_Diem_DV PRIMARY KEY (MaDiem, MaDV),
    CONSTRAINT FK_DDV_Diem FOREIGN KEY (MaDiem) REFERENCES DiemDuLich(MaDiem),
    CONSTRAINT FK_DDV_DV   FOREIGN KEY (MaDV)   REFERENCES DichVu(MaDV),
    CONSTRAINT CK_DDV_DonGia CHECK (DonGia >= 0)
);
GO

-- =====================================================================
-- PHẦN 3. NHẬP DỮ LIỆU MẪU
-- =====================================================================
INSERT INTO DiaPhuong (MaDP, TenDP, Tinh) VALUES
('DP001', N'Long Hồ',      N'Vĩnh Long'),
('DP002', N'Bình Minh',    N'Vĩnh Long'),
('DP003', N'Trà Vinh',     N'Trà Vinh'),
('DP004', N'Cầu Kè',       N'Trà Vinh'),
('DP005', N'Mỏ Cày Nam',   N'Bến Tre'),
('DP006', N'Cái Bè',       N'Tiền Giang');

INSERT INTO LoaiHinh (MaLH, TenLH, MoTa) VALUES
('LH001', N'Sinh thái miệt vườn', N'Tham quan, trải nghiệm vườn cây ăn trái'),
('LH002', N'Sinh thái sông nước', N'Du lịch trên sông, kênh rạch, chợ nổi'),
('LH003', N'Sinh thái rừng',      N'Khám phá rừng, hệ sinh thái cây xanh'),
('LH004', N'Sinh thái nông nghiệp', N'Trải nghiệm hoạt động canh tác, làng nghề');

INSERT INTO DiemDuLich (MaDiem, TenDiem, DiaChi, MaDP, MaLH, GiaVe, MoTa) VALUES
('DD0001', N'Khu du lịch sinh thái sông Hậu',   N'Thị xã Bình Minh',               'DP002', 'LH002', 50000,  N'Trải nghiệm đời sống sông nước'),
('DD0002', N'Cù lao An Bình',                    N'Xã An Bình, huyện Long Hồ',      'DP001', 'LH001', 40000,  N'Vườn trái cây, đi xuồng'),
('DD0003', N'Vườn trái cây Chín Cần',            N'Xã Bình Hòa Phước, huyện Long Hồ','DP001', 'LH001', 60000,  N'Tham quan và thưởng thức chôm chôm, nhãn'),
('DD0004', N'Khu du lịch sinh thái Huỳnh Kha',   N'Phường 4, TP. Trà Vinh',         'DP003', 'LH003', 30000,  N'Không gian xanh, ẩm thực sinh thái'),
('DD0005', N'Vườn dừa sáp Cầu Kè',               N'Xã Phong Phú, huyện Cầu Kè',     'DP004', 'LH001', 45000,  N'Tham quan vườn dừa sáp, làm kẹo dừa'),
('DD0006', N'Làng nghề dừa Mỏ Cày',              N'Xã Tân Hội, huyện Mỏ Cày Nam',   'DP005', 'LH004', 35000,  N'Tham quan làng nghề chế biến dừa'),
('DD0007', N'Chợ nổi Cái Bè',                    N'Thị trấn Cái Bè, huyện Cái Bè',  'DP006', 'LH002', 80000,  N'Chợ nổi, thuyền tham quan'),
('DD0008', N'Trang trại rau hữu cơ',             N'Xã Đông Thạnh, thị xã Bình Minh','DP002', 'LH004', 0,      N'Trải nghiệm trồng rau, miễn phí vé');

INSERT INTO DichVu (MaDV, TenDV, MoTa) VALUES
('DV001', N'Đi xuồng',              N'Tham quan bằng xuồng chèo/xuồng máy'),
('DV002', N'Ăn trưa đặc sản',       N'Bữa ăn món địa phương'),
('DV003', N'Nghỉ homestay',         N'Lưu trú tại nhà dân'),
('DV004', N'Đạp xe tham quan',      N'Thuê xe đạp'),
('DV005', N'Hướng dẫn viên',        N'Dẫn tour tại điểm'),
('DV006', N'Trải nghiệm làm bánh',  N'Làm bánh dân gian');

INSERT INTO DiemDuLich_DichVu (MaDiem, MaDV, DonGia) VALUES
('DD0001','DV001', 30000), ('DD0001','DV002', 90000), ('DD0001','DV005', 100000),
('DD0002','DV001', 20000), ('DD0002','DV003', 250000), ('DD0002','DV004', 30000),
('DD0003','DV002', 80000), ('DD0003','DV006', 50000),
('DD0004','DV004', 25000), ('DD0004','DV005', 80000),
('DD0005','DV002', 70000), ('DD0005','DV006', 40000),
('DD0006','DV005', 60000), ('DD0006','DV006', 45000),
('DD0007','DV001', 50000), ('DD0007','DV002', 100000),
('DD0008','DV005', 50000);
GO

-- =====================================================================
-- PHẦN 4. CÁC CÂU TRUY VẤN MINH HỌA 
-- =====================================================================

-- 1. Hiển thị danh sách điểm du lịch
SELECT * FROM DiemDuLich;

-- 2. Tìm điểm du lịch theo địa phương (ví dụ: Long Hồ)
SELECT d.MaDiem, d.TenDiem, dp.TenDP
FROM DiemDuLich d JOIN DiaPhuong dp ON d.MaDP = dp.MaDP
WHERE dp.TenDP = N'Long Hồ';

-- 3. Tìm điểm du lịch theo loại hình (ví dụ: miệt vườn)
SELECT d.MaDiem, d.TenDiem, lh.TenLH
FROM DiemDuLich d JOIN LoaiHinh lh ON d.MaLH = lh.MaLH
WHERE lh.TenLH = N'Sinh thái miệt vườn';

-- 4. Tìm điểm du lịch có giá vé trong khoảng 30.000 - 60.000
SELECT MaDiem, TenDiem, GiaVe
FROM DiemDuLich
WHERE GiaVe BETWEEN 30000 AND 60000;

-- 5. Sắp xếp danh sách theo giá vé giảm dần
SELECT MaDiem, TenDiem, GiaVe
FROM DiemDuLich
ORDER BY GiaVe DESC;

-- 6. JOIN nhiều bảng: điểm du lịch + địa phương + loại hình
SELECT d.TenDiem, dp.TenDP, dp.Tinh, lh.TenLH, d.GiaVe
FROM DiemDuLich d
JOIN DiaPhuong dp ON d.MaDP = dp.MaDP
JOIN LoaiHinh  lh ON d.MaLH = lh.MaLH;

-- 7. JOIN: dịch vụ của từng điểm du lịch
SELECT d.TenDiem, dv.TenDV, x.DonGia
FROM DiemDuLich_DichVu x
JOIN DiemDuLich d ON x.MaDiem = d.MaDiem
JOIN DichVu dv    ON x.MaDV   = dv.MaDV
ORDER BY d.TenDiem;

-- 8. Đếm số lượng điểm du lịch theo địa phương
SELECT dp.TenDP, COUNT(d.MaDiem) AS SoDiem
FROM DiaPhuong dp LEFT JOIN DiemDuLich d ON dp.MaDP = d.MaDP
GROUP BY dp.TenDP;

-- 9. Giá vé trung bình
SELECT AVG(GiaVe) AS GiaVeTrungBinh FROM DiemDuLich;

-- 10. Điểm du lịch có giá vé cao nhất
SELECT TOP 1 WITH TIES MaDiem, TenDiem, GiaVe
FROM DiemDuLich ORDER BY GiaVe DESC;

-- 11. Điểm du lịch có giá vé thấp nhất
SELECT MaDiem, TenDiem, GiaVe
FROM DiemDuLich
WHERE GiaVe = (SELECT MIN(GiaVe) FROM DiemDuLich);

-- 12. GROUP BY + HAVING: loại hình có từ 2 điểm du lịch trở lên
SELECT lh.TenLH, COUNT(*) AS SoDiem, AVG(d.GiaVe) AS GiaVeTB
FROM DiemDuLich d JOIN LoaiHinh lh ON d.MaLH = lh.MaLH
GROUP BY lh.TenLH
HAVING COUNT(*) >= 2;

-- 13. Số dịch vụ của mỗi điểm, chỉ lấy điểm có từ 3 dịch vụ trở lên
SELECT d.TenDiem, COUNT(x.MaDV) AS SoDichVu
FROM DiemDuLich d JOIN DiemDuLich_DichVu x ON d.MaDiem = x.MaDiem
GROUP BY d.TenDiem
HAVING COUNT(x.MaDV) >= 3;

-- 14. Tổng giá vé theo tỉnh
SELECT dp.Tinh, SUM(d.GiaVe) AS TongGiaVe
FROM DiemDuLich d JOIN DiaPhuong dp ON d.MaDP = dp.MaDP
GROUP BY dp.Tinh;

-- 15. THÊM dữ liệu
INSERT INTO DiemDuLich (MaDiem, TenDiem, DiaChi, MaDP, MaLH, GiaVe, MoTa)
VALUES ('DD0009', N'Khu sinh thái thử nghiệm', N'Phường A, TP. Trà Vinh', 'DP003', 'LH003', 20000, N'Điểm thêm để minh họa INSERT');
SELECT * FROM DiemDuLich WHERE MaDiem = 'DD0009';   
-- 16. SỬA dữ liệu: tăng giá vé 10% cho điểm miệt vườn
UPDATE DiemDuLich
SET GiaVe = GiaVe * 1.1
WHERE MaLH = 'LH001';
SELECT MaDiem, TenDiem, MaLH, GiaVe FROM DiemDuLich WHERE MaLH = 'LH001';   

-- 17. XÓA dữ liệu
DELETE FROM DiemDuLich WHERE MaDiem = 'DD0009';
SELECT MaDiem, TenDiem, MaLH, GiaVe FROM DiemDuLich WHERE MaDiem = 'DD0009';   

-- 18. Kiểm tra ràng buộc 
INSERT INTO DiemDuLich VALUES ('DD0010', N'Test', N'x', 'DP999', 'LH001', 1000, NULL);  -- sai khóa ngoại
INSERT INTO DiemDuLich VALUES ('DD0011', N'Test', N'x', 'DP001', 'LH001', -5, NULL);    -- vi phạm CHECK GiaVe >= 0
DELETE FROM DiaPhuong WHERE MaDP = 'DP001';                                              -- còn bản ghi tham chiếu
DELETE FROM DiemDuLich WHERE MaDiem = 'DD0008';                                          -- còn dịch vụ tham chiếu (FK_DDV_Diem)
INSERT INTO DiaPhuong (MaDP, TenDP, Tinh) VALUES ('DP001', N'Test', N'Test');             -- trùng khóa chính
INSERT INTO LoaiHinh (MaLH, TenLH) VALUES ('LH009', N'Sinh thái rừng');                    -- trùng UNIQUE
