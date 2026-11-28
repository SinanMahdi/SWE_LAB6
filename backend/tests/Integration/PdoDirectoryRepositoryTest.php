<?php

declare(strict_types=1);

namespace HealthFinder\Tests\Integration;

use HealthFinder\Directory\PdoDoctorRepository;
use HealthFinder\Directory\PdoHospitalRepository;
use HealthFinder\Directory\SearchCriteria;

/** Runs against the seeded v1 data (69 doctors, 64 hospitals). */
final class PdoDirectoryRepositoryTest extends DatabaseTestCase
{
    public function testSeedLoadedAllV1Records(): void
    {
        $doctors = (new PdoDoctorRepository(self::$pdo))->search(SearchCriteria::fromQuery(['perPage' => '50']));
        $hospitals = (new PdoHospitalRepository(self::$pdo))->search(SearchCriteria::fromQuery([]));

        self::assertSame(69, $doctors->total);
        self::assertCount(50, $doctors->items);
        self::assertSame(64, $hospitals->total);
    }

    public function testFiltersCombineAndNameMatchesCaseInsensitively(): void
    {
        $page = (new PdoDoctorRepository(self::$pdo))->search(SearchCriteria::fromQuery([
            'division' => 'barisal', 'district' => 'barguna', 'name' => 'jamal',
        ]));

        self::assertSame(1, $page->total);
        self::assertSame('B001', $page->items[0]->id);
    }

    public function testLikeWildcardsInNameAreTreatedLiterally(): void
    {
        $page = (new PdoDoctorRepository(self::$pdo))->search(SearchCriteria::fromQuery(['name' => '%']));

        self::assertSame(0, $page->total);
    }

    public function testFindLoadsWeeklyScheduleFromChamberTimetable(): void
    {
        $doctor = (new PdoDoctorRepository(self::$pdo))->find('B001');

        self::assertNotNull($doctor);
        self::assertSame(['09:00', '13:00'], $doctor->schedule[6]); // Saturday 9 AM - 1 PM
        self::assertFalse($doctor->worksOn(5));                     // Friday: Closed
        self::assertSame(500, $doctor->consultationFee);            // MBBS only
    }

    public function testFindReturnsNullForUnknownIds(): void
    {
        self::assertNull((new PdoDoctorRepository(self::$pdo))->find('ZZZ'));
        self::assertNull((new PdoHospitalRepository(self::$pdo))->find('ZZZ'));
    }

    public function testHospitalSearchByDistrict(): void
    {
        $page = (new PdoHospitalRepository(self::$pdo))->search(SearchCriteria::fromQuery(['district' => 'barguna']));

        self::assertGreaterThanOrEqual(1, $page->total);
        self::assertSame('barguna', $page->items[0]->district);
    }
}
