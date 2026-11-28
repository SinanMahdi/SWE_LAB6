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
    /**
     * @param array<string, string> $errors  field => message
     * @param array<string, string> $headers extra response headers (e.g. Allow on 405)
     */
    public function __construct(
        int $status,
        string $message,
        private readonly array $errors = [],
        private readonly array $headers = [],
    ) {
        parent::__construct($message, $status);
    }

    /** @return array<string, string> */
    public function headers(): array
    {
        return $this->headers;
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

    /** @param list<string> $allowed methods the path does support (RFC 9110: Allow header) */
    public static function methodNotAllowed(array $allowed = []): self
    {
        return new self(405, 'Method not allowed.', [], $allowed === [] ? [] : ['Allow' => implode(', ', $allowed)]);
    }
}
