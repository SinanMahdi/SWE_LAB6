<?php

declare(strict_types=1);

namespace HealthFinder\Shared;

use DateTimeImmutable;

/** Source of "now". Injected so rules that depend on time can be tested. */
interface Clock
{
    public function now(): DateTimeImmutable;
}
