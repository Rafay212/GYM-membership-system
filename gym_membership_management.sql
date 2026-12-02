-- ============================================================
-- GYM MEMBERSHIP MANAGEMENT SYSTEM
-- MySQL 8.0+ | Beginner-to-Advanced SQL Portfolio Project
-- Run this file in MySQL Workbench (Server > Data Import or open
-- the file and execute). This script creates a fresh database.
-- ============================================================

DROP DATABASE IF EXISTS gym_management;
CREATE DATABASE gym_management
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_0900_ai_ci;
USE gym_management;

-- ============================================================
-- 1. CORE TABLES
-- ============================================================

CREATE TABLE members (
    member_id       INT AUTO_INCREMENT PRIMARY KEY,
    first_name      VARCHAR(50) NOT NULL,
    last_name       VARCHAR(50) NOT NULL,
    email           VARCHAR(120) NOT NULL UNIQUE,
    phone           VARCHAR(25) UNIQUE,
    date_of_birth   DATE,
    gender          ENUM('Male','Female','Other','Prefer not to say') DEFAULT 'Prefer not to say',
    join_date       DATE NOT NULL DEFAULT (CURRENT_DATE),
    emergency_name  VARCHAR(100),
    emergency_phone VARCHAR(25),
    status          ENUM('Active','Inactive','Suspended') NOT NULL DEFAULT 'Active',
    created_at      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT chk_member_email CHECK (email LIKE '%_@_%._%')
) ENGINE=InnoDB;

CREATE TABLE membership_plans (
    plan_id       INT AUTO_INCREMENT PRIMARY KEY,
    plan_name     VARCHAR(60) NOT NULL UNIQUE,
    duration_days SMALLINT UNSIGNED NOT NULL,
    price         DECIMAL(10,2) NOT NULL,
    description   VARCHAR(255),
    is_active     BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT chk_plan_duration CHECK (duration_days > 0),
    CONSTRAINT chk_plan_price CHECK (price >= 0)
) ENGINE=InnoDB;

