<?php

declare(strict_types=1);

namespace HealthFinder\Tests\Integration;

use HealthFinder\Appointments\Appointment;
use HealthFinder\Appointments\PdoAppointmentRepository;
use HealthFinder\Auth\PdoUserRepository;

final class PdoAppointmentRepositoryTest extends DatabaseTestCase
{
    public function testSerialsIncreasePerDoctorAndDay(): void
    {
        $repo = new PdoAppointmentRepository(self::$pdo);
        $a = $this->patient('01740000001');
        $b = $this->patient('01740000002');

        self::assertSame(1, $repo->add($a, 'B001', '2026-12-05', 500)['serial']);
        self::assertSame(2, $repo->add($b, 'B001', '2026-12-05', 500)['serial']);
        self::assertSame(1, $repo->add($a, 'B001', '2026-12-07', 500)['serial'], 'new day starts at 1');
        self::assertSame(2, $repo->countActive('B001', '2026-12-05'));
    }

    public function testCancelledSerialIsNotReusedButFreesCapacity(): void
    {
        $repo = new PdoAppointmentRepository(self::$pdo);
        $a = $this->patient('01740000003');
        $first = $repo->add($a, 'B001', '2026-12-12', 500);
        $repo->updateStatus($first['id'], Appointment::CANCELLED);

        self::assertSame(0, $repo->countActive('B001', '2026-12-12'));
        self::assertFalse($repo->existsActiveFor($a, 'B001', '2026-12-12'));
        self::assertSame(2, $repo->add($a, 'B001', '2026-12-12', 500)['serial']);
    }

    public function testFindJoinsDoctorNameAndChamberStart(): void
    {
        $repo = new PdoAppointmentRepository(self::$pdo);
        $a = $this->patient('01740000004');
        $b = $this->patient('01740000005');
        $repo->add($a, 'B001', '2026-12-19', 500);             // Saturday, chamber 09:00
        $id = $repo->add($b, 'B001', '2026-12-19', 500)['id']; // serial 2

        $appointment = $repo->find($id);

        self::assertSame('Dr. Jamal Uddin', $appointment?->doctorName);
        self::assertSame('09:15', $appointment?->reportingTime);
        self::assertCount(1, $repo->forPatient($b));
    }

    private function patient(string $phone): int
    {
        return (new PdoUserRepository(self::$pdo))->create('Patient ' . $phone, $phone, 'hash')->id;
    }
}
