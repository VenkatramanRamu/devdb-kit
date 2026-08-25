-- Demo schema: a small learning platform (schools, users, courses, enrolments).
-- It exists to give the toolkit something to load and seed. Replace it with a
-- real dump from ./scripts/export.sh when you point this at your own project.

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS enrolments;
DROP TABLE IF EXISTS courses;
DROP TABLE IF EXISTS users;
DROP TABLE IF EXISTS schools;
SET FOREIGN_KEY_CHECKS = 1;

CREATE TABLE schools (
  id           INT UNSIGNED  NOT NULL AUTO_INCREMENT,
  name         VARCHAR(120)  NOT NULL,
  city         VARCHAR(80)   DEFAULT NULL,
  country_code CHAR(2)       NOT NULL DEFAULT 'GB',
  created_at   DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE users (
  id            INT UNSIGNED NOT NULL AUTO_INCREMENT,
  school_id     INT UNSIGNED NOT NULL,
  role          ENUM('admin','teacher','student') NOT NULL,
  full_name     VARCHAR(120) NOT NULL,
  email         VARCHAR(160) NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  created_at    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_users_email (email),
  KEY idx_users_school (school_id),
  CONSTRAINT fk_users_school FOREIGN KEY (school_id) REFERENCES schools (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE courses (
  id         INT UNSIGNED NOT NULL AUTO_INCREMENT,
  school_id  INT UNSIGNED NOT NULL,
  teacher_id INT UNSIGNED NOT NULL,
  title      VARCHAR(160) NOT NULL,
  subject    VARCHAR(80)  NOT NULL,
  created_at DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_courses_school (school_id),
  KEY idx_courses_teacher (teacher_id),
  CONSTRAINT fk_courses_school  FOREIGN KEY (school_id)  REFERENCES schools (id),
  CONSTRAINT fk_courses_teacher FOREIGN KEY (teacher_id) REFERENCES users (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE enrolments (
  id          INT UNSIGNED NOT NULL AUTO_INCREMENT,
  course_id   INT UNSIGNED NOT NULL,
  student_id  INT UNSIGNED NOT NULL,
  status      ENUM('active','completed','withdrawn') NOT NULL DEFAULT 'active',
  enrolled_at DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_enrolment (course_id, student_id),
  KEY idx_enrolment_student (student_id),
  CONSTRAINT fk_enrol_course  FOREIGN KEY (course_id)  REFERENCES courses (id),
  CONSTRAINT fk_enrol_student FOREIGN KEY (student_id) REFERENCES users (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
