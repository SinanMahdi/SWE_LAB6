<?php

declare(strict_types=1);

namespace HealthFinder\Appointments;

use PDO;
use PDOException;
use RuntimeException;

final class PdoAppointmentRepository implements AppointmentRepository
{
    private const SELECT = "SELECT a.*, d.name AS doctor_name, TIME_FORMAT(s.start_time, '%H:%i') AS chamber_start
        FROM appointments a
        JOIN doctors d ON d.id = a.doctor_id
        LEFT JOIN doctor_schedules s ON s.doctor_id = a.doctor_id AND s.weekday = WEEKDAY(a.appointment_date) + 1";

    public function __construct(private readonly PDO $pdo)
    {
    }

    public function countActive(string $doctorId, string $date): int
    {
        $stmt = $this->pdo->prepare(
            "SELECT COUNT(*) FROM appointments WHERE doctor_id = ? AND appointment_date = ? AND status <> 'cancelled'"
        );
        $stmt->execute([$doctorId, $date]);

        return (int) $stmt->fetchColumn();
    }

    public function existsActiveFor(int $patientId, string $doctorId, string $date): bool
    {
        $stmt = $this->pdo->prepare(
            "SELECT 1 FROM appointments
             WHERE patient_id = ? AND doctor_id = ? AND appointment_date = ? AND status <> 'cancelled' LIMIT 1"
        );
        $stmt->execute([$patientId, $doctorId, $date]);

        return $stmt->fetchColumn() !== false;
    }

    public function add(int $patientId, string $doctorId, string $date, int $fee): array
    {
        // Serial numbers are never reused, so a cancelled serial stays a gap.
        // The unique key settles a race between two bookings: retry once.
        for ($attempt = 1; ; $attempt++) {
            try {
                $next = $this->pdo->prepare(
                    'SELECT COALESCE(MAX(serial), 0) + 1 FROM appointments WHERE doctor_id = ? AND appointment_date = ?'
                );
                $next->execute([$doctorId, $date]);
                $serial = (int) $next->fetchColumn();

                $this->pdo->prepare(
                    'INSERT INTO appointments (patient_id, doctor_id, appointment_date, serial, fee) VALUES (?, ?, ?, ?, ?)'
                )->execute([$patientId, $doctorId, $date, $serial, $fee]);

                return ['id' => (int) $this->pdo->lastInsertId(), 'serial' => $serial];
            } catch (PDOException $e) {
                if ($attempt >= 3 || ($e->errorInfo[1] ?? null) !== 1062) {
                    throw new RuntimeException('Could not store the appointment.', 0, $e);
                }
            }
        }
    }

    public function find(int $id): ?Appointment
    {
        $stmt = $this->pdo->prepare(self::SELECT . ' WHERE a.id = ?');
        $stmt->execute([$id]);
        $row = $stmt->fetch();

        return $row === false ? null : $this->hydrate($row);
    }

    public function forPatient(int $patientId): array
    {
        $stmt = $this->pdo->prepare(self::SELECT . ' WHERE a.patient_id = ? ORDER BY a.appointment_date DESC, a.serial');
        $stmt->execute([$patientId]);

        return array_map($this->hydrate(...), $stmt->fetchAll());
    }

    public function updateStatus(int $id, string $status): void
    {
        $this->pdo->prepare('UPDATE appointments SET status = ? WHERE id = ?')->execute([$status, $id]);
    }

    /** @param array<string, mixed> $row */
    private function hydrate(array $row): Appointment
    {
        $serial = (int) $row['serial'];

        return new Appointment(
            (int) $row['id'], (int) $row['patient_id'], $row['doctor_id'], $row['doctor_name'],
            $row['appointment_date'], $serial, $row['status'], (int) $row['fee'],
            $row['chamber_start'] === null ? null : Appointment::reportingTime($row['chamber_start'], $serial),
        );
    }
}
