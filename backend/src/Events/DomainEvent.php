<?php

declare(strict_types=1);

namespace HealthFinder\Events;

/** Something that happened in the domain, e.g. "appointment.booked". */
interface DomainEvent
{
    public function name(): string;
}
