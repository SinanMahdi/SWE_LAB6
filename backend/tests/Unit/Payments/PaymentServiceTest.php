<?php

declare(strict_types=1);

namespace HealthFinder\Tests\Unit\Payments;

use HealthFinder\Appointments\Appointment;
use HealthFinder\Appointments\AppointmentRepository;
use HealthFinder\Payments\FollowUpFee;
use HealthFinder\Payments\Payment;
use HealthFinder\Payments\PaymentGateway;
use HealthFinder\Payments\PaymentGatewayFactory;
use HealthFinder\Payments\PaymentRepository;
use HealthFinder\Payments\PaymentRequest;
use HealthFinder\Payments\PaymentResult;
use HealthFinder\Payments\PaymentService;
use HealthFinder\Payments\StandardFee;
use HealthFinder\Shared\BusinessRuleException;
use HealthFinder\Shared\NotFoundException;
use HealthFinder\Tests\Support\FixedClock;
use PHPUnit\Framework\MockObject\MockObject;
use PHPUnit\Framework\TestCase;

final class PaymentServiceTest extends TestCase
{
    private AppointmentRepository&MockObject $appointments;
    private PaymentRepository&MockObject $payments;
    private PaymentGateway&MockObject $gateway;
    private PaymentService $service;

    protected function setUp(): void
    {
        $this->appointments = $this->createMock(AppointmentRepository::class);
        $this->payments = $this->createMock(PaymentRepository::class);
        $this->gateway = $this->createMock(PaymentGateway::class);
        $factory = new PaymentGatewayFactory();
        $factory->register('bkash', fn () => $this->gateway);   // the mock goes in through the factory
        $this->service = new PaymentService($this->appointments, $this->payments, $factory, new FixedClock('2026-12-01 10:00'));
        $this->payments->method('record')->willReturnCallback(
            fn (int $appointmentId, string $method, int $amount, string $status, ?string $ref, string $policy) =>
                new Payment(5, $appointmentId, $method, $amount, $status, $ref, $policy)
        );
    }

    public function testFeeStrategiesComputeTheAmount(): void
    {
        self::assertSame(80000, (new StandardFee())->amountPoisha(800));
        self::assertSame(40000, (new FollowUpFee())->amountPoisha(800));
        self::assertSame(37550, (new FollowUpFee())->amountPoisha(751), 'odd fees stay exact');
    }

    public function testFirstVisitPaysTheStandardFeeAndConfirmsTheSerial(): void
    {
        $this->appointments->method('find')->willReturn(self::appointment('booked'));
        $this->payments->method('hasPaidVisit')->willReturn(false);
        $this->gateway->expects(self::once())->method('charge')
            ->with(self::callback(fn (PaymentRequest $r) => $r->amountPoisha === 80000 && $r->invoice === 'HF-31'))
            ->willReturn(PaymentResult::paid('TRX9'));
        $this->appointments->expects(self::once())->method('updateStatus')->with(31, 'confirmed');

        $payment = $this->service->pay(7, 31, ['method' => 'bkash', 'wallet' => '01712345678']);

        self::assertSame('paid', $payment->status);
        self::assertSame('standard', $payment->policy);
    }

    public function testRepeatVisitWithin30DaysPaysHalfAsFollowUp(): void
    {
        $this->appointments->method('find')->willReturn(self::appointment('booked'));
        $this->payments->expects(self::once())->method('hasPaidVisit')
            ->with(7, 'D001', '2026-11-05', '2026-12-04')
            ->willReturn(true);

        $quote = $this->service->quote(7, 31);

        self::assertSame(['policy' => 'follow_up', 'amountPoisha' => 40000], $quote);
    }

    public function testCancelledOrAlreadyPaidSerialsCannotBePaid(): void
    {
        $this->appointments->method('find')->willReturnOnConsecutiveCalls(
            self::appointment('cancelled'),
            self::appointment('confirmed'),
        );
        $this->gateway->expects(self::never())->method('charge');

        foreach (['NOT_PAYABLE', 'ALREADY_PAID'] as $rule) {
            try {
                $this->service->pay(7, 31, ['method' => 'bkash']);
                self::fail("Expected {$rule}");
            } catch (BusinessRuleException $e) {
                self::assertSame($rule, $e->rule);
            }
        }
    }

    public function testDeclinedPaymentIsRecordedAndSerialStaysUnpaid(): void
    {
        $this->appointments->method('find')->willReturn(self::appointment('booked'));
        $this->gateway->method('charge')->willReturn(PaymentResult::declined('Insufficient Balance'));
        $this->payments->expects(self::once())->method('record')->with(31, 'bkash', 80000, 'declined')
            ->willReturn(new Payment(5, 31, 'bkash', 80000, 'declined', null, 'standard'));
        $this->appointments->expects(self::never())->method('updateStatus');

        try {
            $this->service->pay(7, 31, ['method' => 'bkash', 'wallet' => '01700000000']);
            self::fail('Expected PAYMENT_DECLINED');
        } catch (BusinessRuleException $e) {
            self::assertSame('PAYMENT_DECLINED', $e->rule);
            self::assertSame('Insufficient Balance', $e->getMessage());
        }
    }

    public function testPatientsCannotPayForOtherPatientsSerials(): void
    {
        $this->appointments->method('find')->willReturn(self::appointment('booked', patient: 99));

        $this->expectException(NotFoundException::class);
        $this->service->pay(7, 31, ['method' => 'bkash']);
    }

    private static function appointment(string $status, int $patient = 7): Appointment
    {
        return new Appointment(31, $patient, 'D001', 'Dr. Test Rahman', '2026-12-05', 3, $status, 800, '09:30');
    }
}
