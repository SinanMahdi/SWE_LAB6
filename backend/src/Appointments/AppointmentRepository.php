<?php

declare(strict_types=1);

namespace HealthFinder\Appointments;

interface AppointmentRepository
{
    /** Number of non-cancelled serials for a doctor on a date (Y-m-d). */
    public function countActive(string $doctorId, string $date): int;

    public function existsActiveFor(int $patientId, string $doctorId, string $date): bool;

    /**
     * Stores a booking with the next free serial for that doctor and day.
     *
     * @return array{id: int, serial: int}
     */
    public function add(int $patientId, string $doctorId, string $date, int $fee): array;

    public function find(int $id): ?Appointment;

    /** @return list<Appointment> newest date first */
    public function forPatient(int $patientId): array;

    public function updateStatus(int $id, string $status): void;
}
