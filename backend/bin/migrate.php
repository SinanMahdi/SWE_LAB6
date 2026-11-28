<?php

declare(strict_types=1);

/*
 * Usage:
 *   php bin/migrate.php            apply new migrations
 *   php bin/migrate.php --seed     ... and load demo data
 *   php bin/migrate.php --fresh    drop all tables first (destroys data!)
 */

use HealthFinder\Database\ConnectionFactory;
use HealthFinder\Database\Migrator;

require dirname(__DIR__) . '/vendor/autoload.php';

$config = require dirname(__DIR__) . '/config/config.php';
$args = array_slice($argv, 1);

$migrator = new Migrator(
    ConnectionFactory::create($config['db']),
    dirname(__DIR__) . '/database/migrations',
    dirname(__DIR__) . '/database/seeds',
);

if (in_array('--fresh', $args, true)) {
    $migrator->dropAllTables();
    echo "Dropped all tables.\n";
}
foreach ($migrator->migrate() as $name) {
    echo "Migrated: {$name}\n";
}
if (in_array('--seed', $args, true) || in_array('--fresh', $args, true)) {
    foreach ($migrator->seed() as $name) {
        echo "Seeded:   {$name}\n";
    }
}
echo "Database is up to date.\n";
