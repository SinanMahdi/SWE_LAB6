<?php

declare(strict_types=1);

namespace HealthFinder\Shared;

use DomainException;

/** A valid request that the business rules do not allow (HTTP 409). */
final class BusinessRuleException extends DomainException
{
    public function __construct(public readonly string $rule, string $message)
    {
        parent::__construct($message);
    }
}
