<?php

declare(strict_types=1);

namespace HealthFinder\Auth;

use DateTimeImmutable;

/** Stores SHA-256 hashes of session tokens, never the tokens themselves. */
interface TokenRepository
{
    public function store(string $tokenHash, int $userId, DateTimeImmutable $expiresAt): void;

    public function userIdFor(string $tokenHash, DateTimeImmutable $now): ?int;

    public function delete(string $tokenHash): void;
}
