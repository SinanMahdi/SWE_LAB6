<?php

declare(strict_types=1);

namespace HealthFinder\Http;

use RuntimeException;

/**
 * An error that maps directly to an HTTP status code. The status is kept in
 * the exception code so callers can use getCode().
 */
class HttpException extends RuntimeException
{
    /** @param array<string, string> $errors field => message */
    public function __construct(int $status, string $message, private readonly array $errors = [])
    {
        parent::__construct($message, $status);
    }

    /** @return array<string, string> */
    public function errors(): array
    {
        return $this->errors;
    }

    /** @param array<string, string> $errors */
    public static function badRequest(string $message, array $errors = []): self
    {
        return new self(400, $message, $errors);
    }

    public static function unauthorized(string $message = 'Authentication required.'): self
    {
        return new self(401, $message);
    }

    public static function forbidden(string $message = 'You are not allowed to do this.'): self
    {
        return new self(403, $message);
    }

    public static function notFound(string $message = 'Resource not found.'): self
    {
        return new self(404, $message);
    }

    public static function methodNotAllowed(): self
    {
        return new self(405, 'Method not allowed.');
    }
}
