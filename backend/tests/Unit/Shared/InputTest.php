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
    public function testScalarsAreReadAsTrimmedText(): void
    {
        self::assertSame('B001', Input::string(['doctorId' => ' B001 '], 'doctorId'));
        self::assertSame('42', Input::string(['doctorId' => 42], 'doctorId'));
        self::assertSame('', Input::string([], 'doctorId'));
    }

    public function testArraysAndObjectsAreAValidationErrorForThatField(): void
    {
        try {
            Input::string(['doctorId' => ['x' => 1]], 'doctorId');
            self::fail('Expected ValidationException');
        } catch (ValidationException $e) {
            self::assertSame(['doctorId' => 'Must be text.'], $e->errors());
        }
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
