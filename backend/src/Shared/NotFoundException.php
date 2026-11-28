<?php

declare(strict_types=1);

namespace HealthFinder\Shared;

use RuntimeException;

/** A requested record does not exist (HTTP 404). */
final class NotFoundException extends RuntimeException
{
}