CREATE TABLE memberships (
    membership_id INT AUTO_INCREMENT PRIMARY KEY,
    member_id     INT NOT NULL,
    plan_id       INT NOT NULL,
    start_date    DATE NOT NULL,
    end_date      DATE NOT NULL,
    status        ENUM('Active','Expired','Cancelled','Frozen') NOT NULL DEFAULT 'Active',
    auto_renew    BOOLEAN NOT NULL DEFAULT FALSE,
    created_at    TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_membership_member FOREIGN KEY (member_id)
        REFERENCES members(member_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_membership_plan FOREIGN KEY (plan_id)
        REFERENCES membership_plans(plan_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_membership_dates CHECK (end_date >= start_date),
    INDEX idx_membership_member_dates (member_id, start_date, end_date),
    INDEX idx_membership_status_end (status, end_date)
) ENGINE=InnoDB;

CREATE TABLE payments (
    payment_id    INT AUTO_INCREMENT PRIMARY KEY,
    membership_id INT NOT NULL,
    payment_date  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    amount        DECIMAL(10,2) NOT NULL,
    payment_method ENUM('Cash','Card','Bank Transfer','JazzCash','EasyPaisa') NOT NULL,
    payment_status ENUM('Pending','Paid','Failed','Refunded') NOT NULL DEFAULT 'Paid',
    transaction_ref VARCHAR(100) UNIQUE,
    notes         VARCHAR(255),
    CONSTRAINT fk_payment_membership FOREIGN KEY (membership_id)
        REFERENCES memberships(membership_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_payment_amount CHECK (amount >= 0),
    INDEX idx_payment_date_status (payment_date, payment_status)
) ENGINE=InnoDB;

CREATE TABLE trainers (
    trainer_id    INT AUTO_INCREMENT PRIMARY KEY,
    first_name    VARCHAR(50) NOT NULL,
    last_name     VARCHAR(50) NOT NULL,
    email         VARCHAR(120) NOT NULL UNIQUE,
    phone         VARCHAR(25),
    specialization VARCHAR(100),
    hire_date     DATE NOT NULL,
    salary        DECIMAL(10,2) NOT NULL DEFAULT 0,
    status        ENUM('Active','Inactive') NOT NULL DEFAULT 'Active',
    CONSTRAINT chk_trainer_salary CHECK (salary >= 0)
) ENGINE=InnoDB;

CREATE TABLE employees (
    employee_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name  VARCHAR(50) NOT NULL,
    last_name   VARCHAR(50) NOT NULL,
    role        ENUM('Manager','Receptionist','Cleaner','Accountant','Maintenance') NOT NULL,
    email       VARCHAR(120) NOT NULL UNIQUE,
    phone       VARCHAR(25),
    hire_date   DATE NOT NULL,
    salary      DECIMAL(10,2) NOT NULL,
    status      ENUM('Active','Inactive') NOT NULL DEFAULT 'Active',
    CONSTRAINT chk_employee_salary CHECK (salary >= 0)
) ENGINE=InnoDB;

CREATE TABLE attendance (
    attendance_id INT AUTO_INCREMENT PRIMARY KEY,
    member_id     INT NOT NULL,
    check_in      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    check_out     DATETIME NULL,
    notes         VARCHAR(255),
    CONSTRAINT fk_attendance_member FOREIGN KEY (member_id)
        REFERENCES members(member_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_attendance_times CHECK (check_out IS NULL OR check_out >= check_in),
    INDEX idx_attendance_member_checkin (member_id, check_in),
    INDEX idx_attendance_checkin (check_in)
) ENGINE=InnoDB;

CREATE TABLE workout_plans (
    workout_plan_id INT AUTO_INCREMENT PRIMARY KEY,
    member_id       INT NOT NULL,
    trainer_id      INT NULL,
    plan_name       VARCHAR(100) NOT NULL,
    goal            ENUM('Weight Loss','Muscle Gain','Strength','Fitness','Rehabilitation') NOT NULL,
    start_date      DATE NOT NULL,
    end_date        DATE,
    notes           TEXT,
    CONSTRAINT fk_workout_member FOREIGN KEY (member_id)
        REFERENCES members(member_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_workout_trainer FOREIGN KEY (trainer_id)
        REFERENCES trainers(trainer_id) ON UPDATE CASCADE ON DELETE SET NULL,
    CONSTRAINT chk_workout_dates CHECK (end_date IS NULL OR end_date >= start_date)
) ENGINE=InnoDB;

CREATE TABLE exercises (
    exercise_id INT AUTO_INCREMENT PRIMARY KEY,
    exercise_name VARCHAR(100) NOT NULL UNIQUE,
    muscle_group  VARCHAR(60) NOT NULL,
    difficulty    ENUM('Beginner','Intermediate','Advanced') NOT NULL DEFAULT 'Beginner',
    equipment_needed VARCHAR(100)
) ENGINE=InnoDB;

CREATE TABLE workout_details (
    workout_detail_id INT AUTO_INCREMENT PRIMARY KEY,
    workout_plan_id  INT NOT NULL,
    exercise_id      INT NOT NULL,
    day_of_week      ENUM('Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday') NOT NULL,
    sets_count       TINYINT UNSIGNED NOT NULL,
    reps             VARCHAR(30) NOT NULL,
    rest_seconds     SMALLINT UNSIGNED DEFAULT 60,
    CONSTRAINT fk_detail_plan FOREIGN KEY (workout_plan_id)
        REFERENCES workout_plans(workout_plan_id) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_detail_exercise FOREIGN KEY (exercise_id)
        REFERENCES exercises(exercise_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_sets CHECK (sets_count > 0),
    UNIQUE KEY uq_plan_exercise_day (workout_plan_id, exercise_id, day_of_week)
) ENGINE=InnoDB;

CREATE TABLE trainer_assignments (
    assignment_id INT AUTO_INCREMENT PRIMARY KEY,
    trainer_id    INT NOT NULL,
    member_id     INT NOT NULL,
    assigned_date DATE NOT NULL,
    end_date      DATE NULL,
    session_rate  DECIMAL(10,2) NOT NULL DEFAULT 0,
    status        ENUM('Active','Completed','Cancelled') NOT NULL DEFAULT 'Active',
    CONSTRAINT fk_assignment_trainer FOREIGN KEY (trainer_id)
        REFERENCES trainers(trainer_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_assignment_member FOREIGN KEY (member_id)
        REFERENCES members(member_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_assignment_dates CHECK (end_date IS NULL OR end_date >= assigned_date),
    CONSTRAINT chk_session_rate CHECK (session_rate >= 0)
) ENGINE=InnoDB;

CREATE TABLE diet_plans (
    diet_plan_id INT AUTO_INCREMENT PRIMARY KEY,
    member_id    INT NOT NULL,
    trainer_id   INT NULL,
    plan_name    VARCHAR(100) NOT NULL,
    daily_calories INT UNSIGNED,
    start_date   DATE NOT NULL,
    end_date     DATE,
    notes        TEXT,
    CONSTRAINT fk_diet_member FOREIGN KEY (member_id)
        REFERENCES members(member_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_diet_trainer FOREIGN KEY (trainer_id)
        REFERENCES trainers(trainer_id) ON UPDATE CASCADE ON DELETE SET NULL,
    CONSTRAINT chk_diet_dates CHECK (end_date IS NULL OR end_date >= start_date)
) ENGINE=InnoDB;

CREATE TABLE equipment (
    equipment_id INT AUTO_INCREMENT PRIMARY KEY,
    equipment_name VARCHAR(100) NOT NULL,
    category       VARCHAR(60) NOT NULL,
    purchase_date  DATE,
    purchase_cost  DECIMAL(12,2) NOT NULL DEFAULT 0,
    quantity       SMALLINT UNSIGNED NOT NULL DEFAULT 1,
    condition_status ENUM('Excellent','Good','Needs Repair','Out of Service') NOT NULL DEFAULT 'Good',
    last_maintenance DATE,
    CONSTRAINT chk_equipment_cost CHECK (purchase_cost >= 0),
    INDEX idx_equipment_condition (condition_status)
) ENGINE=InnoDB;

CREATE TABLE fitness_classes (
    class_id       INT AUTO_INCREMENT PRIMARY KEY,
    class_name     VARCHAR(100) NOT NULL,
    trainer_id     INT NULL,
    class_datetime DATETIME NOT NULL,
    duration_minutes SMALLINT UNSIGNED NOT NULL,
    capacity       SMALLINT UNSIGNED NOT NULL,
    room           VARCHAR(50),
    CONSTRAINT fk_class_trainer FOREIGN KEY (trainer_id)
        REFERENCES trainers(trainer_id) ON UPDATE CASCADE ON DELETE SET NULL,
    CONSTRAINT chk_class_duration CHECK (duration_minutes > 0),
    CONSTRAINT chk_class_capacity CHECK (capacity > 0),
    INDEX idx_class_datetime (class_datetime)
) ENGINE=InnoDB;

CREATE TABLE class_bookings (
    booking_id   INT AUTO_INCREMENT PRIMARY KEY,
    class_id     INT NOT NULL,
    member_id    INT NOT NULL,
    booking_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status       ENUM('Booked','Attended','Cancelled','No Show') NOT NULL DEFAULT 'Booked',
    CONSTRAINT fk_booking_class FOREIGN KEY (class_id)
        REFERENCES fitness_classes(class_id) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_booking_member FOREIGN KEY (member_id)
        REFERENCES members(member_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    UNIQUE KEY uq_class_member (class_id, member_id)
) ENGINE=InnoDB;

-- Optional accounting and audit tables
CREATE TABLE expenses (
    expense_id   INT AUTO_INCREMENT PRIMARY KEY,
    expense_date DATE NOT NULL,
    category     VARCHAR(80) NOT NULL,
    description  VARCHAR(255),
    amount       DECIMAL(12,2) NOT NULL,
    paid_to      VARCHAR(100),
    CONSTRAINT chk_expense_amount CHECK (amount >= 0),
    INDEX idx_expense_date (expense_date)
) ENGINE=InnoDB;

CREATE TABLE audit_log (
    audit_id    BIGINT AUTO_INCREMENT PRIMARY KEY,
    table_name  VARCHAR(64) NOT NULL,
    action_type VARCHAR(20) NOT NULL,
    record_id   INT NOT NULL,
    action_time TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    changed_by  VARCHAR(100) NOT NULL DEFAULT (CURRENT_USER()),
    details     JSON
) ENGINE=InnoDB;

-- ============================================================
-- 2. SAMPLE DATA
-- ============================================================

INSERT INTO members
(first_name,last_name,email,phone,date_of_birth,gender,join_date,emergency_name,emergency_phone,status)
VALUES
('Ali','Khan','ali.khan@example.com','03001234567','2000-04-12','Male','2025-01-05','Ahmed Khan','03007654321','Active'),
('Ayesha','Malik','ayesha.malik@example.com','03011234567','1998-08-22','Female','2025-02-10','Sara Malik','03017654321','Active'),
('Usman','Raza','usman.raza@example.com','03021234567','1995-02-18','Male','2025-03-01','Bilal Raza','03027654321','Active'),
('Fatima','Noor','fatima.noor@example.com','03031234567','2002-11-09','Female','2025-03-15','Hina Noor','03037654321','Active'),
('Hamza','Sheikh','hamza.sheikh@example.com','03041234567','1992-06-30','Male','2025-04-01','Omar Sheikh','03047654321','Inactive'),
('Zainab','Iqbal','zainab.iqbal@example.com','03051234567','1999-01-14','Female','2025-04-20','Mariam Iqbal','03057654321','Active'),
('Bilal','Ahmed','bilal.ahmed@example.com','03061234567','1997-09-05','Male','2025-05-02','Saad Ahmed','03067654321','Suspended'),
('Maham','Asif','maham.asif@example.com','03071234567','2001-12-01','Female','2025-05-18','Nida Asif','03077654321','Active'),
('Hassan','Tariq','hassan.tariq@example.com','03081234567','1994-03-25','Male','2025-06-04','Tariq Hassan','03087654321','Active'),
('Noor','Fatima','noor.fatima@example.com','03091234567','2003-07-17','Female','2025-06-21','Amina Noor','03097654321','Active');

INSERT INTO membership_plans (plan_name,duration_days,price,description) VALUES
('Monthly',30,5000.00,'30-day standard gym access'),
('Quarterly',90,13500.00,'90-day gym access'),
('Half Yearly',180,25000.00,'180-day gym access'),
('Annual',365,45000.00,'365-day gym access'),
('Student Monthly',30,3500.00,'Discounted monthly student plan');

INSERT INTO memberships (member_id,plan_id,start_date,end_date,status,auto_renew) VALUES
(1,2,'2025-01-05','2025-04-05','Expired',FALSE),
(1,4,'2026-01-01','2027-01-01','Active',TRUE),
(2,3,'2026-02-01','2026-07-31','Expired',FALSE),
(3,1,'2026-11-15','2026-12-15','Active',FALSE),
(4,5,'2026-11-20','2026-12-20','Active',FALSE),
(5,1,'2025-04-01','2025-05-01','Expired',FALSE),
(6,2,'2026-10-01','2026-12-30','Active',FALSE),
(7,1,'2026-09-01','2026-10-01','Cancelled',FALSE),
(8,4,'2026-06-01','2027-06-01','Active',TRUE),
(9,3,'2026-08-01','2027-01-28','Active',FALSE),
(10,1,'2026-11-25','2026-12-25','Active',FALSE);

INSERT INTO payments (membership_id,payment_date,amount,payment_method,payment_status,transaction_ref,notes) VALUES
(1,'2025-01-05 10:00:00',13500,'Cash','Paid','TXN-1001','Quarterly plan'),
(2,'2026-01-01 11:00:00',45000,'Card','Paid','TXN-1002','Annual renewal'),
(3,'2026-02-01 12:00:00',25000,'Bank Transfer','Paid','TXN-1003','Half-year plan'),
(4,'2026-11-15 09:30:00',5000,'JazzCash','Paid','TXN-1004','Monthly plan'),
(5,'2026-11-20 10:30:00',3500,'EasyPaisa','Paid','TXN-1005','Student plan'),
(6,'2025-04-01 14:00:00',5000,'Cash','Paid','TXN-1006','Monthly plan'),
(7,'2026-10-01 15:00:00',13500,'Card','Paid','TXN-1007','Quarterly plan'),
(8,'2026-09-01 13:00:00',5000,'Cash','Refunded','TXN-1008','Cancelled membership refund'),
(9,'2026-06-01 10:00:00',45000,'Bank Transfer','Paid','TXN-1009','Annual plan'),
(10,'2026-08-01 16:00:00',25000,'Card','Paid','TXN-1010','Half-year plan'),
(11,'2026-11-25 17:00:00',5000,'Cash','Paid','TXN-1011','Monthly plan');

INSERT INTO trainers (first_name,last_name,email,phone,specialization,hire_date,salary,status) VALUES
('Usama','Khalid','usama.trainer@example.com','03101234567','Strength Training','2023-01-10',85000,'Active'),
('Sana','Javed','sana.trainer@example.com','03111234567','Yoga and Mobility','2023-05-15',80000,'Active'),
('Danish','Akram','danish.trainer@example.com','03121234567','Weight Loss','2024-02-01',75000,'Active'),
('Hira','Shah','hira.trainer@example.com','03131234567','Nutrition and Fitness','2024-06-20',78000,'Active');

INSERT INTO employees (first_name,last_name,role,email,phone,hire_date,salary,status) VALUES
('Kamran','Ali','Manager','kamran.manager@example.com','03201234567','2022-01-01',120000,'Active'),
('Sadia','Bashir','Receptionist','sadia.frontdesk@example.com','03211234567','2024-03-01',45000,'Active'),
('Imran','Yousaf','Maintenance','imran.maintenance@example.com','03221234567','2023-08-15',50000,'Active'),
('Nadia','Rauf','Accountant','nadia.accounts@example.com','03231234567','2024-01-10',65000,'Active');

INSERT INTO attendance (member_id,check_in,check_out,notes) VALUES
(1,'2026-11-25 07:00:00','2026-11-25 08:15:00',NULL),
(2,'2026-11-25 08:00:00','2026-11-25 09:00:00',NULL),
(3,'2026-11-25 18:00:00','2026-11-25 19:30:00',NULL),
(4,'2026-11-26 09:00:00','2026-11-26 10:00:00',NULL),
(6,'2026-11-26 17:00:00','2026-11-26 18:10:00',NULL),
(8,'2026-11-27 07:30:00','2026-11-27 08:30:00',NULL),
(9,'2026-11-27 19:00:00','2026-11-27 20:00:00',NULL),
(1,'2026-11-28 07:05:00','2026-11-28 08:20:00',NULL),
(3,'2026-11-29 18:10:00',NULL,'Currently checked in (sample open visit)'),
(10,'2026-11-29 10:00:00','2026-11-29 11:00:00',NULL);

INSERT INTO workout_plans (member_id,trainer_id,plan_name,goal,start_date,end_date,notes) VALUES
(1,1,'Ali Strength Foundation','Strength','2026-01-05',NULL,'Progressive overload; review monthly'),
(2,2,'Ayesha Mobility Plan','Fitness','2026-02-01','2026-07-31','Mobility and core stability'),
(3,3,'Usman Fat Loss Plan','Weight Loss','2026-11-15','2027-02-15','Three strength and two cardio days'),
(4,4,'Fatima General Fitness','Fitness','2026-11-20',NULL,'Beginner full-body plan'),
(6,2,'Zainab Conditioning','Fitness','2026-10-01',NULL,'Low-impact conditioning');

INSERT INTO exercises (exercise_name,muscle_group,difficulty,equipment_needed) VALUES
('Barbell Squat','Legs','Intermediate','Barbell and rack'),
('Push Up','Chest','Beginner','None'),
('Lat Pulldown','Back','Beginner','Cable machine'),
('Deadlift','Back and Legs','Advanced','Barbell'),
('Plank','Core','Beginner','Mat'),
('Dumbbell Shoulder Press','Shoulders','Intermediate','Dumbbells'),
('Treadmill Run','Cardio','Beginner','Treadmill'),
('Lunges','Legs','Beginner','Dumbbells optional');

INSERT INTO workout_details (workout_plan_id,exercise_id,day_of_week,sets_count,reps,rest_seconds) VALUES
(1,1,'Monday',4,'8-10',90),(1,4,'Monday',3,'6-8',120),
(1,6,'Wednesday',3,'10-12',60),(1,5,'Friday',3,'45 seconds',45),
(2,2,'Tuesday',3,'10-12',60),(2,5,'Thursday',3,'30 seconds',45),
(3,7,'Monday',1,'20 minutes',0),(3,8,'Wednesday',3,'12 each leg',60),
(4,2,'Monday',3,'8-10',60),(4,3,'Wednesday',3,'12',60),
(5,7,'Tuesday',1,'15 minutes',0),(5,5,'Thursday',3,'30 seconds',45);

INSERT INTO trainer_assignments (trainer_id,member_id,assigned_date,end_date,session_rate,status) VALUES
(1,1,'2026-01-05',NULL,2500,'Active'),
(2,2,'2026-02-01','2026-07-31',2200,'Completed'),
(3,3,'2026-11-15',NULL,2000,'Active'),
(4,4,'2026-11-20',NULL,2200,'Active'),
(2,6,'2026-10-01',NULL,2200,'Active'),
(1,9,'2026-08-01',NULL,2500,'Active');

INSERT INTO diet_plans (member_id,trainer_id,plan_name,daily_calories,start_date,end_date,notes) VALUES
(1,4,'Strength Support Nutrition',2600,'2026-01-05',NULL,'Adequate protein and balanced meals'),
(2,4,'Balanced Wellness Diet',1900,'2026-02-01','2026-07-31','Individual calorie target; review regularly'),
(3,4,'Moderate Calorie Deficit',2100,'2026-11-15','2027-02-15','Hydration and whole foods');

INSERT INTO equipment (equipment_name,category,purchase_date,purchase_cost,quantity,condition_status,last_maintenance) VALUES
('Commercial Treadmill','Cardio','2024-01-10',450000,4,'Good','2026-09-10'),
('Olympic Barbell','Strength','2023-05-01',45000,8,'Excellent','2026-10-01'),
('Adjustable Bench','Strength','2023-06-15',35000,6,'Needs Repair','2026-07-15'),
('Cable Machine','Strength','2024-03-20',280000,2,'Good','2026-08-20'),
('Yoga Mat','Accessories','2025-01-05',3500,20,'Excellent','2026-10-10');

INSERT INTO fitness_classes (class_name,trainer_id,class_datetime,duration_minutes,capacity,room) VALUES
('Morning Yoga',2,'2026-12-03 08:00:00',60,15,'Studio A'),
('HIIT Training',3,'2026-12-03 18:00:00',45,12,'Studio B'),
('Strength Basics',1,'2026-12-04 17:00:00',60,10,'Weight Room'),
('Weekend Mobility',2,'2026-12-05 10:00:00',50,15,'Studio A');

INSERT INTO class_bookings (class_id,member_id,status) VALUES
(1,2,'Booked'),(1,4,'Booked'),(1,6,'Booked'),
(2,1,'Booked'),(2,3,'Booked'),(3,1,'Booked'),(3,9,'Booked'),
(4,2,'Booked'),(4,8,'Booked');

INSERT INTO expenses (expense_date,category,description,amount,paid_to) VALUES
('2026-11-01','Rent','Monthly building rent',180000,'Property Owner'),
('2026-11-03','Utilities','Electricity and water',45000,'Utility Providers'),
('2026-11-05','Maintenance','Treadmill servicing',12000,'Service Company'),
('2026-11-10','Supplies','Cleaning supplies',6500,'Local Supplier'),
('2026-11-15','Marketing','Social media campaign',15000,'Marketing Agency');

-- ============================================================
-- 3. BEGINNER QUERIES: SELECT, WHERE, ORDER BY, LIMIT
-- ============================================================

-- Q1: Show all members.
SELECT * FROM members;

-- Q2: Show only active members.
SELECT member_id, first_name, last_name, email
FROM members
WHERE status = 'Active';

-- Q3: Members who joined during 2026.
SELECT *
FROM members
WHERE join_date >= '2026-01-01' AND join_date < '2027-01-01';

-- Q4: Members whose first name starts with A.
SELECT * FROM members WHERE first_name LIKE 'A%';

-- Q5: Members born between two dates.
SELECT * FROM members
WHERE date_of_birth BETWEEN '1995-01-01' AND '2000-12-31';

-- Q6: Members with no phone number.
SELECT * FROM members WHERE phone IS NULL;

-- Q7: Highest-priced plans.
SELECT * FROM membership_plans ORDER BY price DESC LIMIT 3;

-- Q8: IN, NOT IN, DISTINCT.
SELECT DISTINCT gender FROM members;
SELECT * FROM members WHERE status IN ('Active','Suspended');
SELECT * FROM members WHERE status NOT IN ('Inactive','Suspended');

-- Q9: Update and delete examples (review WHERE carefully before executing).
-- UPDATE members SET phone = '03009998888' WHERE member_id = 1;
-- DELETE FROM class_bookings WHERE booking_id = 9;

-- ============================================================
-- 4. AGGREGATE FUNCTIONS, GROUP BY, HAVING
-- ============================================================

-- Q10: Count all members and active members.
SELECT COUNT(*) AS total_members,
       SUM(status = 'Active') AS active_members
FROM members;

-- Q11: Average membership plan price.
SELECT AVG(price) AS average_plan_price FROM membership_plans;

-- Q12: Revenue by payment method (paid payments only).
SELECT payment_method, COUNT(*) AS transactions,
       SUM(amount) AS revenue
FROM payments
WHERE payment_status = 'Paid'
GROUP BY payment_method
ORDER BY revenue DESC;

-- Q13: Trainers with at least two assigned members.
SELECT t.trainer_id, CONCAT(t.first_name,' ',t.last_name) AS trainer,
       COUNT(*) AS assigned_members
FROM trainers t
JOIN trainer_assignments ta ON ta.trainer_id = t.trainer_id
WHERE ta.status = 'Active'
GROUP BY t.trainer_id, t.first_name, t.last_name
HAVING COUNT(*) >= 2;

-- ============================================================
-- 5. JOINS
-- ============================================================

-- Q14: INNER JOIN - member subscriptions and plan names.
SELECT m.member_id, CONCAT(m.first_name,' ',m.last_name) AS member,
       p.plan_name, ms.start_date, ms.end_date, ms.status
FROM members m
INNER JOIN memberships ms ON ms.member_id = m.member_id
INNER JOIN membership_plans p ON p.plan_id = ms.plan_id;

-- Q15: LEFT JOIN - every member, including those with no membership.
SELECT m.member_id, m.first_name, m.last_name, ms.membership_id
FROM members m
LEFT JOIN memberships ms ON ms.member_id = m.member_id;

-- Q16: RIGHT JOIN example.
SELECT m.first_name, ms.membership_id
FROM memberships ms
RIGHT JOIN members m ON m.member_id = ms.member_id;

-- Q17: SELF JOIN - pairs of members with the same gender.
SELECT a.first_name AS member_1, b.first_name AS member_2, a.gender
FROM members a
JOIN members b ON a.gender = b.gender AND a.member_id < b.member_id;

-- Q18: CROSS JOIN - possible member/plan combinations.
SELECT m.first_name, p.plan_name
FROM members m CROSS JOIN membership_plans p
LIMIT 20;

-- Q19: Members who have never checked in (anti-join).
SELECT m.member_id, m.first_name, m.last_name
FROM members m
LEFT JOIN attendance a ON a.member_id = m.member_id
WHERE a.attendance_id IS NULL;

-- ============================================================
-- 6. SUBQUERIES, CASE, SET OPERATORS
-- ============================================================

-- Q20: Members with a membership more expensive than the average plan.
SELECT DISTINCT m.member_id, m.first_name, m.last_name
FROM members m
JOIN memberships ms ON ms.member_id = m.member_id
JOIN membership_plans p ON p.plan_id = ms.plan_id
WHERE p.price > (SELECT AVG(price) FROM membership_plans);

-- Q21: Plans that have never been purchased.
SELECT p.*
FROM membership_plans p
WHERE NOT EXISTS (
    SELECT 1 FROM memberships ms WHERE ms.plan_id = p.plan_id
);

-- Q22: CASE expression to label members by age group.
SELECT first_name, last_name,
       TIMESTAMPDIFF(YEAR,date_of_birth,CURDATE()) AS age,
       CASE
         WHEN date_of_birth IS NULL THEN 'Not provided'
         WHEN TIMESTAMPDIFF(YEAR,date_of_birth,CURDATE()) < 20 THEN 'Under 20'
         WHEN TIMESTAMPDIFF(YEAR,date_of_birth,CURDATE()) < 30 THEN '20-29'
         WHEN TIMESTAMPDIFF(YEAR,date_of_birth,CURDATE()) < 40 THEN '30-39'
         ELSE '40+'
       END AS age_group
FROM members;

-- Q23: UNION - one combined list of people (member and trainer).
SELECT first_name, last_name, 'Member' AS person_type FROM members
UNION
SELECT first_name, last_name, 'Trainer' AS person_type FROM trainers;

-- ============================================================
-- 7. DATE, STRING, NUMERIC FUNCTIONS
-- ============================================================

-- Q24: Memberships expiring within the next 7 days.
SELECT m.first_name, m.last_name, ms.end_date,
       DATEDIFF(ms.end_date,CURDATE()) AS days_remaining
FROM memberships ms
JOIN members m ON m.member_id = ms.member_id
WHERE ms.status = 'Active'
  AND ms.end_date BETWEEN CURDATE() AND DATE_ADD(CURDATE(), INTERVAL 7 DAY);

-- Q25: Monthly payment revenue for the current year.
SELECT YEAR(payment_date) AS payment_year,
       MONTH(payment_date) AS payment_month,
       SUM(amount) AS revenue
FROM payments
WHERE payment_status = 'Paid'
  AND YEAR(payment_date) = YEAR(CURDATE())
GROUP BY YEAR(payment_date), MONTH(payment_date)
ORDER BY payment_year, payment_month;

-- Q26: String functions.
SELECT UPPER(first_name) AS first_name_upper,
       LOWER(email) AS email_lower,
       CONCAT(first_name,' ',last_name) AS full_name,
       CHAR_LENGTH(first_name) AS name_length
FROM members;

-- Q27: Attendance duration in minutes.
SELECT attendance_id, member_id,
       TIMESTAMPDIFF(MINUTE,check_in,check_out) AS visit_minutes
FROM attendance
WHERE check_out IS NOT NULL;

-- ============================================================
-- 8. CTEs AND WINDOW FUNCTIONS (MySQL 8)
-- ============================================================

-- Q28: CTE - paid revenue by member.
WITH member_spending AS (
    SELECT ms.member_id, SUM(p.amount) AS total_paid
    FROM memberships ms
    JOIN payments p ON p.membership_id = ms.membership_id
    WHERE p.payment_status = 'Paid'
    GROUP BY ms.member_id
)
SELECT m.first_name, m.last_name, COALESCE(s.total_paid,0) AS total_paid
FROM members m
LEFT JOIN member_spending s ON s.member_id = m.member_id
ORDER BY total_paid DESC;

-- Q29: ROW_NUMBER, RANK, DENSE_RANK - rank members by attendance.
SELECT member_id, visit_count,
       ROW_NUMBER() OVER (ORDER BY visit_count DESC) AS row_num,
       RANK() OVER (ORDER BY visit_count DESC) AS attendance_rank,
       DENSE_RANK() OVER (ORDER BY visit_count DESC) AS dense_rank_value
FROM (
    SELECT member_id, COUNT(*) AS visit_count
    FROM attendance
    GROUP BY member_id
) visits;

-- Q30: Running monthly revenue total.
WITH monthly_revenue AS (
    SELECT DATE_FORMAT(payment_date,'%Y-%m') AS revenue_month,
           SUM(amount) AS revenue
    FROM payments
    WHERE payment_status = 'Paid'
    GROUP BY DATE_FORMAT(payment_date,'%Y-%m')
)
SELECT revenue_month, revenue,
       SUM(revenue) OVER (ORDER BY revenue_month) AS running_revenue
FROM monthly_revenue;

-- Q31: LAG - compare revenue with previous month.
WITH monthly_revenue AS (
    SELECT DATE_FORMAT(payment_date,'%Y-%m') AS revenue_month,
           SUM(amount) AS revenue
    FROM payments
    WHERE payment_status = 'Paid'
    GROUP BY DATE_FORMAT(payment_date,'%Y-%m')
)
SELECT revenue_month, revenue,
       LAG(revenue) OVER (ORDER BY revenue_month) AS previous_month_revenue
FROM monthly_revenue;

-- ============================================================
-- 9. VIEWS
-- ============================================================

CREATE OR REPLACE VIEW v_member_memberships AS
SELECT m.member_id, CONCAT(m.first_name,' ',m.last_name) AS member_name,
       m.email, p.plan_name, ms.start_date, ms.end_date, ms.status AS membership_status
FROM members m
JOIN memberships ms ON ms.member_id = m.member_id
JOIN membership_plans p ON p.plan_id = ms.plan_id;

CREATE OR REPLACE VIEW v_monthly_revenue AS
SELECT DATE_FORMAT(payment_date,'%Y-%m') AS revenue_month,
       SUM(amount) AS total_revenue,
       COUNT(*) AS paid_transactions
FROM payments
WHERE payment_status = 'Paid'
GROUP BY DATE_FORMAT(payment_date,'%Y-%m');

CREATE OR REPLACE VIEW v_attendance_summary AS
SELECT m.member_id, CONCAT(m.first_name,' ',m.last_name) AS member_name,
       COUNT(a.attendance_id) AS total_visits,
       MAX(a.check_in) AS last_visit
FROM members m
LEFT JOIN attendance a ON a.member_id = m.member_id
GROUP BY m.member_id, m.first_name, m.last_name;

-- Example: SELECT * FROM v_member_memberships;
-- Example: SELECT * FROM v_monthly_revenue;

-- ============================================================
-- 10. STORED PROCEDURES
-- ============================================================

DELIMITER $$

CREATE PROCEDURE sp_register_member(
    IN p_first_name VARCHAR(50),
    IN p_last_name VARCHAR(50),
    IN p_email VARCHAR(120),
    IN p_phone VARCHAR(25),
    IN p_date_of_birth DATE
)
BEGIN
    INSERT INTO members(first_name,last_name,email,phone,date_of_birth)
    VALUES(p_first_name,p_last_name,p_email,p_phone,p_date_of_birth);
    SELECT LAST_INSERT_ID() AS new_member_id;
END$$

CREATE PROCEDURE sp_record_payment(
    IN p_membership_id INT,
    IN p_amount DECIMAL(10,2),
    IN p_method VARCHAR(30),
    IN p_reference VARCHAR(100)
)
BEGIN
    IF p_amount < 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Payment amount cannot be negative';
    END IF;

    INSERT INTO payments(membership_id,amount,payment_method,payment_status,transaction_ref)
    VALUES(p_membership_id,p_amount,p_method,'Paid',p_reference);
END$$

CREATE PROCEDURE sp_member_attendance_report(IN p_member_id INT)
BEGIN
    SELECT m.member_id, CONCAT(m.first_name,' ',m.last_name) AS member_name,
           COUNT(a.attendance_id) AS visits,
           MIN(a.check_in) AS first_visit,
           MAX(a.check_in) AS latest_visit
    FROM members m
    LEFT JOIN attendance a ON a.member_id = m.member_id
    WHERE m.member_id = p_member_id
    GROUP BY m.member_id,m.first_name,m.last_name;
END$$

-- ============================================================
-- 11. TRIGGERS
-- ============================================================

CREATE TRIGGER trg_members_after_update
AFTER UPDATE ON members
FOR EACH ROW
BEGIN
    INSERT INTO audit_log(table_name,action_type,record_id,details)
    VALUES(
        'members','UPDATE',NEW.member_id,
        JSON_OBJECT(
            'old_status',OLD.status,
            'new_status',NEW.status,
            'old_email',OLD.email,
            'new_email',NEW.email
        )
    );
END$$

CREATE TRIGGER trg_membership_before_insert
BEFORE INSERT ON memberships
FOR EACH ROW
BEGIN
    IF NEW.end_date < NEW.start_date THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Membership end date cannot be before start date';
    END IF;
END$$

DELIMITER ;

-- Procedure examples (uncomment to test; email must be unique).
-- CALL sp_register_member('Test','Member','test.member@example.com','03990000000','2001-01-01');
-- CALL sp_member_attendance_report(1);
-- CALL sp_record_payment(4,5000,'Cash','TEST-PAY-001');

-- Trigger test (creates an audit record).
-- UPDATE members SET status = 'Inactive' WHERE member_id = 10;
-- SELECT * FROM audit_log;

-- ============================================================
-- 12. TRANSACTIONS
-- ============================================================

-- Safe demonstration: transaction is rolled back, so sample data stays unchanged.
START TRANSACTION;
INSERT INTO expenses(expense_date,category,description,amount,paid_to)
VALUES(CURDATE(),'Test','Transaction rollback demonstration',100,'Test Vendor');
ROLLBACK;

-- Example COMMIT pattern:
-- START TRANSACTION;
-- INSERT INTO payments(membership_id,amount,payment_method,payment_status,transaction_ref)
-- VALUES(4,5000,'Cash','Paid','TXN-COMMIT-001');
-- COMMIT;

-- ============================================================
-- 13. INDEXES AND EXPLAIN
-- ============================================================

CREATE INDEX idx_members_name ON members(last_name,first_name);
CREATE INDEX idx_payments_membership_status ON payments(membership_id,payment_status);

-- Compare execution plan for a common lookup.
EXPLAIN
SELECT * FROM memberships
WHERE member_id = 1 AND status = 'Active';

-- ============================================================
-- 14. BUSINESS REPORTS / CAPSTONE QUERIES
-- ============================================================

-- R1: Total paid revenue.
SELECT COALESCE(SUM(amount),0) AS total_paid_revenue
FROM payments WHERE payment_status = 'Paid';

-- R2: Revenue minus recorded expenses (simple cash-basis snapshot).
SELECT
  (SELECT COALESCE(SUM(amount),0) FROM payments WHERE payment_status='Paid')
  - (SELECT COALESCE(SUM(amount),0) FROM expenses) AS net_cash_before_other_costs;

-- R3: Members with an active membership today.
SELECT DISTINCT m.member_id,m.first_name,m.last_name
FROM members m
JOIN memberships ms ON ms.member_id=m.member_id
WHERE ms.status='Active'
  AND CURDATE() BETWEEN ms.start_date AND ms.end_date;

-- R4: Members with no successful payment.
SELECT m.member_id,m.first_name,m.last_name
FROM members m
WHERE NOT EXISTS (
    SELECT 1
    FROM memberships ms
    JOIN payments p ON p.membership_id=ms.membership_id
    WHERE ms.member_id=m.member_id AND p.payment_status='Paid'
);

-- R5: Class occupancy.
SELECT fc.class_id,fc.class_name,fc.class_datetime,fc.capacity,
       SUM(cb.status IN ('Booked','Attended')) AS reserved_seats,
       fc.capacity - SUM(cb.status IN ('Booked','Attended')) AS available_seats
FROM fitness_classes fc
LEFT JOIN class_bookings cb ON cb.class_id=fc.class_id
GROUP BY fc.class_id,fc.class_name,fc.class_datetime,fc.capacity;

-- R6: Equipment requiring maintenance.
SELECT * FROM equipment
WHERE condition_status IN ('Needs Repair','Out of Service');

-- R7: Most popular exercises in workout plans.
SELECT e.exercise_name,COUNT(*) AS plan_uses
FROM exercises e
JOIN workout_details wd ON wd.exercise_id=e.exercise_id
GROUP BY e.exercise_id,e.exercise_name
ORDER BY plan_uses DESC;

-- R8: Trainer workload and active assignments.
SELECT t.trainer_id,CONCAT(t.first_name,' ',t.last_name) AS trainer_name,
       COUNT(ta.assignment_id) AS active_assignments
FROM trainers t
LEFT JOIN trainer_assignments ta
  ON ta.trainer_id=t.trainer_id AND ta.status='Active'
GROUP BY t.trainer_id,t.first_name,t.last_name
ORDER BY active_assignments DESC;

-- R9: Attendance by day of week.
SELECT DAYNAME(check_in) AS weekday,COUNT(*) AS visits
FROM attendance
GROUP BY DAYOFWEEK(check_in),DAYNAME(check_in)
ORDER BY DAYOFWEEK(check_in);

-- R10: Member lifetime paid value.
SELECT m.member_id,CONCAT(m.first_name,' ',m.last_name) AS member_name,
       COALESCE(SUM(CASE WHEN p.payment_status='Paid' THEN p.amount ELSE 0 END),0) AS lifetime_value
FROM members m
LEFT JOIN memberships ms ON ms.member_id=m.member_id
LEFT JOIN payments p ON p.membership_id=ms.membership_id
GROUP BY m.member_id,m.first_name,m.last_name
ORDER BY lifetime_value DESC;

-- ============================================================
-- 15. NORMALIZATION / DESIGN NOTES
-- ============================================================
-- 1NF: Atomic columns; no repeating groups (workout_details stores
--      one exercise assignment per row).
-- 2NF: Non-key attributes depend on the whole key. Junction/detail
--      records have their own PK and relationships.
-- 3NF: Plan details live in membership_plans, not repeated in
--      memberships; trainer details live in trainers, not assignments.
--
-- Relationships:
-- members 1---M memberships; membership_plans 1---M memberships
-- memberships 1---M payments
-- members 1---M attendance
-- trainers M---N members through trainer_assignments
-- members 1---M workout_plans; workout_plans M---N exercises
--       through workout_details
-- members 1---M diet_plans
-- trainers 1---M fitness_classes; members M---N classes
--       through class_bookings
--
-- Production considerations:
-- * Use a dedicated least-privilege database account; do not use root
--   in an application.
-- * Store password hashes in a separate authentication design; never
--   store plaintext passwords.
-- * Payment card details must be handled by a PCI-compliant provider;
--   store provider tokens/references, not card numbers or CVVs.
-- * Validate business rules in application logic and transactions.
-- * Schedule backups and test restoration.
-- * Review indexes using EXPLAIN; avoid indexing every column.
-- ============================================================

-- FINAL CHECKS
SHOW TABLES;
SELECT 'Gym database created successfully' AS setup_status;
