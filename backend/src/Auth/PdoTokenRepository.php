<?php

declare(strict_types=1);

namespace HealthFinder\Auth;

use DateTimeImmutable;
use PDO;

final class PdoTokenRepository implements TokenRepository
{
    public function __construct(private readonly PDO $pdo)
    {
    }

    public function store(string $tokenHash, int $userId, DateTimeImmutable $expiresAt): void
    {
        $this->pdo->prepare('INSERT INTO auth_tokens (token_hash, user_id, expires_at) VALUES (?, ?, ?)')
            ->execute([$tokenHash, $userId, $expiresAt->format('Y-m-d H:i:s')]);
    }

    public function userIdFor(string $tokenHash, DateTimeImmutable $now): ?int
    {
        $stmt = $this->pdo->prepare('SELECT user_id FROM auth_tokens WHERE token_hash = ? AND expires_at > ?');
        $stmt->execute([$tokenHash, $now->format('Y-m-d H:i:s')]);
        $id = $stmt->fetchColumn();

        return $id === false ? null : (int) $id;
    }

    public function delete(string $tokenHash): void
    {
        $this->pdo->prepare('DELETE FROM auth_tokens WHERE token_hash = ?')->execute([$tokenHash]);
    }
}
