<?php

declare(strict_types=1);

namespace HealthFinder\Directory;

use HealthFinder\Shared\ValidationException;

/**
 * Validated filters for doctor/hospital search. Blank values mean "no
 * filter", the same behaviour as the clearable dropdowns in the app.
 */
final class SearchCriteria
{
    public const MAX_NAME = 50;
    public const MAX_PER_PAGE = 50;
    /** Larger pages overflowed (page - 1) * perPage into a float (Schemathesis). */
    public const MAX_PAGE = 10000;

    private function __construct(
        public readonly ?string $division,
        public readonly ?string $district,
        public readonly ?string $speciality,
        public readonly ?string $name,
        public readonly int $page,
        public readonly int $perPage,
    ) {
    }

    /** @param array<string, mixed> $query */
    public static function fromQuery(array $query): self
    {
        $errors = [];
        $text = static function (string $key) use ($query): ?string {
            $value = isset($query[$key]) && is_scalar($query[$key]) ? trim((string) $query[$key]) : '';

            return $value === '' ? null : $value;
        };

        $division = $text('division');
        if ($division !== null && !Catalog::isDivision($division)) {
            $errors['division'] = 'Unknown division.';
        }
        $district = $text('district');
        if ($district !== null) {
            $scope = isset($errors['division']) ? null : $division;
            if (!Catalog::isDistrict($district, $scope)) {
                $errors['district'] = $scope === null ? 'Unknown district.' : 'District is not in the selected division.';
            }
        }
        $speciality = $text('speciality');
        if ($speciality !== null && !Catalog::isSpeciality($speciality)) {
            $errors['speciality'] = 'Unknown speciality.';
        }
        $name = $text('name');
        if ($name !== null && mb_strlen($name) > self::MAX_NAME) {
            $errors['name'] = 'Name can be at most ' . self::MAX_NAME . ' characters.';
        }
        $page = self::positiveInt($text('page'), 1, self::MAX_PAGE, 'page', $errors);
        $perPage = self::positiveInt($text('perPage'), 20, self::MAX_PER_PAGE, 'perPage', $errors);

        if ($errors !== []) {
            throw new ValidationException($errors);
        }

        return new self($division, $district, $speciality, $name, $page, $perPage);
    }

    public function offset(): int
    {
        return ($this->page - 1) * $this->perPage;
    }

    /** @param array<string, string> $errors */
    private static function positiveInt(?string $raw, int $default, int $max, string $field, array &$errors): int
    {
        if ($raw === null) {
            return $default;
        }
        if (!ctype_digit($raw) || strlen($raw) > 6 || (int) $raw < 1 || (int) $raw > $max) {
            $errors[$field] = "Must be a whole number from 1 to {$max}.";

            return $default;
        }

        return (int) $raw;
    }
}
