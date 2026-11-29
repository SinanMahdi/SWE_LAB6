<?php

declare(strict_types=1);

namespace HealthFinder\Http;

use Closure;
use ErrorException;
use HealthFinder\Shared\BusinessRuleException;
use HealthFinder\Shared\NotFoundException;
use HealthFinder\Shared\ValidationException;
use Throwable;

/**
 * Turns a Request into a Response: answers CORS preflights, enforces the
 * auth flag of a route and maps exceptions to one JSON error format:
 * {"error": {"code": "...", "message": "...", "fields": {...}}}.
 */
final class Kernel
{
    /** @var Closure(string): void */
    private readonly Closure $logger;

    public function __construct(
        private readonly Router $router,
        private readonly ?Authenticator $authenticator = null,
        private readonly string $corsOrigin = '*',
        ?Closure $logger = null,
    ) {
        $this->logger = $logger ?? static fn (string $line) => error_log($line);
    }

    public function handle(Request $request): Response
    {
        if ($request->method === 'OPTIONS') {
            return $this->withCors(new Response(204, null));
        }

        // A PHP warning or notice must never be printed into a JSON body (it also
        // leaked the server path); turn it into an exception -> JSON 500.
        set_error_handler(static function (int $severity, string $message, string $file, int $line): bool {
            throw new ErrorException($message, 0, $severity, $file, $line);
        });
        try {
            $match = $this->router->match($request->method, $request->path);
            foreach ($match->params as $name => $value) {
                $request = $request->withAttribute($name, $value);
            }
            if ($match->requiresAuth) {
                $request = $request->withAttribute('userId', $this->authenticate($request));
            }
            $response = ($match->handler)($request);
        } catch (HttpException $e) {
            $code = match ($e->getCode()) {
                400 => 'BAD_REQUEST',
                401 => 'UNAUTHORIZED',
                403 => 'FORBIDDEN',
                404 => 'NOT_FOUND',
                405 => 'METHOD_NOT_ALLOWED',
                default => 'HTTP_ERROR',
            };
            $response = $this->error($e->getCode(), $code, $e->getMessage(), $e->errors())
                ->withHeaders($e->headers());
        } catch (ValidationException $e) {
            $response = $this->error(422, 'VALIDATION_FAILED', $e->getMessage(), $e->errors());
        } catch (BusinessRuleException $e) {
            $response = $this->error(409, $e->rule, $e->getMessage());
        } catch (NotFoundException $e) {
            $response = $this->error(404, 'NOT_FOUND', $e->getMessage());
        } catch (Throwable $e) {
            ($this->logger)('[healthfinder] ' . $e::class . ': ' . $e->getMessage());
            $response = $this->error(500, 'SERVER_ERROR', 'Something went wrong. Please try again.');
        } finally {
            restore_error_handler();
        }

        return $this->withCors($response);
    }

    private function authenticate(Request $request): int
    {
        $token = $request->bearerToken();
        $userId = ($token !== null && $this->authenticator !== null)
            ? $this->authenticator->userIdForToken($token)
            : null;
        if ($userId === null) {
            throw HttpException::unauthorized();
        }

        return $userId;
    }

    /** @param array<string, string> $fields */
    private function error(int $status, string $code, string $message, array $fields = []): Response
    {
        $error = ['code' => $code, 'message' => $message];
        if ($fields !== []) {
            $error['fields'] = $fields;
        }

        return Response::json(['error' => $error], $status);
    }

    private function withCors(Response $response): Response
    {
        return $response->withHeaders([
            'Access-Control-Allow-Origin' => $this->corsOrigin,
            'Access-Control-Allow-Methods' => 'GET, POST, OPTIONS',
            'Access-Control-Allow-Headers' => 'Content-Type, Authorization',
        ]);
    }
}
