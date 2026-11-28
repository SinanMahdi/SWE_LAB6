<?php

declare(strict_types=1);

namespace HealthFinder\Tests\Unit\Appointments;

use HealthFinder\Appointments\Appointment;
use HealthFinder\Appointments\AppointmentRepository;
use HealthFinder\Appointments\AppointmentService;
use HealthFinder\Directory\Doctor;
use HealthFinder\Directory\DoctorRepository;
use HealthFinder\Shared\BusinessRuleException;
use HealthFinder\Shared\NotFoundException;
use HealthFinder\Shared\ValidationException;
use HealthFinder\Tests\Support\FixedClock;
use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\MockObject\MockObject;
use PHPUnit\Framework\TestCase;

/**
 * "Now" is Tuesday 2026-12-01 10:00. The test doctor sits Mon, Tue and Sat
 * 09:00-13:00 (Friday and the other days are closed), 20 patients a day.
 */
final class AppointmentServiceTest extends TestCase
{
    private DoctorRepository&MockObject $doctors;
    private AppointmentRepository&MockObject $appointments;
    private FixedClock $clock;
    private AppointmentService $service;

    protected function setUp(): void
    {
        $this->doctors = $this->createMock(DoctorRepository::class);
        $this->appointments = $this->createMock(AppointmentRepository::class);
        $this->clock = new FixedClock('2026-12-01 10:00:00');
        $this->service = new AppointmentService($this->doctors, $this->appointments, $this->clock);
        $this->doctors->method('find')->willReturnCallback(fn (string $id) => $id === 'D001' ? self::doctor() : null);
    }

    public function testBooksAnOpenDayAndComputesReportingTimeFromSerial(): void
    {
        $this->appointments->method('existsActiveFor')->willReturn(false);
        $this->appointments->method('countActive')->willReturn(2);
        $this->appointments->expects(self::once())->method('add')
            ->with(7, 'D001', '2026-12-05', 800)
            ->willReturn(['id' => 31, 'serial' => 3]);

        $appointment = $this->service->book(7, ['doctorId' => 'D001', 'date' => '2026-12-05']);

        self::assertSame(31, $appointment->id);
        self::assertSame(3, $appointment->serial);
        self::assertSame('booked', $appointment->status);
        self::assertSame('09:30', $appointment->reportingTime); // 09:00 + 2 x 15 min
    }

    public function testTodayIsAllowedWhileTheChamberIsOpen(): void
    {
        $this->appointments->method('add')->willReturn(['id' => 1, 'serial' => 1]);

        $appointment = $this->service->book(7, ['doctorId' => 'D001', 'date' => '2026-12-01']);

        self::assertSame('2026-12-01', $appointment->date);
    }

    /** @return iterable<string, array{string, string}> */
    public static function brokenRules(): iterable
    {
        yield 'yesterday' => ['2026-11-30', 'DATE_IN_PAST'];
        yield '31 days ahead' => ['2027-01-01', 'TOO_FAR_AHEAD'];
        yield 'friday is closed' => ['2026-12-04', 'CHAMBER_CLOSED'];
        yield 'sunday is closed' => ['2026-12-06', 'CHAMBER_CLOSED'];
    }

    #[DataProvider('brokenRules')]
    public function testDateRulesAreEnforced(string $date, string $rule): void
    {
        $this->appointments->expects(self::never())->method('add');

        try {
            $this->service->book(7, ['doctorId' => 'D001', 'date' => $date]);
            self::fail("Expected {$rule}");
        } catch (BusinessRuleException $e) {
            self::assertSame($rule, $e->rule);
        }
    }

    public function testTodayIsRejectedAfterTheChamberCloses(): void
    {
        $this->clock->advance('+4 hours'); // 14:00, chamber ended at 13:00

        $this->assertRuleBroken('TOO_LATE_TODAY', fn () => $this->service->book(7, ['doctorId' => 'D001', 'date' => '2026-12-01']));
    }

