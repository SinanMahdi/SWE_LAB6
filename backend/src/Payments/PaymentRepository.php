<?php

declare(strict_types=1);

namespace HealthFinder\Payments;

interface PaymentRepository
{
    public function record(int $appointmentId, string $method, int $amountPoisha, string $status, ?string $reference, string $policy): Payment;

    /** Did the patient have a paid/confirmed visit with this doctor between two dates (Y-m-d, inclusive)? */
    public function hasPaidVisit(int $patientId, string $doctorId, string $from, string $to): bool;
}
