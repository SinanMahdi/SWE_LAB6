<?php

declare(strict_types=1);

namespace HealthFinder\Appointments;

use DateTimeImmutable;
use HealthFinder\Directory\DoctorRepository;
use HealthFinder\Events\EventDispatcher;
use HealthFinder\Shared\BusinessRuleException;
use HealthFinder\Shared\Clock;
use HealthFinder\Shared\Input;
use HealthFinder\Shared\NotFoundException;
use HealthFinder\Shared\ValidationException;

final class AppointmentService
{
    public const BOOKING_WINDOW_DAYS = 30;

    public function __construct(
        private readonly DoctorRepository $doctors,
        private readonly AppointmentRepository $appointments,
        private readonly Clock $clock,
        private readonly EventDispatcher $events = new EventDispatcher(),
    ) {
    }

    /** @param array<string, mixed> $input doctorId, date (Y-m-d) */
    public function book(int $patientId, array $input): Appointment
    {
        $date = $this->parseDate($input['date'] ?? null);
        $doctor = $this->doctors->find(Input::string($input, 'doctorId'))
            ?? throw new NotFoundException('Doctor not found.');

        $now = $this->clock->now();
        $today = $now->setTime(0, 0);
        if ($date < $today) {
            throw new BusinessRuleException('DATE_IN_PAST', 'You cannot book a date that has passed.');
        }
        if ($date > $today->modify('+' . self::BOOKING_WINDOW_DAYS . ' days')) {
            throw new BusinessRuleException('TOO_FAR_AHEAD', 'Bookings open ' . self::BOOKING_WINDOW_DAYS . ' days in advance.');
        }
        $weekday = (int) $date->format('N');
        if (!$doctor->worksOn($weekday)) {
            throw new BusinessRuleException('CHAMBER_CLOSED', 'The doctor does not sit in the chamber on this day.');
        }
        if ($date == $today && $now->format('H:i') >= $doctor->schedule[$weekday][1]) {
            throw new BusinessRuleException('TOO_LATE_TODAY', "Today's chamber has already closed.");
        }

        $day = $date->format('Y-m-d');
        if ($this->appointments->existsActiveFor($patientId, $doctor->id, $day)) {
            throw new BusinessRuleException('ALREADY_BOOKED', 'You already have a serial with this doctor on this day.');
        }
        if ($this->appointments->countActive($doctor->id, $day) >= $doctor->dailyCapacity) {
            throw new BusinessRuleException('DAY_FULL', 'All serials for this day are taken.');
        }

        $saved = $this->appointments->add($patientId, $doctor->id, $day, $doctor->consultationFee);

        $appointment = new Appointment(
            $saved['id'], $patientId, $doctor->id, $doctor->name, $day, $saved['serial'],
            Appointment::BOOKED, $doctor->consultationFee,
            Appointment::reportingTime($doctor->schedule[$weekday][0], $saved['serial']),
        );
        $this->events->dispatch(new AppointmentBooked($appointment));

        return $appointment;
    }

    /**
     * Next open chamber days with free serials.
     *
     * @return list<array{date: string, weekday: int, start: string, end: string, remaining: int}>
     */
    public function availability(string $doctorId, int $days = 14): array
    {
        $doctor = $this->doctors->find($doctorId) ?? throw new NotFoundException('Doctor not found.');
        $now = $this->clock->now();
        $out = [];
        for ($i = 0; $i < $days; $i++) {
            $date = $now->setTime(0, 0)->modify("+{$i} days");
            $weekday = (int) $date->format('N');
            if (!$doctor->worksOn($weekday)) {
                continue;
            }
            [$start, $end] = $doctor->schedule[$weekday];
            if ($i === 0 && $now->format('H:i') >= $end) {
                continue;
            }
            $remaining = $doctor->dailyCapacity - $this->appointments->countActive($doctor->id, $date->format('Y-m-d'));
            if ($remaining > 0) {
                $out[] = ['date' => $date->format('Y-m-d'), 'weekday' => $weekday,
                    'start' => $start, 'end' => $end, 'remaining' => $remaining];
            }
        }

        return $out;
    }

    public function cancel(int $patientId, int $appointmentId): Appointment
    {
        $appointment = $this->ownedBy($patientId, $appointmentId);
        if (!$appointment->isActive()) {
            throw new BusinessRuleException('ALREADY_CANCELLED', 'This appointment is already cancelled.');
        }
        if ($appointment->date < $this->clock->now()->format('Y-m-d')) {
            throw new BusinessRuleException('TOO_LATE_TO_CANCEL', 'Past appointments cannot be cancelled.');
        }
        $this->appointments->updateStatus($appointment->id, Appointment::CANCELLED);
        $cancelled = $appointment->withStatus(Appointment::CANCELLED);
        $this->events->dispatch(new AppointmentCancelled($cancelled));

        return $cancelled;
    }

    /** @return list<Appointment> */
    public function forPatient(int $patientId): array
    {
        return $this->appointments->forPatient($patientId);
    }

    /** Patients only ever see their own records; others look like "not found". */
    public function ownedBy(int $patientId, int $appointmentId): Appointment
    {
        $appointment = $this->appointments->find($appointmentId);
        if ($appointment === null || $appointment->patientId !== $patientId) {
            throw new NotFoundException('Appointment not found.');
        }

        return $appointment;
    }

    private function parseDate(mixed $value): DateTimeImmutable
    {
        $date = is_string($value)
            ? DateTimeImmutable::createFromFormat('!Y-m-d', $value, $this->clock->now()->getTimezone())
            : false;
        if ($date === false || $date->format('Y-m-d') !== $value) {
            throw new ValidationException(['date' => 'Use a date like 2026-12-05.']);
        }

        return $date;
    }
}
