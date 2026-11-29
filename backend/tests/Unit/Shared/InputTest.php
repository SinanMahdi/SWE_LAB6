<?php

declare(strict_types=1);

namespace HealthFinder\Tests\Unit\Shared;

use HealthFinder\Appointments\AppointmentRepository;
use HealthFinder\Appointments\AppointmentService;
use HealthFinder\Directory\DoctorRepository;
use HealthFinder\Shared\Input;
use HealthFinder\Shared\ValidationException;
use HealthFinder\Tests\Support\FixedClock;
use PHPUnit\Framework\TestCase;

final class InputTest extends TestCase
{
    public function testStringsAreTrimmedAndMissingOrNullMeansEmpty(): void
    {
        self::assertSame('B001', Input::string(['doctorId' => ' B001 '], 'doctorId'));
        self::assertSame('', Input::string([], 'doctorId'));
        self::assertSame('', Input::string(['doctorId' => null], 'doctorId'));
    }

    /** @return iterable<string, array{mixed}> */
    public static function notText(): iterable
    {
        yield 'object' => [['x' => 1]];
        yield 'list' => [[1, 2]];
        // Schemathesis (ST201): numbers were accepted where the contract says string
        yield 'number' => [42];
        yield 'boolean' => [true];
    }

    #[\PHPUnit\Framework\Attributes\DataProvider('notText')]
    public function testAnythingButTextIsAValidationErrorForThatField(mixed $value): void
    {
        try {
            Input::string(['doctorId' => $value], 'doctorId');
            self::fail('Expected ValidationException');
        } catch (ValidationException $e) {
            self::assertSame(['doctorId' => 'Must be text.'], $e->errors());
        }
    }

    public function testPaymentDetailsWithWrongTypesAreRejectedEvenWhenUnused(): void
    {
        $appointments = $this->createStub(\HealthFinder\Appointments\AppointmentRepository::class);
        $appointments->method('find')->willReturn(new \HealthFinder\Appointments\Appointment(
            31, 7, 'D001', 'Dr. Test', '2026-12-05', 3, 'booked', 800, '09:30'
        ));
        $service = new \HealthFinder\Payments\PaymentService(
            $appointments,
            $this->createStub(\HealthFinder\Payments\PaymentRepository::class),
            \HealthFinder\Payments\PaymentGatewayFactory::sandbox(),
            new FixedClock('2026-12-01 10:00'),
        );

        $this->expectException(ValidationException::class);
        $service->pay(7, 31, ['method' => 'cash', 'wallet' => 1712345678]);
    }

    public function testBookingWithAnObjectAsDoctorIdIsRejectedCleanly(): void
    {
        $service = new AppointmentService(
            $this->createStub(DoctorRepository::class),
            $this->createStub(AppointmentRepository::class),
            new FixedClock('2026-12-01 10:00'),
        );

        $this->expectException(ValidationException::class);
        $service->book(7, ['doctorId' => [], 'date' => '2026-12-05']);
    }
}