    public function testMalformedDateIsAValidationError(): void
    {
        $this->expectException(ValidationException::class);
        $this->service->book(7, ['doctorId' => 'D001', 'date' => '05/12/2026']);
    }

    public function testUnknownDoctorIsNotFound(): void
    {
        $this->expectException(NotFoundException::class);
        $this->service->book(7, ['doctorId' => 'NOPE', 'date' => '2026-12-05']);
    }

    public function testPatientCannotBookTheSameDoctorTwiceOnOneDay(): void
    {
        $this->appointments->method('existsActiveFor')->with(7, 'D001', '2026-12-05')->willReturn(true);
        $this->appointments->expects(self::never())->method('add');

        $this->assertRuleBroken('ALREADY_BOOKED', fn () => $this->service->book(7, ['doctorId' => 'D001', 'date' => '2026-12-05']));
    }

    public function testFullDayIsRejected(): void
    {
        $this->appointments->method('countActive')->with('D001', '2026-12-05')->willReturn(20);
        $this->appointments->expects(self::never())->method('add');

        $this->assertRuleBroken('DAY_FULL', fn () => $this->service->book(7, ['doctorId' => 'D001', 'date' => '2026-12-05']));
    }

    public function testAvailabilityListsOpenDaysWithRemainingSeats(): void
    {
        $this->appointments->method('countActive')->willReturnCallback(
            fn (string $doctor, string $date) => $date === '2026-12-05' ? 20 : 5
        );

        $days = $this->service->availability('D001', 7);

        // Tue 1 (today, still open), Sat 5 is full, Mon 7; Wed-Fri and Sun closed
        self::assertSame(['2026-12-01', '2026-12-07'], array_column($days, 'date'));
        self::assertSame(15, $days[0]['remaining']);
        self::assertSame('09:00', $days[0]['start']);
    }

    public function testPatientCanCancelOwnUpcomingAppointment(): void
    {
        $this->appointments->method('find')->with(31)->willReturn(self::appointment(patient: 7, date: '2026-12-05'));
        $this->appointments->expects(self::once())->method('updateStatus')->with(31, 'cancelled');

        $cancelled = $this->service->cancel(7, 31);

        self::assertSame('cancelled', $cancelled->status);
    }

    public function testCannotCancelSomeoneElsesAppointment(): void
    {
        $this->appointments->method('find')->willReturn(self::appointment(patient: 99, date: '2026-12-05'));
        $this->appointments->expects(self::never())->method('updateStatus');

        $this->expectException(NotFoundException::class);
        $this->service->cancel(7, 31);
    }

    public function testCannotCancelAPastOrCancelledAppointment(): void
    {
        $this->appointments->method('find')->willReturnOnConsecutiveCalls(
            self::appointment(patient: 7, date: '2026-11-29'),
            self::appointment(patient: 7, date: '2026-12-05', status: 'cancelled'),
        );

        foreach (['TOO_LATE_TO_CANCEL', 'ALREADY_CANCELLED'] as $rule) {
            try {
                $this->service->cancel(7, 31);
                self::fail("Expected {$rule}");
            } catch (BusinessRuleException $e) {
                self::assertSame($rule, $e->rule);
            }
        }
    }

    private function assertRuleBroken(string $rule, callable $action): void
    {
        try {
            $action();
            self::fail("Expected business rule {$rule}");
        } catch (BusinessRuleException $e) {
            self::assertSame($rule, $e->rule);
        }
    }

    private static function doctor(): Doctor
    {
        return new Doctor('D001', 'Dr. Test Rahman', 'dhaka', 'dhaka', 'cardiologist', '01700000000',
            'MBBS, FCPS', 'Test Clinic', 800, 20,
            [1 => ['09:00', '13:00'], 2 => ['09:00', '13:00'], 6 => ['09:00', '13:00']]);
    }

    private static function appointment(int $patient, string $date, string $status = 'booked'): Appointment
    {
        return new Appointment(31, $patient, 'D001', 'Dr. Test Rahman', $date, 3, $status, 800, '09:30');
    }
}
