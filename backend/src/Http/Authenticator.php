<?php

declare(strict_types=1);

namespace HealthFinder\Http;

/**
 * Resolves a bearer token to a user id. The Kernel depends on this
 * interface only, so the auth module can change without touching HTTP code.
 */
interface Authenticator
{
    public function userIdForToken(string $token): ?int;
}
