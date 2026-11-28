<?php

declare(strict_types=1);

namespace HealthFinder\Tests\Integration;

use HealthFinder\Database\ConnectionFactory;
use HealthFinder\Database\Migrator;
use PDO;
use PHPUnit\Framework\TestCase;

/**
 * Base class for tests that need a real MySQL/MariaDB database.
 * Set TEST_DB_DSN, TEST_DB_USER and TEST_DB_PASSWORD (CI does this);
 * without them the integration tests are skipped, not failed.
 */
abstract class DatabaseTestCase extends TestCase
{
    protected static ?PDO $pdo = null;

    public static function setUpBeforeClass(): void
    {
        $dsn = getenv('TEST_DB_DSN');
        if ($dsn === false || $dsn === '') {
            return;
        }
        self::$pdo = ConnectionFactory::create([
            'dsn' => $dsn,
            'user' => getenv('TEST_DB_USER') ?: 'root',
            'password' => getenv('TEST_DB_PASSWORD') ?: '',
        ]);
        $migrator = self::migrator();
        $migrator->dropAllTables();
        $migrator->migrate();
        $migrator->seed();
    }

    protected function setUp(): void
    {
        if (self::$pdo === null) {
            self::markTestSkipped('TEST_DB_DSN not set: integration tests need a MySQL database.');
        }
        self::$pdo->beginTransaction();
    }

    protected function tearDown(): void
    {
        if (self::$pdo !== null && self::$pdo->inTransaction()) {
            self::$pdo->rollBack();
        }
    }

    protected static function migrator(): Migrator
    {
        $root = dirname(__DIR__, 2);

        return new Migrator(self::$pdo, $root . '/database/migrations', $root . '/database/seeds');
    }
}
