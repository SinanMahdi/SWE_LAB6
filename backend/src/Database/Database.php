<?php

declare(strict_types=1);

namespace HealthFinder\Database;

use LogicException;
use PDO;

/**
 * Singleton: one shared PDO connection for the whole request, reachable
 * from anywhere with Database::getInstance()->connection().
 */
final class Database
{
    private static ?self $instance = null;

    private function __construct(private readonly PDO $pdo)
    {
    }

    /** @param array{dsn: string, user: string, password: string}|null $config needed on the first call only */
    public static function getInstance(?array $config = null): self
    {
        if (self::$instance === null) {
            if ($config === null) {
                throw new LogicException('Database::getInstance() needs the config on first use.');
            }
            self::$instance = new self(ConnectionFactory::create($config));
        }

        return self::$instance;
    }

    public function connection(): PDO
    {
        return $this->pdo;
    }
}
