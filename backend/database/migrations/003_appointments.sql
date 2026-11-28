-- Module 4: serial-based appointments
CREATE TABLE appointments (
    id               INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    patient_id       INT UNSIGNED NOT NULL,
    doctor_id        VARCHAR(10)  NOT NULL,
    appointment_date DATE         NOT NULL,
    serial           SMALLINT UNSIGNED NOT NULL,
    status           ENUM('booked', 'confirmed', 'cancelled') NOT NULL DEFAULT 'booked',
    fee              INT UNSIGNED NOT NULL COMMENT 'whole taka, copied from the doctor at booking time',
    created_at       DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at       DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    -- two patients can never receive the same serial, even if they book at the same moment
    UNIQUE KEY uq_doctor_day_serial (doctor_id, appointment_date, serial),
    INDEX idx_appointments_patient (patient_id, appointment_date),
    CONSTRAINT fk_appointment_patient FOREIGN KEY (patient_id) REFERENCES users (id) ON DELETE CASCADE,
    CONSTRAINT fk_appointment_doctor FOREIGN KEY (doctor_id) REFERENCES doctors (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
