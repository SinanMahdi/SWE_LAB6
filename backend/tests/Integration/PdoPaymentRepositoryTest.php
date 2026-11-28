<?php

declare(strict_types=1);

namespace HealthFinder\Tests\Integration;

use HealthFinder\Appointments\Appointment;
use HealthFinder\Appointments\PdoAppointmentRepository;
use HealthFinder\Auth\PdoUserRepository;
use HealthFinder\Payments\PdoPaymentRepository;

final class PdoPaymentRepositoryTest extends DatabaseTestCase
{
    public function testOnlyAPaidConfirmedVisitInTheWindowCountsForFollowUp(): void
    {
        $patient = (new PdoUserRepository(self::$pdo))->create('Payer', '01750000001', 'hash')->id;
        $appointments = new PdoAppointmentRepository(self::$pdo);
        $payments = new PdoPaymentRepository(self::$pdo);

        $first = $appointments->add($patient, 'B001', '2026-11-14', 500)['id'];
        $payments->record($first, 'bkash', 500.0, 'paid', 'TRX1', 'standard');

        self::assertFalse($payments->hasPaidVisit($patient, 'B001', '2026-11-05', '2026-12-04'), 'still only booked');

        $appointments->updateStatus($first, Appointment::CONFIRMED);
        self::assertTrue($payments->hasPaidVisit($patient, 'B001', '2026-11-05', '2026-12-04'));
        self::assertFalse($payments->hasPaidVisit($patient, 'B001', '2026-11-15', '2026-12-14'), 'outside the window');
        self::assertFalse($payments->hasPaidVisit($patient, 'B002', '2026-11-05', '2026-12-04'), 'other doctor');
    }
}
