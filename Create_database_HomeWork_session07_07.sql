-- Create database Homework_session07_07
create database Homework_session07_07;
-- Bảng sinh viên (3 triệu records)
CREATE TABLE SinhVien (
    id SERIAL PRIMARY KEY,
    ma_sv VARCHAR(20) UNIQUE,
    ho_ten VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL,
    gioi_tinh VARCHAR(10),
    que_quan VARCHAR(100),
    ngay_sinh DATE,
    lop_id INTEGER,
    created_at TIMESTAMP DEFAULT NOW()
);
-- Bảng lớp học (500 records)
CREATE TABLE LopHoc (
    id SERIAL PRIMARY KEY,
    ma_lop VARCHAR(20) UNIQUE,
    ten_lop VARCHAR(100),
    khoa_id INTEGER
);
-- Bảng điểm (15 triệu records - mỗi SV có ~5 môn)
CREATE TABLE BangDiem (
    id SERIAL PRIMARY KEY,
    sinh_vien_id INTEGER,
    mon_hoc_id INTEGER,
    diem_so DECIMAL(4,2),
    hoc_ky VARCHAR(10),
    created_at TIMESTAMP DEFAULT NOW()
);
-- Bảng môn học (200 records)
CREATE TABLE MonHoc (
    id SERIAL PRIMARY KEY,
    ma_mon VARCHAR(20) UNIQUE,
    ten_mon VARCHAR(100)
);
-- insert data
INSERT INTO LopHoc (ma_lop, ten_lop, khoa_id) VALUES
('CNTT01', 'Công nghệ thông tin 1', 1),
('CNTT02', 'Công nghệ thông tin 2', 1),
('KTPM01', 'Kỹ thuật phần mềm 1', 1),
('HTTT01', 'Hệ thống thông tin 1', 1),
('KT01', 'Kế toán 1', 2),
('QTKD01', 'Quản trị kinh doanh 1', 3),
('TCNH01', 'Tài chính ngân hàng 1', 2),
('DTVT01', 'Điện tử viễn thông 1', 4),
('CK01', 'Cơ khí 1', 5),
('XD01', 'Xây dựng 1', 6);

--
INSERT INTO MonHoc (ma_mon, ten_mon) VALUES
('CT101', 'Lập trình C'),
('CT102', 'Lập trình C++'),
('CT103', 'Cấu trúc dữ liệu'),
('CT104', 'Cơ sở dữ liệu'),
('CT105', 'Hệ điều hành'),
('CT106', 'Mạng máy tính'),
('CT107', 'Phân tích thiết kế hệ thống'),
('CT108', 'Lập trình Web'),
('CT109', 'Trí tuệ nhân tạo'),
('CT110', 'An toàn thông tin');

--
INSERT INTO SinhVien (ma_sv, ho_ten, email, gioi_tinh, que_quan, ngay_sinh, lop_id) VALUES
('SV001', 'Nguyễn Văn An', 'an.nguyen@gmail.com', 'Nam', 'Hà Nội', '2003-05-12', 1),
('SV002', 'Trần Thị Bình', 'binh.tran@gmail.com', 'Nữ', 'Nam Định', '2003-08-21', 1),
('SV003', 'Lê Văn Cường', 'cuong.le@gmail.com', 'Nam', 'Hải Phòng', '2002-11-03', 2),
('SV004', 'Phạm Thị Dung', 'dung.pham@gmail.com', 'Nữ', 'Thanh Hóa', '2003-01-15', 2),
('SV005', 'Hoàng Văn Em', 'em.hoang@gmail.com', 'Nam', 'Nghệ An', '2002-09-09', 3),
('SV006', 'Vũ Thị Hạnh', 'hanh.vu@gmail.com', 'Nữ', 'Hà Nam', '2003-03-30', 3),
('SV007', 'Đặng Văn Long', 'long.dang@gmail.com', 'Nam', 'Bắc Ninh', '2002-07-18', 4),
('SV008', 'Ngô Thị Mai', 'mai.ngo@gmail.com', 'Nữ', 'Hà Nội', '2003-12-01', 4),
('SV009', 'Bùi Văn Nam', 'nam.bui@gmail.com', 'Nam', 'Thái Bình', '2002-04-22', 5),
('SV010', 'Phan Thị Oanh', 'oanh.phan@gmail.com', 'Nữ', 'Hưng Yên', '2003-06-10', 6);

