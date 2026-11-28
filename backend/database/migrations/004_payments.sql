-- Module 5: payments for appointment serials
CREATE TABLE payments (
    id              INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    appointment_id  INT UNSIGNED NOT NULL,
    method          VARCHAR(20)   NOT NULL,
    amount          DECIMAL(10,2) NOT NULL COMMENT 'taka',
    status          ENUM('paid', 'pending', 'declined') NOT NULL,
    transaction_ref VARCHAR(64)   NULL,
    fee_policy      VARCHAR(20)   NOT NULL,
    created_at      DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_payments_appointment (appointment_id),
    CONSTRAINT fk_payment_appointment FOREIGN KEY (appointment_id) REFERENCES appointments (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
