-- Module 2 and 3: doctor and hospital directory
CREATE TABLE doctors (
    id               VARCHAR(10)  NOT NULL PRIMARY KEY,
    name             VARCHAR(120) NOT NULL,
    division         VARCHAR(40)  NOT NULL,
    district         VARCHAR(40)  NOT NULL,
    speciality       VARCHAR(60)  NOT NULL,
    contact          VARCHAR(20)  NOT NULL,
    degrees          VARCHAR(160) NOT NULL,
    chamber_details  TEXT         NOT NULL,
    consultation_fee INT UNSIGNED NOT NULL COMMENT 'whole taka',
    daily_capacity   SMALLINT UNSIGNED NOT NULL DEFAULT 20,
    INDEX idx_doctors_location (division, district),
    INDEX idx_doctors_speciality (speciality)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- weekday follows ISO-8601 (1 = Monday ... 7 = Sunday), same as PHP date('N')
CREATE TABLE doctor_schedules (
    doctor_id  VARCHAR(10) NOT NULL,
    weekday    TINYINT UNSIGNED NOT NULL,
    start_time TIME NOT NULL,
    end_time   TIME NOT NULL,
    PRIMARY KEY (doctor_id, weekday),
    CONSTRAINT fk_schedule_doctor FOREIGN KEY (doctor_id) REFERENCES doctors (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE hospitals (
    id       VARCHAR(10)  NOT NULL PRIMARY KEY,
    name     VARCHAR(160) NOT NULL,
    division VARCHAR(40)  NOT NULL,
    district VARCHAR(40)  NOT NULL,
    address  VARCHAR(255) NOT NULL,
    contact  VARCHAR(40)  NOT NULL,
    email    VARCHAR(120) NULL,
    website  VARCHAR(255) NULL,
    INDEX idx_hospitals_location (division, district)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
