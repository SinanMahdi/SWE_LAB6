<?php

declare(strict_types=1);

namespace HealthFinder\Tests\Unit\Notifications;

use HealthFinder\Appointments\Appointment;
use HealthFinder\Appointments\AppointmentBooked;
use HealthFinder\Appointments\AppointmentCancelled;
use HealthFinder\Auth\User;
use HealthFinder\Auth\UserRepository;
use HealthFinder\Notifications\InAppNotifier;
use HealthFinder\Notifications\NotificationRepository;
use HealthFinder\Notifications\SmsNotifier;
use HealthFinder\Notifications\SmsSender;
use PHPUnit\Framework\TestCase;

final class NotifierTest extends TestCase
{
    public function testInAppNotifierStoresAMessageForThePatient(): void
    {
        $repo = $this->createMock(NotificationRepository::class);
        $repo->expects(self::once())->method('add')->with(
            7,
            'Serial 3 booked',
            'Dr. Test Rahman on 2026-12-05. Please arrive by 09:30.',
        );

        (new InAppNotifier($repo))->handle(new AppointmentBooked(self::appointment()));
    }

    public function testInAppNotifierReportsCancellations(): void
    {
        $repo = $this->createMock(NotificationRepository::class);
        $repo->expects(self::once())->method('add')->with(7, 'Serial 3 cancelled', self::stringContains('2026-12-05'));

        (new InAppNotifier($repo))->handle(new AppointmentCancelled(self::appointment()));
    }

    public function testSmsNotifierTextsThePatientsPhone(): void
    {
        $users = $this->createStub(UserRepository::class);
        $users->method('findById')->willReturn(new User(7, 'Sinan', '01712345678', 'hash'));
        $sms = $this->createMock(SmsSender::class);   // stands in for the SMS provider (network)
        $sms->expects(self::once())->method('send')
            ->with('01712345678', self::stringContains('Serial 3 booked'));

        (new SmsNotifier($users, $sms))->handle(new AppointmentBooked(self::appointment()));
    }

    public function testSmsNotifierSkipsUnknownUsers(): void
    {
        $users = $this->createStub(UserRepository::class);
        $users->method('findById')->willReturn(null);
        $sms = $this->createMock(SmsSender::class);
        $sms->expects(self::never())->method('send');

        (new SmsNotifier($users, $sms))->handle(new AppointmentBooked(self::appointment()));
    }

    private static function appointment(): Appointment
    {
        return new Appointment(31, 7, 'D001', 'Dr. Test Rahman', '2026-12-05', 3, 'booked', 800, '09:30');
    }
}
