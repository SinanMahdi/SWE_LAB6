<?php

declare(strict_types=1);

namespace HealthFinder\Payments;

use PDO;

final class PdoPaymentRepository implements PaymentRepository
{
    public function __construct(private readonly PDO $pdo)
    {
    }

    public function record(int $appointmentId, string $method, int $amountPoisha, string $status, ?string $reference, string $policy): Payment
    {
        $this->pdo->prepare(
            'INSERT INTO payments (appointment_id, method, amount_poisha, status, transaction_ref, fee_policy) VALUES (?, ?, ?, ?, ?, ?)'
        )->execute([$appointmentId, $method, $amountPoisha, $status, $reference, $policy]);

        return new Payment((int) $this->pdo->lastInsertId(), $appointmentId, $method, $amountPoisha, $status, $reference, $policy);
    }

    public function hasPaidVisit(int $patientId, string $doctorId, string $from, string $to): bool
    {
        $stmt = $this->pdo->prepare(
            "SELECT 1 FROM payments p JOIN appointments a ON a.id = p.appointment_id
             WHERE a.patient_id = ? AND a.doctor_id = ? AND a.appointment_date BETWEEN ? AND ?
               AND a.status = 'confirmed' AND p.status = 'paid'
             LIMIT 1"
        );
        $stmt->execute([$patientId, $doctorId, $from, $to]);

        return $stmt->fetchColumn() !== false;
    }
}
