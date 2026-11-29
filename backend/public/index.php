<?php

declare(strict_types=1);

/*
 * Front controller. Works behind Apache (XAMPP, see .htaccess) and with the
 * built-in server:  php -S localhost:8000 -t public public/index.php
 */

use HealthFinder\Bootstrap\App;
use HealthFinder\Http\HttpException;
use HealthFinder\Http\Request;
use HealthFinder\Http\Response;

if (PHP_SAPI === 'cli-server') {
    $file = __DIR__ . parse_url($_SERVER['REQUEST_URI'] ?? '/', PHP_URL_PATH);
    // Static files, and folders with an index.html such as /docs/ (Swagger UI),
    // are served by the built-in server itself.
    if ($file !== __FILE__ && (is_file($file) || is_file(rtrim($file, '/') . '/index.html'))) {
        return false;
    }
}

require dirname(__DIR__) . '/vendor/autoload.php';

$config = require dirname(__DIR__) . '/config/config.php';

try {
    $request = Request::fromGlobals();
} catch (HttpException $e) {
    Response::json(['error' => ['code' => 'BAD_REQUEST', 'message' => $e->getMessage()]], 400)->send();
    return;
}

try {
    $kernel = App::create($config);
} catch (PDOException $e) {
    error_log('[healthfinder] database unavailable: ' . $e->getMessage());
    Response::json(['error' => ['code' => 'DB_UNAVAILABLE', 'message' => 'Database is not reachable.']], 503)->send();
    return;
}

$kernel->handle($request)->send();
