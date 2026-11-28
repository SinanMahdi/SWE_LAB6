<?php

declare(strict_types=1);

namespace HealthFinder\Database;

use PDO;

/**
 * Creates the PDO connection once, in the composition root, and hands it
 * to repositories through their constructors (no global/static access).
 */
final class ConnectionFactory
{
    /** @param array{dsn: string, user: string, password: string} $config */
    public static function create(array $config): PDO
    {
        return new PDO($config['dsn'], $config['user'], $config['password'], [
            PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
            PDO::ATTR_EMULATE_PREPARES => false,
            PDO::ATTR_STRINGIFY_FETCHES => false,
        ]);
    }
}
