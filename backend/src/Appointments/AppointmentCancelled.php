<?php

declare(strict_types=1);

namespace HealthFinder\Appointments;

use HealthFinder\Events\DomainEvent;

final class AppointmentCancelled implements DomainEvent
{
    public function __construct(public readonly Appointment $appointment)
    {
    }

    public function name(): string
    {
        return 'appointment.cancelled';
    }
}
