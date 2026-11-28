<?php

declare(strict_types=1);

namespace HealthFinder\Payments;

use HealthFinder\Appointments\Appointment;
use HealthFinder\Events\DomainEvent;

final class PaymentCompleted implements DomainEvent
{
    public function __construct(
        public readonly Appointment $appointment,
        public readonly Payment $payment,
    ) {
    }

    public function name(): string
    {
        return 'payment.completed';
    }
}
