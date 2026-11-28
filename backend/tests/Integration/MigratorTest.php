<?php

declare(strict_types=1);

namespace HealthFinder\Tests\Integration;

use PDO;

final class MigratorTest extends DatabaseTestCase
{
    public function testEveryMigrationFileIsRecorded(): void
    {
        $files = array_map('basename', glob(dirname(__DIR__, 2) . '/database/migrations/*.sql') ?: []);
        $recorded = self::$pdo->query('SELECT name FROM schema_migrations ORDER BY name')->fetchAll(PDO::FETCH_COLUMN);

        sort($files);
        self::assertSame($files, $recorded);
    }

    public function testRunningAgainAppliesNothing(): void
    {
        self::assertSame([], self::migrator()->migrate());
    }
}
