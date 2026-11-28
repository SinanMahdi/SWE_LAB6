<?php

declare(strict_types=1);

namespace HealthFinder\Tests\Support;

use DateTimeImmutable;
use HealthFinder\Shared\Clock;

/** Test double for time: "now" is whatever the test says it is. */
final class FixedClock implements Clock
{
    private DateTimeImmutable $now;

    public function __construct(string $now)
    {
        $this->now = new DateTimeImmutable($now);
    }

    public function now(): DateTimeImmutable
    {
        return $this->now;
    }

    public function advance(string $modifier): void
    {
        $this->now = $this->now->modify($modifier);
    }
}
