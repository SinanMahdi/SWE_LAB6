<?php

declare(strict_types=1);

namespace HealthFinder\Tests\Unit\Http;

use HealthFinder\Http\Authenticator;
use HealthFinder\Http\Kernel;
use HealthFinder\Http\Request;
use HealthFinder\Http\Response;
use HealthFinder\Http\Router;
use HealthFinder\Shared\BusinessRuleException;
use HealthFinder\Shared\ValidationException;
use PHPUnit\Framework\TestCase;
use RuntimeException;

final class KernelTest extends TestCase
{
    private Router $router;

    protected function setUp(): void
    {
        $this->router = new Router();
    }

    public function testPreflightRequestIsAnsweredWithCorsHeaders(): void
    {
        $response = (new Kernel($this->router))->handle(new Request('OPTIONS', '/api/doctors'));

        self::assertSame(204, $response->status);
        self::assertSame('*', $response->headers['Access-Control-Allow-Origin']);
        self::assertStringContainsString('Authorization', $response->headers['Access-Control-Allow-Headers']);
    }

    public function testNormalResponsesAlsoCarryCorsHeader(): void
    {
        $this->router->get('/api/health', fn () => Response::json(['status' => 'ok']));

        $response = (new Kernel($this->router, corsOrigin: 'http://localhost:8080'))
            ->handle(new Request('GET', '/api/health'));

        self::assertSame('http://localhost:8080', $response->headers['Access-Control-Allow-Origin']);
    }

    public function testUnknownRouteBecomesJson404(): void
    {
        $response = (new Kernel($this->router))->handle(new Request('GET', '/api/missing'));

        self::assertSame(404, $response->status);
        self::assertSame('NOT_FOUND', $response->body['error']['code']);
    }

    public function testValidationExceptionBecomes422WithFieldErrors(): void
    {
        $this->router->post('/api/things', function (): never {
            throw new ValidationException(['phone' => 'Phone number is invalid.']);
        });

        $response = (new Kernel($this->router))->handle(new Request('POST', '/api/things'));

        self::assertSame(422, $response->status);
        self::assertSame('VALIDATION_FAILED', $response->body['error']['code']);
        self::assertSame(['phone' => 'Phone number is invalid.'], $response->body['error']['fields']);
    }

    public function testBusinessRuleExceptionBecomes409WithRuleCode(): void
    {
        $this->router->post('/api/things', function (): never {
            throw new BusinessRuleException('SLOT_FULL', 'No serials left on this day.');
        });

        $response = (new Kernel($this->router))->handle(new Request('POST', '/api/things'));

        self::assertSame(409, $response->status);
        self::assertSame('SLOT_FULL', $response->body['error']['code']);
    }

    public function testProtectedRouteWithoutTokenGives401(): void
    {
        $this->router->get('/api/me', fn () => Response::json([]), auth: true);

        $response = (new Kernel($this->router))->handle(new Request('GET', '/api/me'));

        self::assertSame(401, $response->status);
    }

    public function testProtectedRouteReceivesUserIdFromAuthenticator(): void
    {
        $auth = $this->createMock(Authenticator::class);
        $auth->expects(self::once())->method('userIdForToken')->with('abc123')->willReturn(42);
        $this->router->get('/api/me', fn (Request $r) => Response::json(['id' => $r->attribute('userId')]), auth: true);

        $response = (new Kernel($this->router, $auth))
            ->handle(new Request('GET', '/api/me', headers: ['authorization' => 'Bearer abc123']));

        self::assertSame(['id' => 42], $response->body);
    }

    public function testRejectedTokenGives401(): void
    {
        $auth = $this->createStub(Authenticator::class);
        $auth->method('userIdForToken')->willReturn(null);
        $this->router->get('/api/me', fn () => Response::json([]), auth: true);

        $response = (new Kernel($this->router, $auth))
            ->handle(new Request('GET', '/api/me', headers: ['authorization' => 'Bearer expired']));

        self::assertSame(401, $response->status);
    }

    public function testMethodNotAllowedListsAllowedMethodsInAllowHeader(): void
    {
        // Found by Schemathesis (ST204): RFC 9110 requires Allow on every 405.
        $this->router->get('/api/doctors', fn () => Response::json([]));
        $this->router->post('/api/doctors', fn () => Response::json([]));

        $response = (new Kernel($this->router))->handle(new Request('TRACE', '/api/doctors'));

        self::assertSame(405, $response->status);
        self::assertSame('GET, POST', $response->headers['Allow'] ?? null);
    }

    public function testPhpWarningsBecomeJson500InsteadOfLeakingIntoTheBody(): void
    {
        // Found by Schemathesis (ST109): {"doctorId": {}} printed "Array to string
        // conversion" with the server path in front of the JSON.
        $this->router->post('/api/things', function (Request $r): Response {
            return Response::json(['id' => (string) $r->input('doctorId')]);
        });
        $kernel = new Kernel($this->router, logger: static function (string $line): void {
        });

        $response = $kernel->handle(new Request('POST', '/api/things', body: ['doctorId' => []]));

        self::assertSame(500, $response->status);
        self::assertSame('SERVER_ERROR', $response->body['error']['code']);
    }

    public function testUnexpectedErrorsGive500WithoutLeakingDetails(): void
    {
        $this->router->get('/api/boom', function (): never {
            throw new RuntimeException('SQLSTATE[HY000] password for root');
        });

        $logged = [];
        $kernel = new Kernel($this->router, logger: function (string $line) use (&$logged): void {
            $logged[] = $line;
        });

        $response = $kernel->handle(new Request('GET', '/api/boom'));

        self::assertSame(500, $response->status);
        self::assertStringNotContainsString('SQLSTATE', $response->body['error']['message']);
        self::assertStringContainsString('SQLSTATE', $logged[0], 'details go to the log, not the client');
    }
}
