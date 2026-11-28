<?php

declare(strict_types=1);

namespace HealthFinder\Auth;

use PDO;

final class PdoUserRepository implements UserRepository
{
    public function __construct(private readonly PDO $pdo)
    {
    }

    public function findByPhone(string $phone): ?User
    {
        return $this->one('SELECT * FROM users WHERE phone = ?', [$phone]);
    }

    public function findById(int $id): ?User
    {
        return $this->one('SELECT * FROM users WHERE id = ?', [$id]);
    }

    public function create(string $name, string $phone, string $passwordHash): User
    {
        $this->pdo->prepare('INSERT INTO users (name, phone, password_hash) VALUES (?, ?, ?)')
            ->execute([$name, $phone, $passwordHash]);

        return new User((int) $this->pdo->lastInsertId(), $name, $phone, $passwordHash);
    }

    /** @param list<mixed> $params */
    private function one(string $sql, array $params): ?User
    {
        $stmt = $this->pdo->prepare($sql);
        $stmt->execute($params);
        $row = $stmt->fetch();

        return $row === false ? null : new User((int) $row['id'], $row['name'], $row['phone'], $row['password_hash']);
    }
}
