<?php

declare(strict_types=1);

namespace HealthFinder\Payments;

use DateTimeImmutable;
use HealthFinder\Appointments\Appointment;
use HealthFinder\Appointments\AppointmentRepository;
use HealthFinder\Events\EventDispatcher;
use HealthFinder\Shared\BusinessRuleException;
use HealthFinder\Shared\Clock;
use HealthFinder\Shared\Input;
use HealthFinder\Shared\NotFoundException;

final class PaymentService
{
    public function __construct(
        private readonly AppointmentRepository $appointments,
        private readonly PaymentRepository $payments,
        private readonly PaymentGatewayFactory $gateways,
        private readonly Clock $clock,
        private readonly EventDispatcher $events = new EventDispatcher(),
    ) {
    }

    /** @return array{policy: string, amountPoisha: int} */
    public function quote(int $patientId, int $appointmentId): array
    {
        $appointment = $this->ownedBy($patientId, $appointmentId);
        $policy = $this->policyFor($appointment);

        return ['policy' => $policy->name(), 'amountPoisha' => $policy->amountPoisha($appointment->fee)];
    }

    /** @param array<string, mixed> $input method + method-specific details */
    public function pay(int $patientId, int $appointmentId, array $input): Payment
    {
        $appointment = $this->ownedBy($patientId, $appointmentId);
        if ($appointment->status === Appointment::CANCELLED) {
            throw new BusinessRuleException('NOT_PAYABLE', 'A cancelled serial cannot be paid.');
        }
        if ($appointment->status === Appointment::CONFIRMED) {
            throw new BusinessRuleException('ALREADY_PAID', 'This serial is already paid or confirmed.');
        }

        $method = Input::string($input, 'method');
        foreach (['wallet', 'cardNumber'] as $detail) {
            Input::string($input, $detail); // contract: text when given, even if this method ignores it
        }
        $gateway = $this->gateways->create($method);
        $policy = $this->policyFor($appointment);
        $amount = $policy->amountPoisha($appointment->fee);

        $result = $gateway->charge(new PaymentRequest($amount, 'HF-' . $appointment->id, $input));
        $payment = $this->payments->record($appointment->id, $method, $amount, $result->status, $result->reference, $policy->name());

        if ($result->status === 'declined') {
            throw new BusinessRuleException('PAYMENT_DECLINED', $result->message ?? 'Payment was declined.');
        }
        $this->appointments->updateStatus($appointment->id, Appointment::CONFIRMED);
        if ($result->status === 'paid') {
            $this->events->dispatch(new PaymentCompleted($appointment->withStatus(Appointment::CONFIRMED), $payment));
        }

        return $payment;
    }

    /** Chooses the fee strategy for this visit. */
    private function policyFor(Appointment $appointment): FeePolicy
    {
        $visit = new DateTimeImmutable($appointment->date);
        $isFollowUp = $this->payments->hasPaidVisit(
            $appointment->patientId,
            $appointment->doctorId,
            $visit->modify('-' . FollowUpFee::WINDOW_DAYS . ' days')->format('Y-m-d'),
            $visit->modify('-1 day')->format('Y-m-d'),
        );

        return $isFollowUp ? new FollowUpFee() : new StandardFee();
    }

    private function ownedBy(int $patientId, int $appointmentId): Appointment
    {
        $appointment = $this->appointments->find($appointmentId);
        if ($appointment === null || $appointment->patientId !== $patientId) {
            throw new NotFoundException('Appointment not found.');
        }

        return $appointment;
    }
}
