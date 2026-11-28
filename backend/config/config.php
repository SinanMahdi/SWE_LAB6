<?php

declare(strict_types=1);

/*
 * Settings come from environment variables so the same code runs on XAMPP,
 * in CI and in the E2E job. The defaults match a fresh XAMPP install.
 */
$env = static fn (string $key, string $default): string => ($v = getenv($key)) !== false && $v !== '' ? $v : $default;

return [
    'db' => [
        'dsn' => $env('DB_DSN', 'mysql:host=127.0.0.1;port=3306;dbname=healthfinder;charset=utf8mb4'),
        'user' => $env('DB_USER', 'root'),
        'password' => $env('DB_PASSWORD', ''),
    ],
    'cors_origin' => $env('CORS_ORIGIN', '*'),
    'storage_dir' => $env('STORAGE_DIR', dirname(__DIR__) . '/storage'),
];
