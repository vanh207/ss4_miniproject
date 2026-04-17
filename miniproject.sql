CREATE DATABASE MINIPROJECT;
USE MINIPROJECT;
-- Bảng giảng viên
CREATE TABLE Teacher (
    teacher_id   VARCHAR(10)  PRIMARY KEY,
    full_name    VARCHAR(100) NOT NULL,
    email        VARCHAR(100) NOT NULL UNIQUE
);

-- Bảng sinh viên
CREATE TABLE Student (
    student_id   VARCHAR(10)  PRIMARY KEY,
    full_name    VARCHAR(100) NOT NULL,
    date_of_birth DATE         NOT NULL,
    email        VARCHAR(100) NOT NULL UNIQUE
);

-- Bảng khóa học (FK tới Teacher)
CREATE TABLE Course (
    course_id    VARCHAR(10)  PRIMARY KEY,
    course_name  VARCHAR(150) NOT NULL,
    description  TEXT,
    session_count INT          NOT NULL,
    teacher_id   VARCHAR(10)  NOT NULL,
    FOREIGN KEY (teacher_id) REFERENCES Teacher(teacher_id)
);

-- Bảng đăng ký học
CREATE TABLE Enrollment (
    enrollment_id   INT AUTO_INCREMENT PRIMARY KEY,
    student_id      VARCHAR(10) NOT NULL,
    course_id       VARCHAR(10) NOT NULL,
    enrollment_date DATE        NOT NULL,
    FOREIGN KEY (student_id) REFERENCES Student(student_id),
    FOREIGN KEY (course_id)  REFERENCES Course(course_id),
    UNIQUE (student_id, course_id) -- không đăng ký trùng
);

-- Bảng kết quả học tập
CREATE TABLE Score (
    score_id      INT AUTO_INCREMENT PRIMARY KEY,
    student_id    VARCHAR(10)    NOT NULL,
    course_id     VARCHAR(10)    NOT NULL,
    midterm_score DECIMAL(4,2)  CHECK (midterm_score BETWEEN 0 AND 10),
    final_score   DECIMAL(4,2)  CHECK (final_score   BETWEEN 0 AND 10),
    FOREIGN KEY (student_id) REFERENCES Student(student_id),
    FOREIGN KEY (course_id)  REFERENCES Course(course_id),
    UNIQUE (student_id, course_id) -- mỗi SV 1 kết quả/khóa
);
INSERT INTO Teacher VALUES
    ('T001', 'Nguyễn Văn An',  'an.nguyen@uni.edu.vn'),
    ('T002', 'Trần Thị Bình',  'binh.tran@uni.edu.vn');

INSERT INTO Student VALUES
    ('SV001', 'Lê Minh Châu',  '2003-05-12', 'chau.le@sv.edu.vn'),
    ('SV002', 'Phạm Hồng Đào', '2002-11-30', 'dao.pham@sv.edu.vn'),
    ('SV003', 'Hoàng Tuấn Em', '2003-07-08', 'em.hoang@sv.edu.vn');

INSERT INTO Course VALUES
    ('C001', 'Cơ sở dữ liệu',       'Học SQL và thiết kế CSDL', 30, 'T001'),
    ('C002', 'Lập trình Python',     'Python cơ bản đến nâng cao', 24, 'T001'),
    ('C003', 'Toán rời rạc',        'Logic, đồ thị, tổ hợp', 20, 'T002');

INSERT INTO Enrollment (student_id, course_id, enrollment_date) VALUES
    ('SV001', 'C001', '2025-01-10'),
    ('SV001', 'C002', '2025-01-10'),
    ('SV002', 'C001', '2025-01-11'),
    ('SV002', 'C003', '2025-01-11'),
    ('SV003', 'C002', '2025-01-12');

INSERT INTO Score (student_id, course_id, midterm_score, final_score) VALUES
    ('SV001', 'C001', 7.5, 8.0),
    ('SV001', 'C002', 6.0, 7.5),
    ('SV002', 'C001', 8.5, 9.0),
    ('SV002', 'C003', 5.0, 6.5),
    ('SV003', 'C002', 9.0, 8.5);
    -- 1. Danh sách sinh viên và khóa học đã đăng ký
SELECT s.student_id, s.full_name, c.course_name, e.enrollment_date
FROM   Student s
JOIN   Enrollment e ON s.student_id = e.student_id
JOIN   Course c    ON c.course_id   = e.course_id
ORDER BY s.student_id;

-- 2. Điểm trung bình từng sinh viên (giữa kỳ + cuối kỳ)
SELECT s.student_id, s.full_name,
       ROUND(AVG(sc.midterm_score), 2) AS avg_midterm,
       ROUND(AVG(sc.final_score),   2) AS avg_final
FROM   Student s
JOIN   Score sc ON s.student_id = sc.student_id
GROUP BY s.student_id, s.full_name;

-- 3. Số sinh viên đăng ký mỗi khóa học
SELECT c.course_id, c.course_name,
       COUNT(e.student_id) AS so_sinh_vien
FROM   Course c
LEFT JOIN Enrollment e ON c.course_id = e.course_id
GROUP BY c.course_id, c.course_name;

-- 4. Khóa học của từng giảng viên
SELECT t.full_name AS giang_vien, c.course_name, c.session_count
FROM   Teacher t
JOIN   Course c ON t.teacher_id = c.teacher_id
ORDER BY t.full_name;

-- 5. Sinh viên có điểm cuối kỳ >= 8.0 (giỏi)
SELECT s.full_name, c.course_name, sc.final_score
FROM   Score sc
JOIN   Student s ON sc.student_id = s.student_id
JOIN   Course c  ON sc.course_id  = c.course_id
WHERE  sc.final_score >= 8.0
ORDER BY sc.final_score DESC;