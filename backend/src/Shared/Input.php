<?php

declare(strict_types=1);

namespace HealthFinder\Shared;

/**
 * Safe, contract-first reads from a decoded JSON body. openapi.yaml says
 * these fields are strings, so anything else (object, list, number,
 * boolean) is a 422 for that field. Missing or null means "not given".
 * Found with Schemathesis: (string) casts of arrays printed PHP warnings,
 * and numbers slipped through where the contract says string.
 */
final class Input
{
    /** @param array<string, mixed> $data */
    public static function string(array $data, string $key, bool $trim = true): string
    {
        $value = $data[$key] ?? '';
        if (!is_string($value)) {
            throw new ValidationException([$key => 'Must be text.']);
        }

        return $trim ? trim($value) : $value;
    }
}
