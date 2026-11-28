<?php

declare(strict_types=1);

namespace HealthFinder\Shared;

use InvalidArgumentException;

/** Input that breaks a field rule (HTTP 422). */
final class ValidationException extends InvalidArgumentException
{
    /** @param array<string, string> $errors field => message */
    public function __construct(private readonly array $errors, string $message = 'Some fields are invalid.')
    {
        parent::__construct($message);
    }

    /** @return array<string, string> */
    public function errors(): array
    {
        return $this->errors;
    }
}
