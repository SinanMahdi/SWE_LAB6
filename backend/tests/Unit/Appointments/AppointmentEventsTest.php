<?php

declare(strict_types=1);

namespace HealthFinder\Tests\Unit\Appointments;

use HealthFinder\Appointments\Appointment;
use HealthFinder\Appointments\AppointmentBooked;
use HealthFinder\Appointments\AppointmentCancelled;
use HealthFinder\Appointments\AppointmentRepository;
use HealthFinder\Appointments\AppointmentService;
use HealthFinder\Directory\Doctor;
use HealthFinder\Directory\DoctorRepository;
use HealthFinder\Events\EventDispatcher;
use HealthFinder\Events\EventListener;
use HealthFinder\Tests\Support\FixedClock;
use PHPUnit\Framework\TestCase;

/** AppointmentService is the Subject's publisher: it announces, it does not notify. */
final class AppointmentEventsTest extends TestCase
{
    public function testBookingAndCancellingPublishEvents(): void
    {
        $doctors = $this->createStub(DoctorRepository::class);
        $doctors->method('find')->willReturn(new Doctor('D001', 'Dr. Test Rahman', 'dhaka', 'dhaka',
            'cardiologist', '017', 'MBBS', '', 800, 20, [6 => ['09:00', '13:00']]));
        $appointments = $this->createStub(AppointmentRepository::class);
        $appointments->method('add')->willReturn(['id' => 31, 'serial' => 3]);
        $appointments->method('find')->willReturn(
            new Appointment(31, 7, 'D001', 'Dr. Test Rahman', '2026-12-05', 3, 'booked', 800, '09:30')
        );

        $seen = [];
        $listener = $this->createMock(EventListener::class);
        $listener->expects(self::exactly(2))->method('handle')
            ->willReturnCallback(function ($event) use (&$seen): void {
                $seen[] = $event::class;
            });
        $events = new EventDispatcher();
        $events->subscribe('appointment.booked', $listener);
        $events->subscribe('appointment.cancelled', $listener);

        $service = new AppointmentService($doctors, $appointments, new FixedClock('2026-12-01 10:00'), $events);
        $service->book(7, ['doctorId' => 'D001', 'date' => '2026-12-05']);
        $service->cancel(7, 31);

        self::assertSame([AppointmentBooked::class, AppointmentCancelled::class], $seen);
    }
}
