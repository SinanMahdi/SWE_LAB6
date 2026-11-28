<?php

declare(strict_types=1);

namespace HealthFinder\Tests\Unit\Http;

use HealthFinder\Http\HttpException;
use HealthFinder\Http\Request;
use HealthFinder\Http\Response;
use HealthFinder\Http\Router;
use PHPUnit\Framework\TestCase;

final class RouterTest extends TestCase
{
    private Router $router;

    protected function setUp(): void
    {
        $this->router = new Router();
    }

    public function testDispatchesToHandlerOfMatchingStaticRoute(): void
    {
        $this->router->get('/api/health', fn (Request $r) => Response::json(['status' => 'ok']));

        $response = $this->router->dispatch(new Request('GET', '/api/health'));

        self::assertSame(200, $response->status);
        self::assertSame(['status' => 'ok'], $response->body);
    }

    public function testExtractsPathParametersIntoRequestAttributes(): void
    {
        $this->router->get('/api/doctors/{id}', fn (Request $r) => Response::json(['id' => $r->attribute('id')]));

        $response = $this->router->dispatch(new Request('GET', '/api/doctors/B001'));

        self::assertSame(['id' => 'B001'], $response->body);
    }

    public function testIgnoresTrailingSlash(): void
    {
        $this->router->get('/api/hospitals', fn () => Response::json(['ok' => true]));

        $response = $this->router->dispatch(new Request('GET', '/api/hospitals/'));

        self::assertSame(200, $response->status);
    }

    public function testUnknownPathGives404(): void
    {
        $this->router->get('/api/health', fn () => Response::json([]));

        $this->expectException(HttpException::class);
        $this->expectExceptionCode(404);

        $this->router->dispatch(new Request('GET', '/api/nothing-here'));
    }

    public function testKnownPathWithWrongMethodGives405(): void
    {
        $this->router->get('/api/doctors', fn () => Response::json([]));

        try {
            $this->router->dispatch(new Request('DELETE', '/api/doctors'));
            self::fail('Expected a 405 HttpException');
        } catch (HttpException $e) {
            self::assertSame(405, $e->getCode());
        }
    }

    public function testRouteMarkedAsProtectedIsReportedByMatch(): void
    {
        $this->router->post('/api/appointments', fn () => Response::json([]), auth: true);

        $match = $this->router->match('POST', '/api/appointments');

        self::assertTrue($match->requiresAuth);
    }

    public function testListsRegisteredRoutesForDocumentation(): void
    {
        $this->router->get('/api/doctors', fn () => Response::json([]));
        $this->router->post('/api/auth/login', fn () => Response::json([]));

        self::assertSame(
            [['GET', '/api/doctors'], ['POST', '/api/auth/login']],
            $this->router->routes()
        );
    }
}
