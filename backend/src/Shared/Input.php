<?php

declare(strict_types=1);

namespace HealthFinder\Shared;

/**
 * Safe reads from a decoded JSON body. JSON can carry arrays or objects
 * where text is expected; casting those with (string) raised PHP warnings
 * (found by Schemathesis), so non-scalars become a 422 for that field.
 */
final class Input
{
    /** @param array<string, mixed> $data */
    public static function string(array $data, string $key, bool $trim = true): string
    {
        $value = $data[$key] ?? '';
        if (is_array($value) || is_object($value)) {
            throw new ValidationException([$key => 'Must be text.']);
        }
        $text = is_bool($value) ? ($value ? 'true' : 'false') : (string) $value;

        return $trim ? trim($text) : $text;
    }
}