--
INSERT INTO BangDiem (sinh_vien_id, mon_hoc_id, diem_so, hoc_ky) VALUES
(1, 1, 8.50, 'HK1'),
(1, 2, 7.80, 'HK1'),
(2, 1, 9.00, 'HK1'),
(2, 3, 8.20, 'HK1'),
(3, 2, 6.90, 'HK2'),
(3, 4, 7.50, 'HK2'),
(4, 1, 8.00, 'HK1'),
(5, 5, 7.30, 'HK2'),
(6, 6, 8.60, 'HK2'),
(7, 4, 9.10, 'HK1');

-- 1.1. Phân tích hiện trạng
EXPLAIN ANALYZE 
SELECT * FROM SinhVien WHERE email = 'nam.nguyen@techmaster.edu.vn';
-- 1.2. Tạo các Index cần thiết
-- Index cho email (tìm kiếm nhanh)
create index idx_SinhVien_email on SinhVien(email);
-- Index cho khóa ngoại lop_id (JOIN nhanh)
create index idx_SinhVien_lop_id on SinhVien(lop_id);
-- Index cho que_quan (báo cáo theo địa phương)
create index idx_SinhVien_que_quan on SinhVien(que_quan);
-- Index composite cho (gioi_tinh, que_quan) (báo cáo kết hợp)
create index idx_SinhVien_gioi_tinh_que_quan on SinhVien(gioi_tinh, que_quan);

-- 2.1. Tạo View cho báo cáo điểm tổng hợp
-- View phức tạp: Thông tin SV + Lớp + Điểm TB
CREATE VIEW v_bao_cao_diem AS
SELECT 
    sv.ma_sv,
    sv.ho_ten,
    sv.email,
    l.ten_lop,
	sv.que_quan,
	sv.gioi_tinh,
    COUNT(bd.id) as so_mon_hoc,
    AVG(bd.diem_so) as diem_trung_binh
FROM SinhVien sv
JOIN LopHoc l ON sv.lop_id = l.id
JOIN BangDiem bd ON sv.id = bd.sinh_vien_id
GROUP BY sv.id, sv.ma_sv, sv.ho_ten, sv.email, l.ten_lop;

select * from v_bao_cao_diem;

-- Sĩ số từng lớp
-- Điểm trung bình lớp
-- Phân loại học lực
create or replace view v_thong_ke_lop as
select
	l.ten_lop,
	l.ma_lop,
	count(distinct sv.id) as si_so,
	round(avg(bd.diem_so), 2) as diem_tb_lop,
	count(case when sub.diem_tb_sv >= 8.0 then 1 end) as so_luong_gioi,
	count(case when sub.diem_tb_sv >= 6.5 and sub.diem_tb_sv < 8.0 then 1 end) as so_luong_kha,
	count(case when sub.diem_tb_sv < 5.0 then 1 end) as so_luong_yeu
from LopHoc l join SinhVien sv on l.id = sv.lop_id
join(
	select sinh_vien_id, avg(diem_so) as diem_tb_sv
	from BangDiem group by sinh_vien_id
) sub on sv.id = sub.sinh_vien_id
left join BangDiem bd on sv.id = bd.sinh_vien_id
group by l.id, l.ten_lop, l.ma_lop;

select * from v_thong_ke_lop;

-- 2.3. Tạo Materialized View cho báo cáo
-- Dùng Materialized View cho báo cáo tổng hợp toàn trường
CREATE MATERIALIZED VIEW mv_thong_ke_toan_truong AS
SELECT 
    que_quan,
    gioi_tinh,
    COUNT(*) as so_luong,
    round(AVG(diem_trung_binh), 2) as diem_tb_tinh
FROM v_bao_cao_diem
GROUP BY que_quan, gioi_tinh;

create index idx_mv_quequan on mv_thong_ke_toan_truong(que_quan);

-- 3.1. Phân tích query plans
-- So sánh explain trước và sau khi tạo index
-- Trước index: Cost cao, số lượng trang cực lớn
-- Sau index: Cost giảm mạnh, áp dụng cho một vài node trong cây B-Tree, 1 lần truy xuất vào bảng chính

-- Đánh giá trade-off
-- Để thực hiện các lệnh phải cập nhật cả dữ liệu chính và ngoài.

-- 4.1. Tạo View bảo mật
-- View cho sinh viên - chỉ xem được thông tin của mình
CREATE VIEW v_sinh_vien_ca_nhan AS
SELECT 
    ma_sv, ho_ten, email, ten_lop, diem_trung_binh
FROM v_bao_cao_diem
WHERE email = CURRENT_USER;  -- Giả sử user = email

select * from v_sinh_vien_ca_nhan;
-- View cho giảng viên - ẩn thông tin nhạy cảm
CREATE VIEW v_giang_vien AS
SELECT 
    ma_sv, ho_ten, ten_lop, diem_trung_binh
FROM v_bao_cao_diem;

select * from v_giang_vien;