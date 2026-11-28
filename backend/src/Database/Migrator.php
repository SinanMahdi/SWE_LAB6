<?php

declare(strict_types=1);

namespace HealthFinder\Database;

use PDO;

/**
 * Applies database/migrations/*.sql in file-name order and remembers what
 * ran in schema_migrations. A new module only has to add a new file.
 */
final class Migrator
{
    public function __construct(
        private readonly PDO $pdo,
        private readonly string $migrationsDir,
        private readonly string $seedsDir,
    ) {
    }

    /** @return list<string> names of the migrations applied now */
    public function migrate(): array
    {
        $this->pdo->exec('CREATE TABLE IF NOT EXISTS schema_migrations (
            name VARCHAR(190) PRIMARY KEY,
            applied_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4');

        $done = $this->pdo->query('SELECT name FROM schema_migrations')->fetchAll(PDO::FETCH_COLUMN);
        $applied = [];
        foreach ($this->files($this->migrationsDir) as $file) {
            $name = basename($file);
            if (in_array($name, $done, true)) {
                continue;
            }
            $this->runFile($file);
            $this->pdo->prepare('INSERT INTO schema_migrations (name) VALUES (?)')->execute([$name]);
            $applied[] = $name;
        }

        return $applied;
    }

    /** @return list<string> names of the seed files run */
    public function seed(): array
    {
        $ran = [];
        foreach ($this->files($this->seedsDir) as $file) {
            $this->runFile($file);
            $ran[] = basename($file);
        }

        return $ran;
    }

    /** Drops every table in the current database (tests and demos only). */
    public function dropAllTables(): void
    {
        $tables = $this->pdo->query('SHOW TABLES')->fetchAll(PDO::FETCH_COLUMN);
        $this->pdo->exec('SET FOREIGN_KEY_CHECKS = 0');
        foreach ($tables as $table) {
            $this->pdo->exec('DROP TABLE IF EXISTS `' . str_replace('`', '', (string) $table) . '`');
        }
        $this->pdo->exec('SET FOREIGN_KEY_CHECKS = 1');
    }

    private function runFile(string $file): void
    {
        foreach (SqlSplitter::split((string) file_get_contents($file)) as $statement) {
            $this->pdo->exec($statement);
        }
    }

    /** @return list<string> */
    private function files(string $dir): array
    {
        $files = glob(rtrim($dir, '/\\') . DIRECTORY_SEPARATOR . '*.sql') ?: [];
        sort($files, SORT_STRING);

        return $files;
    }
}
