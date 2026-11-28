<?php

declare(strict_types=1);

namespace HealthFinder\Tests\Unit;

use HealthFinder\Bootstrap\App;
use PDO;
use PHPUnit\Framework\TestCase;
use Symfony\Component\Yaml\Yaml;

/**
 * Keeps openapi.yaml and the real router in step: a route that is not
 * documented, a documented route that does not exist, or a protected
 * route without "security" in the spec fails the build.
 */
final class OpenApiContractTest extends TestCase
{
    /** @var array<string, mixed> */
    private static array $spec;

    /** @var list<array{method: string, path: string, auth: bool}> */
    private static array $routes;

    public static function setUpBeforeClass(): void
    {
        self::$spec = Yaml::parseFile(dirname(__DIR__, 2) . '/public/openapi.yaml');
        // Building the routes needs a PDO object but runs no queries.
        [$router] = App::build(['cors_origin' => '*', 'storage_dir' => sys_get_temp_dir()], new PDO('sqlite::memory:'));
        self::$routes = $router->describe();
    }

    public function testSpecIsOpenApi3(): void
    {
        self::assertStringStartsWith('3.0', (string) self::$spec['openapi']);
    }

    public function testEveryRouteIsDocumented(): void
    {
        foreach (self::$routes as $r) {
            self::assertArrayHasKey(
                strtolower($r['method']),
                self::$spec['paths'][$r['path']] ?? [],
                "{$r['method']} {$r['path']} is served but missing from openapi.yaml",
            );
        }
    }

    public function testEveryDocumentedOperationExists(): void
    {
        $served = array_map(fn (array $r) => $r['method'] . ' ' . $r['path'], self::$routes);
        foreach (self::$spec['paths'] as $path => $operations) {
            foreach (array_keys($operations) as $method) {
                self::assertContains(strtoupper($method) . ' ' . $path, $served, "openapi.yaml documents {$method} {$path}, but no route serves it");
            }
        }
    }

    public function testProtectedRoutesAndOnlyThoseDeclareBearerSecurity(): void
    {
        foreach (self::$routes as $r) {
            $operation = self::$spec['paths'][$r['path']][strtolower($r['method'])];
            self::assertSame(
                $r['auth'],
                isset($operation['security']),
                "{$r['method']} {$r['path']}: auth flag and spec security disagree",
            );
            if ($r['auth']) {
                self::assertArrayHasKey('401', $operation['responses']);
            }
        }
    }

    public function testEveryOperationHasASuccessResponseAndAnOperationId(): void
    {
        foreach (self::$spec['paths'] as $path => $operations) {
            foreach ($operations as $method => $operation) {
                self::assertArrayHasKey('operationId', $operation, "{$method} {$path}");
                $codes = array_map('strval', array_keys($operation['responses']));
                self::assertNotEmpty(array_filter($codes, fn (string $c) => $c[0] === '2'), "{$method} {$path} has no 2xx response");
            }
        }
    }
}
