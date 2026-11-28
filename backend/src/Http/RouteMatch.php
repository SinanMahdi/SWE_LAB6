<?php

declare(strict_types=1);

namespace HealthFinder\Http;

use Closure;

final class RouteMatch
{
    /** @param array<string, string> $params */
    public function __construct(
        public readonly Closure $handler,
        public readonly array $params,
        public readonly bool $requiresAuth,
    ) {
    }
}
