<?php

declare(strict_types=1);

namespace HealthFinder\Tests\Unit\Payments;

use HealthFinder\Appointments\Appointment;
use HealthFinder\Appointments\AppointmentRepository;
use HealthFinder\Events\EventDispatcher;
use HealthFinder\Events\EventListener;
use HealthFinder\Notifications\MessageText;
use HealthFinder\Payments\Payment;
use HealthFinder\Payments\PaymentCompleted;
use HealthFinder\Payments\PaymentGateway;
use HealthFinder\Payments\PaymentGatewayFactory;
use HealthFinder\Payments\PaymentRepository;
use HealthFinder\Payments\PaymentResult;
use HealthFinder\Payments\PaymentService;
use HealthFinder\Tests\Support\FixedClock;
use PHPUnit\Framework\TestCase;

/** Adding a "payment received" message needs a new event, not a new notifier. */
final class PaymentEventsTest extends TestCase
{
    public function testSuccessfulPaymentPublishesPaymentCompleted(): void
    {
        $appointment = new Appointment(31, 7, 'D001', 'Dr. Test Rahman', '2026-12-05', 3, 'booked', 800, '09:30');
        $appointments = $this->createStub(AppointmentRepository::class);
        $appointments->method('find')->willReturn($appointment);
        $payments = $this->createStub(PaymentRepository::class);
        $payments->method('record')->willReturn(new Payment(5, 31, 'bkash', 80000, 'paid', 'TRX9', 'standard'));
        $gateway = $this->createStub(PaymentGateway::class);
        $gateway->method('charge')->willReturn(PaymentResult::paid('TRX9'));
        $factory = new PaymentGatewayFactory();
        $factory->register('bkash', fn () => $gateway);

        $received = null;
        $listener = $this->createMock(EventListener::class);
        $listener->expects(self::once())->method('handle')
            ->willReturnCallback(function ($event) use (&$received): void {
                $received = $event;
            });
        $events = new EventDispatcher();
        $events->subscribe('payment.completed', $listener);

        (new PaymentService($appointments, $payments, $factory, new FixedClock('2026-12-01 10:00'), $events))
            ->pay(7, 31, ['method' => 'bkash', 'wallet' => '01712345678']);

        self::assertInstanceOf(PaymentCompleted::class, $received);
        self::assertSame(80000, $received->payment->amountPoisha);
    }

    public function testPaymentMessageIsWordedForThePatient(): void
    {
        $event = new PaymentCompleted(
            new Appointment(31, 7, 'D001', 'Dr. Test Rahman', '2026-12-05', 3, 'confirmed', 800, '09:30'),
            new Payment(5, 31, 'bkash', 80000, 'paid', 'TRX9', 'standard'),
        );

        self::assertSame(
            [7, 'Payment received', 'Tk 800.00 paid by bkash for serial 3 with Dr. Test Rahman (ref TRX9).'],
            MessageText::for($event),
        );
    }
}
