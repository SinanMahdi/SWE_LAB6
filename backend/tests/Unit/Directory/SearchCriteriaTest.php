<?php

declare(strict_types=1);

namespace HealthFinder\Tests\Unit\Directory;

use HealthFinder\Directory\SearchCriteria;
use HealthFinder\Shared\ValidationException;
use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;

final class SearchCriteriaTest extends TestCase
{
    public function testEmptyQueryMeansNoFiltersAndFirstPage(): void
    {
        $c = SearchCriteria::fromQuery([]);

        self::assertNull($c->division);
        self::assertNull($c->district);
        self::assertNull($c->speciality);
        self::assertNull($c->name);
        self::assertSame(1, $c->page);
        self::assertSame(20, $c->perPage);
    }

    public function testValidFiltersAreKeptAndNameIsTrimmed(): void
    {
        $c = SearchCriteria::fromQuery([
            'division' => 'rajshahi', 'district' => 'rajshahi',
            'speciality' => 'cardiologist', 'name' => '  Rahman ', 'page' => '2', 'perPage' => '5',
        ]);

        self::assertSame('rajshahi', $c->division);
        self::assertSame('cardiologist', $c->speciality);
        self::assertSame('Rahman', $c->name);
        self::assertSame(2, $c->page);
        self::assertSame(5, $c->perPage);
        self::assertSame(5, $c->offset());
    }

    public function testBlankValuesAreTreatedAsNoFilter(): void
    {
        $c = SearchCriteria::fromQuery(['division' => '', 'name' => '   ']);

        self::assertNull($c->division);
        self::assertNull($c->name);
    }

    /** @return iterable<string, array{array<string, string>, string}> */
    public static function invalidQueries(): iterable
    {
        yield 'unknown division' => [['division' => 'atlantis'], 'division'];
        yield 'district outside division' => [['division' => 'sylhet', 'district' => 'rajshahi'], 'district'];
        yield 'unknown district' => [['district' => 'gotham'], 'district'];
        yield 'unknown speciality' => [['speciality' => 'wizard'], 'speciality'];
        yield 'name longer than 50' => [['name' => str_repeat('a', 51)], 'name'];
        yield 'page zero' => [['page' => '0'], 'page'];
        yield 'page not a number' => [['page' => 'two'], 'page'];
        yield 'perPage above 50' => [['perPage' => '51'], 'perPage'];
        // Schemathesis: page=461168601842738792 overflowed OFFSET into a float -> 500
        yield 'page beyond 10000' => [['page' => '461168601842738792'], 'page'];
    }

    /** @param array<string, string> $query */
    #[DataProvider('invalidQueries')]
    public function testInvalidValuesAreRejectedPerField(array $query, string $field): void
    {
        try {
            SearchCriteria::fromQuery($query);
            self::fail('Expected ValidationException');
        } catch (ValidationException $e) {
            self::assertArrayHasKey($field, $e->errors());
        }
    }
}
