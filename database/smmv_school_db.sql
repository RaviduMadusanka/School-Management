-- ============================================================================
-- Subharathi Mahamathya Maha Vidyalaya (SMMV) - Student Management System
-- MySQL 8.x Schema + Default Seed Data
-- Sections: O/L (Grades 6-11) & A/L (Grades 12-13)
-- Note: You can also import this file into MySQL Workbench via:
--       File -> Import -> Reverse Engineer MySQL Create Script...
-- ============================================================================

CREATE DATABASE IF NOT EXISTS `smmv_school_db`
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE `smmv_school_db`;

SET FOREIGN_KEY_CHECKS = 0;

-- ============================================================================
-- 1. USERS & LOOKUPS
-- ============================================================================

CREATE TABLE IF NOT EXISTS `user_type` (
  `user_type_id` INT AUTO_INCREMENT PRIMARY KEY,
  `type` VARCHAR(45) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `status` (
  `status_id` INT AUTO_INCREMENT PRIMARY KEY,
  `status` VARCHAR(30) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `gender` (
  `gender_id` INT AUTO_INCREMENT PRIMARY KEY,
  `name` VARCHAR(20) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `medium` (
  `medium_id` INT AUTO_INCREMENT PRIMARY KEY,
  `medium_name` VARCHAR(30) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `admin` (
  `admin_id` INT AUTO_INCREMENT PRIMARY KEY,
  `user_name` VARCHAR(100) NOT NULL,
  `email` VARCHAR(120) NOT NULL UNIQUE,
  `password_hash` VARCHAR(255) NOT NULL,
  `mobile` VARCHAR(15) NOT NULL,
  `user_type_id` INT NOT NULL,
  `status_id` INT NOT NULL,
  `gender_id` INT NOT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT `fk_admin_user_type` FOREIGN KEY (`user_type_id`) REFERENCES `user_type`(`user_type_id`),
  CONSTRAINT `fk_admin_status` FOREIGN KEY (`status_id`) REFERENCES `status`(`status_id`),
  CONSTRAINT `fk_admin_gender` FOREIGN KEY (`gender_id`) REFERENCES `gender`(`gender_id`)
) ENGINE=InnoDB;

-- ============================================================================
-- 2. ACADEMIC STRUCTURE (O/L & A/L)
-- ============================================================================

CREATE TABLE IF NOT EXISTS `section` (
  `section_id` INT AUTO_INCREMENT PRIMARY KEY,
  `section_name` VARCHAR(20) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `al_stream` (
  `stream_id` INT AUTO_INCREMENT PRIMARY KEY,
  `stream_name` VARCHAR(60) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `academic_year` (
  `academic_year_id` INT AUTO_INCREMENT PRIMARY KEY,
  `year_value` INT NOT NULL UNIQUE,
  `is_current` TINYINT(1) NOT NULL DEFAULT 0
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `grade` (
  `grade_id` INT AUTO_INCREMENT PRIMARY KEY,
  `grade_name` VARCHAR(30) NOT NULL,
  `grade_number` INT NOT NULL UNIQUE,
  `section_id` INT NOT NULL,
  CONSTRAINT `fk_grade_section` FOREIGN KEY (`section_id`) REFERENCES `section`(`section_id`)
) ENGINE=InnoDB;

-- ============================================================================
-- 3. TEACHERS, CLASSES, SUBJECTS & TIMETABLE
-- ============================================================================

CREATE TABLE IF NOT EXISTS `teacher` (
  `teacher_id` INT AUTO_INCREMENT PRIMARY KEY,
  `teacher_code` VARCHAR(20) NOT NULL UNIQUE,
  `nic` VARCHAR(15) NOT NULL UNIQUE,
  `full_name` VARCHAR(150) NOT NULL,
  `name_with_initials` VARCHAR(100) NOT NULL,
  `email` VARCHAR(120) NULL,
  `mobile` VARCHAR(15) NOT NULL,
  `address` TEXT NULL,
  `dob` DATE NULL,
  `joined_date` DATE NULL,
  `gender_id` INT NOT NULL,
  `status_id` INT NOT NULL,
  CONSTRAINT `fk_teacher_gender` FOREIGN KEY (`gender_id`) REFERENCES `gender`(`gender_id`),
  CONSTRAINT `fk_teacher_status` FOREIGN KEY (`status_id`) REFERENCES `status`(`status_id`)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `classroom` (
  `class_id` INT AUTO_INCREMENT PRIMARY KEY,
  `class_name` VARCHAR(45) NOT NULL,
  `grade_id` INT NOT NULL,
  `academic_year_id` INT NOT NULL,
  `stream_id` INT NULL,
  `medium_id` INT NOT NULL,
  `class_teacher_id` INT NULL,
  UNIQUE KEY `uq_classroom_year_name` (`academic_year_id`, `grade_id`, `class_name`),
  CONSTRAINT `fk_classroom_grade` FOREIGN KEY (`grade_id`) REFERENCES `grade`(`grade_id`),
  CONSTRAINT `fk_classroom_year` FOREIGN KEY (`academic_year_id`) REFERENCES `academic_year`(`academic_year_id`),
  CONSTRAINT `fk_classroom_stream` FOREIGN KEY (`stream_id`) REFERENCES `al_stream`(`stream_id`),
  CONSTRAINT `fk_classroom_medium` FOREIGN KEY (`medium_id`) REFERENCES `medium`(`medium_id`),
  CONSTRAINT `fk_classroom_teacher` FOREIGN KEY (`class_teacher_id`) REFERENCES `teacher`(`teacher_id`)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `subject` (
  `subject_id` INT AUTO_INCREMENT PRIMARY KEY,
  `subject_code` VARCHAR(20) NOT NULL UNIQUE,
  `subject_name` VARCHAR(100) NOT NULL,
  `section_id` INT NOT NULL,
  `subject_category` ENUM('CORE','BASKET_1','BASKET_2','BASKET_3','AL_MAIN','AL_COMMON') NOT NULL,
  `stream_id` INT NULL,
  CONSTRAINT `fk_subject_section` FOREIGN KEY (`section_id`) REFERENCES `section`(`section_id`),
  CONSTRAINT `fk_subject_stream` FOREIGN KEY (`stream_id`) REFERENCES `al_stream`(`stream_id`)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `class_subject_teacher` (
  `cst_id` INT AUTO_INCREMENT PRIMARY KEY,
  `class_id` INT NOT NULL,
  `subject_id` INT NOT NULL,
  `teacher_id` INT NOT NULL,
  UNIQUE KEY `uq_class_subject` (`class_id`, `subject_id`),
  CONSTRAINT `fk_cst_class` FOREIGN KEY (`class_id`) REFERENCES `classroom`(`class_id`) ON DELETE CASCADE,
  CONSTRAINT `fk_cst_subject` FOREIGN KEY (`subject_id`) REFERENCES `subject`(`subject_id`),
  CONSTRAINT `fk_cst_teacher` FOREIGN KEY (`teacher_id`) REFERENCES `teacher`(`teacher_id`)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `timetable_period` (
  `period_id` INT AUTO_INCREMENT PRIMARY KEY,
  `period_number` INT NOT NULL UNIQUE,
  `start_time` TIME NOT NULL,
  `end_time` TIME NOT NULL
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `timetable` (
  `timetable_id` INT AUTO_INCREMENT PRIMARY KEY,
  `class_id` INT NOT NULL,
  `academic_year_id` INT NOT NULL,
  `day_of_week` ENUM('MONDAY','TUESDAY','WEDNESDAY','THURSDAY','FRIDAY') NOT NULL,
  `period_id` INT NOT NULL,
  `subject_id` INT NOT NULL,
  `teacher_id` INT NOT NULL,
  UNIQUE KEY `uq_timetable_class_slot` (`class_id`, `day_of_week`, `period_id`),
  UNIQUE KEY `uq_timetable_teacher_clash` (`academic_year_id`, `teacher_id`, `day_of_week`, `period_id`),
  CONSTRAINT `fk_tt_class` FOREIGN KEY (`class_id`) REFERENCES `classroom`(`class_id`) ON DELETE CASCADE,
  CONSTRAINT `fk_tt_year` FOREIGN KEY (`academic_year_id`) REFERENCES `academic_year`(`academic_year_id`),
  CONSTRAINT `fk_tt_period` FOREIGN KEY (`period_id`) REFERENCES `timetable_period`(`period_id`),
  CONSTRAINT `fk_tt_subject` FOREIGN KEY (`subject_id`) REFERENCES `subject`(`subject_id`),
  CONSTRAINT `fk_tt_teacher` FOREIGN KEY (`teacher_id`) REFERENCES `teacher`(`teacher_id`)
) ENGINE=InnoDB;

-- ============================================================================
-- 4. STUDENTS, GUARDIANS & YEARLY ENROLLMENT / PROMOTION
-- ============================================================================

CREATE TABLE IF NOT EXISTS `house` (
  `house_id` INT AUTO_INCREMENT PRIMARY KEY,
  `house_name` VARCHAR(50) NOT NULL UNIQUE,
  `house_color` VARCHAR(30) NULL
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `student` (
  `student_id` INT AUTO_INCREMENT PRIMARY KEY,
  `admission_no` VARCHAR(30) NOT NULL UNIQUE,
  `full_name` VARCHAR(160) NOT NULL,
  `name_with_initials` VARCHAR(100) NOT NULL,
  `dob` DATE NOT NULL,
  `nic` VARCHAR(15) NULL,
  `address` TEXT NOT NULL,
  `admission_date` DATE NOT NULL,
  `photo_path` VARCHAR(255) NULL,
  `gender_id` INT NOT NULL,
  `medium_id` INT NOT NULL,
  `house_id` INT NULL,
  `status_id` INT NOT NULL,
  CONSTRAINT `fk_student_gender` FOREIGN KEY (`gender_id`) REFERENCES `gender`(`gender_id`),
  CONSTRAINT `fk_student_medium` FOREIGN KEY (`medium_id`) REFERENCES `medium`(`medium_id`),
  CONSTRAINT `fk_student_house` FOREIGN KEY (`house_id`) REFERENCES `house`(`house_id`),
  CONSTRAINT `fk_student_status` FOREIGN KEY (`status_id`) REFERENCES `status`(`status_id`)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `guardian` (
  `guardian_id` INT AUTO_INCREMENT PRIMARY KEY,
  `student_id` INT NOT NULL,
  `relationship` ENUM('FATHER','MOTHER','GUARDIAN') NOT NULL,
  `full_name` VARCHAR(150) NOT NULL,
  `nic` VARCHAR(15) NULL,
  `mobile` VARCHAR(15) NOT NULL,
  `landline` VARCHAR(15) NULL,
  `occupation` VARCHAR(100) NULL,
  CONSTRAINT `fk_guardian_student` FOREIGN KEY (`student_id`) REFERENCES `student`(`student_id`) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `student_enrollment` (
  `enrollment_id` INT AUTO_INCREMENT PRIMARY KEY,
  `student_id` INT NOT NULL,
  `class_id` INT NOT NULL,
  `academic_year_id` INT NOT NULL,
  `class_roll_no` INT NULL,
  `promotion_status` ENUM('ACTIVE','PROMOTED','REPEATED','GRADUATED','TRANSFERRED') NOT NULL DEFAULT 'ACTIVE',
  UNIQUE KEY `uq_student_year` (`student_id`, `academic_year_id`),
  CONSTRAINT `fk_enroll_student` FOREIGN KEY (`student_id`) REFERENCES `student`(`student_id`) ON DELETE CASCADE,
  CONSTRAINT `fk_enroll_class` FOREIGN KEY (`class_id`) REFERENCES `classroom`(`class_id`),
  CONSTRAINT `fk_enroll_year` FOREIGN KEY (`academic_year_id`) REFERENCES `academic_year`(`academic_year_id`)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `student_subject` (
  `student_subject_id` INT AUTO_INCREMENT PRIMARY KEY,
  `enrollment_id` INT NOT NULL,
  `subject_id` INT NOT NULL,
  UNIQUE KEY `uq_enrollment_subject` (`enrollment_id`, `subject_id`),
  CONSTRAINT `fk_stusub_enrollment` FOREIGN KEY (`enrollment_id`) REFERENCES `student_enrollment`(`enrollment_id`) ON DELETE CASCADE,
  CONSTRAINT `fk_stusub_subject` FOREIGN KEY (`subject_id`) REFERENCES `subject`(`subject_id`)
) ENGINE=InnoDB;

-- ============================================================================
-- 5. TERM TESTS, MARKS & PARENT REPORT CARDS
-- ============================================================================

CREATE TABLE IF NOT EXISTS `term` (
  `term_id` INT AUTO_INCREMENT PRIMARY KEY,
  `term_name` VARCHAR(30) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `term_exam` (
  `exam_id` INT AUTO_INCREMENT PRIMARY KEY,
  `academic_year_id` INT NOT NULL,
  `term_id` INT NOT NULL,
  `grade_id` INT NOT NULL,
  `exam_title` VARCHAR(120) NOT NULL,
  `start_date` DATE NULL,
  `end_date` DATE NULL,
  UNIQUE KEY `uq_year_term_grade` (`academic_year_id`, `term_id`, `grade_id`),
  CONSTRAINT `fk_exam_year` FOREIGN KEY (`academic_year_id`) REFERENCES `academic_year`(`academic_year_id`),
  CONSTRAINT `fk_exam_term` FOREIGN KEY (`term_id`) REFERENCES `term`(`term_id`),
  CONSTRAINT `fk_exam_grade` FOREIGN KEY (`grade_id`) REFERENCES `grade`(`grade_id`)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `exam_mark` (
  `mark_id` INT AUTO_INCREMENT PRIMARY KEY,
  `exam_id` INT NOT NULL,
  `enrollment_id` INT NOT NULL,
  `subject_id` INT NOT NULL,
  `marks` DECIMAL(5,2) NULL,
  `is_absent` TINYINT(1) NOT NULL DEFAULT 0,
  `grade_letter` VARCHAR(5) NULL,
  UNIQUE KEY `uq_exam_student_subject` (`exam_id`, `enrollment_id`, `subject_id`),
  CONSTRAINT `fk_mark_exam` FOREIGN KEY (`exam_id`) REFERENCES `term_exam`(`exam_id`) ON DELETE CASCADE,
  CONSTRAINT `fk_mark_enrollment` FOREIGN KEY (`enrollment_id`) REFERENCES `student_enrollment`(`enrollment_id`) ON DELETE CASCADE,
  CONSTRAINT `fk_mark_subject` FOREIGN KEY (`subject_id`) REFERENCES `subject`(`subject_id`)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `term_report_summary` (
  `report_id` INT AUTO_INCREMENT PRIMARY KEY,
  `exam_id` INT NOT NULL,
  `enrollment_id` INT NOT NULL,
  `total_marks` DECIMAL(7,2) NOT NULL DEFAULT 0.00,
  `average_marks` DECIMAL(5,2) NOT NULL DEFAULT 0.00,
  `class_rank` INT NULL,
  `class_total_students` INT NULL,
  `section_rank` INT NULL,
  `section_total_students` INT NULL,
  `teacher_remarks` TEXT NULL,
  `principal_remarks` TEXT NULL,
  UNIQUE KEY `uq_report_exam_enrollment` (`exam_id`, `enrollment_id`),
  CONSTRAINT `fk_report_exam` FOREIGN KEY (`exam_id`) REFERENCES `term_exam`(`exam_id`) ON DELETE CASCADE,
  CONSTRAINT `fk_report_enrollment` FOREIGN KEY (`enrollment_id`) REFERENCES `student_enrollment`(`enrollment_id`) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ============================================================================
-- 6. HOUSES, ACTIVITIES, PREFECTS, DISCIPLINE, NATIONAL EXAMS, FEES & CERTS
-- ============================================================================

CREATE TABLE IF NOT EXISTS `activity` (
  `activity_id` INT AUTO_INCREMENT PRIMARY KEY,
  `activity_name` VARCHAR(100) NOT NULL UNIQUE,
  `activity_type` ENUM('SPORT','CLUB','SOCIETY') NOT NULL,
  `teacher_in_charge_id` INT NULL,
  CONSTRAINT `fk_activity_teacher` FOREIGN KEY (`teacher_in_charge_id`) REFERENCES `teacher`(`teacher_id`)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `student_activity` (
  `student_activity_id` INT AUTO_INCREMENT PRIMARY KEY,
  `student_id` INT NOT NULL,
  `activity_id` INT NOT NULL,
  `academic_year_id` INT NOT NULL,
  `role_or_achievement` VARCHAR(150) NULL,
  CONSTRAINT `fk_sa_student` FOREIGN KEY (`student_id`) REFERENCES `student`(`student_id`) ON DELETE CASCADE,
  CONSTRAINT `fk_sa_activity` FOREIGN KEY (`activity_id`) REFERENCES `activity`(`activity_id`),
  CONSTRAINT `fk_sa_year` FOREIGN KEY (`academic_year_id`) REFERENCES `academic_year`(`academic_year_id`)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `prefect_record` (
  `prefect_id` INT AUTO_INCREMENT PRIMARY KEY,
  `student_id` INT NOT NULL,
  `academic_year_id` INT NOT NULL,
  `position` VARCHAR(80) NOT NULL,
  `appointed_date` DATE NULL,
  `status` ENUM('ACTIVE','COMPLETED','REVOKED') NOT NULL DEFAULT 'ACTIVE',
  CONSTRAINT `fk_prefect_student` FOREIGN KEY (`student_id`) REFERENCES `student`(`student_id`) ON DELETE CASCADE,
  CONSTRAINT `fk_prefect_year` FOREIGN KEY (`academic_year_id`) REFERENCES `academic_year`(`academic_year_id`)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `discipline_record` (
  `discipline_id` INT AUTO_INCREMENT PRIMARY KEY,
  `student_id` INT NOT NULL,
  `incident_date` DATE NOT NULL,
  `record_type` ENUM('MERIT','DEMERIT','WARNING','SUSPENSION') NOT NULL,
  `description` TEXT NOT NULL,
  `action_taken` TEXT NULL,
  `recorded_by_admin_id` INT NOT NULL,
  CONSTRAINT `fk_disc_student` FOREIGN KEY (`student_id`) REFERENCES `student`(`student_id`) ON DELETE CASCADE,
  CONSTRAINT `fk_disc_admin` FOREIGN KEY (`recorded_by_admin_id`) REFERENCES `admin`(`admin_id`)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `national_exam_attempt` (
  `attempt_id` INT AUTO_INCREMENT PRIMARY KEY,
  `student_id` INT NOT NULL,
  `exam_type` ENUM('OL','AL') NOT NULL,
  `exam_year` INT NOT NULL,
  `index_no` VARCHAR(30) NOT NULL,
  `attempt_no` INT NOT NULL DEFAULT 1,
  `stream_id` INT NULL,
  `z_score` DECIMAL(6,4) NULL,
  `district_rank` INT NULL,
  `island_rank` INT NULL,
  `general_test_marks` INT NULL,
  `overall_result` VARCHAR(60) NULL,
  UNIQUE KEY `uq_national_index` (`exam_type`, `exam_year`, `index_no`),
  CONSTRAINT `fk_ne_student` FOREIGN KEY (`student_id`) REFERENCES `student`(`student_id`) ON DELETE CASCADE,
  CONSTRAINT `fk_ne_stream` FOREIGN KEY (`stream_id`) REFERENCES `al_stream`(`stream_id`)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `national_exam_subject_result` (
  `result_id` INT AUTO_INCREMENT PRIMARY KEY,
  `attempt_id` INT NOT NULL,
  `subject_id` INT NOT NULL,
  `grade` ENUM('A','B','C','S','W','F','AB') NOT NULL,
  UNIQUE KEY `uq_attempt_subject` (`attempt_id`, `subject_id`),
  CONSTRAINT `fk_nesr_attempt` FOREIGN KEY (`attempt_id`) REFERENCES `national_exam_attempt`(`attempt_id`) ON DELETE CASCADE,
  CONSTRAINT `fk_nesr_subject` FOREIGN KEY (`subject_id`) REFERENCES `subject`(`subject_id`)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `fee_type` (
  `fee_type_id` INT AUTO_INCREMENT PRIMARY KEY,
  `fee_name` VARCHAR(80) NOT NULL,
  `default_amount` DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  `academic_year_id` INT NOT NULL,
  UNIQUE KEY `uq_fee_year_name` (`academic_year_id`, `fee_name`),
  CONSTRAINT `fk_feetype_year` FOREIGN KEY (`academic_year_id`) REFERENCES `academic_year`(`academic_year_id`)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `fee_payment` (
  `payment_id` INT AUTO_INCREMENT PRIMARY KEY,
  `student_id` INT NOT NULL,
  `fee_type_id` INT NOT NULL,
  `academic_year_id` INT NOT NULL,
  `receipt_no` VARCHAR(40) NOT NULL UNIQUE,
  `amount_paid` DECIMAL(10,2) NOT NULL,
  `payment_date` DATE NOT NULL,
  `payment_method` ENUM('CASH','BANK_DEPOSIT','ONLINE') NOT NULL DEFAULT 'CASH',
  `remarks` TEXT NULL,
  `received_by_admin_id` INT NOT NULL,
  CONSTRAINT `fk_fp_student` FOREIGN KEY (`student_id`) REFERENCES `student`(`student_id`) ON DELETE CASCADE,
  CONSTRAINT `fk_fp_feetype` FOREIGN KEY (`fee_type_id`) REFERENCES `fee_type`(`fee_type_id`),
  CONSTRAINT `fk_fp_year` FOREIGN KEY (`academic_year_id`) REFERENCES `academic_year`(`academic_year_id`),
  CONSTRAINT `fk_fp_admin` FOREIGN KEY (`received_by_admin_id`) REFERENCES `admin`(`admin_id`)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `certificate_issue` (
  `certificate_id` INT AUTO_INCREMENT PRIMARY KEY,
  `student_id` INT NOT NULL,
  `certificate_type` ENUM('LEAVING','CHARACTER') NOT NULL,
  `issue_date` DATE NOT NULL,
  `reason_for_leaving` TEXT NULL,
  `conduct_remarks` TEXT NULL,
  `issued_by_admin_id` INT NOT NULL,
  CONSTRAINT `fk_cert_student` FOREIGN KEY (`student_id`) REFERENCES `student`(`student_id`) ON DELETE CASCADE,
  CONSTRAINT `fk_cert_admin` FOREIGN KEY (`issued_by_admin_id`) REFERENCES `admin`(`admin_id`)
) ENGINE=InnoDB;

SET FOREIGN_KEY_CHECKS = 1;

-- ============================================================================
-- DEFAULT SRI LANKAN SCHOOL SEED DATA
-- ============================================================================

INSERT IGNORE INTO `user_type` (`type`) VALUES ('PRINCIPAL'), ('VICE_PRINCIPAL'), ('IT_SECTION');
INSERT IGNORE INTO `status` (`status`) VALUES ('ACTIVE'), ('INACTIVE'), ('LEFT'), ('GRADUATED');
INSERT IGNORE INTO `gender` (`name`) VALUES ('Male'), ('Female');
INSERT IGNORE INTO `medium` (`medium_name`) VALUES ('Sinhala'), ('English'), ('Tamil');
INSERT IGNORE INTO `section` (`section_name`) VALUES ('O/L'), ('A/L');
INSERT IGNORE INTO `term` (`term_name`) VALUES ('Term 1'), ('Term 2'), ('Term 3');

INSERT IGNORE INTO `al_stream` (`stream_name`) VALUES
  ('Physical Science (Maths)'),
  ('Biological Science (Bio)'),
  ('Commerce'),
  ('Arts'),
  ('Engineering Technology'),
  ('Bio Systems Technology');

INSERT IGNORE INTO `academic_year` (`year_value`, `is_current`) VALUES (2026, 1);

INSERT IGNORE INTO `grade` (`grade_name`, `grade_number`, `section_id`)
SELECT 'Grade 6', 6, section_id FROM section WHERE section_name = 'O/L'
UNION ALL SELECT 'Grade 7', 7, section_id FROM section WHERE section_name = 'O/L'
UNION ALL SELECT 'Grade 8', 8, section_id FROM section WHERE section_name = 'O/L'
UNION ALL SELECT 'Grade 9', 9, section_id FROM section WHERE section_name = 'O/L'
UNION ALL SELECT 'Grade 10', 10, section_id FROM section WHERE section_name = 'O/L'
UNION ALL SELECT 'Grade 11', 11, section_id FROM section WHERE section_name = 'O/L'
UNION ALL SELECT 'Grade 12', 12, section_id FROM section WHERE section_name = 'A/L'
UNION ALL SELECT 'Grade 13', 13, section_id FROM section WHERE section_name = 'A/L';

INSERT IGNORE INTO `timetable_period` (`period_number`, `start_time`, `end_time`) VALUES
  (1, '07:50:00', '08:30:00'),
  (2, '08:30:00', '09:10:00'),
  (3, '09:10:00', '09:50:00'),
  (4, '09:50:00', '10:30:00'),
  (5, '10:50:00', '11:30:00'),
  (6, '11:30:00', '12:10:00'),
  (7, '12:10:00', '12:50:00'),
  (8, '12:50:00', '13:30:00');

INSERT IGNORE INTO `house` (`house_name`, `house_color`) VALUES
  ('Vijaya', 'Red'),
  ('Gemunu', 'Blue'),
  ('Parakrama', 'Green'),
  ('Tissa', 'Yellow');

-- Default O/L Core Subjects
INSERT IGNORE INTO `subject` (`subject_code`, `subject_name`, `section_id`, `subject_category`)
SELECT code, name, (SELECT section_id FROM section WHERE section_name='O/L'), cat FROM (
  SELECT 'OL-BUD' AS code, 'Buddhism' AS name, 'CORE' AS cat
  UNION ALL SELECT 'OL-SIN', 'Sinhala Language & Literature', 'CORE'
  UNION ALL SELECT 'OL-ENG', 'English Language', 'CORE'
  UNION ALL SELECT 'OL-MAT', 'Mathematics', 'CORE'
  UNION ALL SELECT 'OL-SCI', 'Science', 'CORE'
  UNION ALL SELECT 'OL-HIS', 'History', 'CORE'
  UNION ALL SELECT 'OL-COM', 'Business & Accounting Studies', 'BASKET_1'
  UNION ALL SELECT 'OL-GEO', 'Geography', 'BASKET_1'
  UNION ALL SELECT 'OL-CIV', 'Civic Education', 'BASKET_1'
  UNION ALL SELECT 'OL-ART', 'Art', 'BASKET_2'
  UNION ALL SELECT 'OL-MUS', 'Eastern Music', 'BASKET_2'
  UNION ALL SELECT 'OL-DAN', 'Dancing', 'BASKET_2'
  UNION ALL SELECT 'OL-ICT', 'Information & Communication Technology', 'BASKET_3'
  UNION ALL SELECT 'OL-AGR', 'Agriculture & Food Technology', 'BASKET_3'
  UNION ALL SELECT 'OL-HEA', 'Health & Physical Education', 'BASKET_3'
) AS ol_subs;

-- Default A/L Subjects
INSERT IGNORE INTO `subject` (`subject_code`, `subject_name`, `section_id`, `subject_category`, `stream_id`)
SELECT 'AL-CMAT', 'Combined Mathematics', s.section_id, 'AL_MAIN', st.stream_id FROM section s, al_stream st WHERE s.section_name='A/L' AND st.stream_name='Physical Science (Maths)'
UNION ALL SELECT 'AL-PHY', 'Physics', s.section_id, 'AL_MAIN', st.stream_id FROM section s, al_stream st WHERE s.section_name='A/L' AND st.stream_name='Physical Science (Maths)'
UNION ALL SELECT 'AL-CHE', 'Chemistry', s.section_id, 'AL_MAIN', st.stream_id FROM section s, al_stream st WHERE s.section_name='A/L' AND st.stream_name='Biological Science (Bio)'
UNION ALL SELECT 'AL-BIO', 'Biology', s.section_id, 'AL_MAIN', st.stream_id FROM section s, al_stream st WHERE s.section_name='A/L' AND st.stream_name='Biological Science (Bio)'
UNION ALL SELECT 'AL-ACC', 'Accounting', s.section_id, 'AL_MAIN', st.stream_id FROM section s, al_stream st WHERE s.section_name='A/L' AND st.stream_name='Commerce'
UNION ALL SELECT 'AL-BST', 'Business Studies', s.section_id, 'AL_MAIN', st.stream_id FROM section s, al_stream st WHERE s.section_name='A/L' AND st.stream_name='Commerce'
UNION ALL SELECT 'AL-ECO', 'Economics', s.section_id, 'AL_MAIN', st.stream_id FROM section s, al_stream st WHERE s.section_name='A/L' AND st.stream_name='Commerce'
UNION ALL SELECT 'AL-ICT', 'Information & Communication Technology', s.section_id, 'AL_MAIN', NULL FROM section s WHERE s.section_name='A/L'
UNION ALL SELECT 'AL-ENG', 'General English', s.section_id, 'AL_COMMON', NULL FROM section s WHERE s.section_name='A/L'
UNION ALL SELECT 'AL-GIT', 'General Information Technology (GIT)', s.section_id, 'AL_COMMON', NULL FROM section s WHERE s.section_name='A/L';

-- Default Annual Fees for 2026
INSERT IGNORE INTO `fee_type` (`fee_name`, `default_amount`, `academic_year_id`)
SELECT 'Facility Fee', 1000.00, academic_year_id FROM academic_year WHERE year_value = 2026
UNION ALL SELECT 'SDS Fee', 1500.00, academic_year_id FROM academic_year WHERE year_value = 2026;
