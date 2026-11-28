<?php

declare(strict_types=1);

namespace HealthFinder\Appointments;

/**
 * A serial in a doctor's chamber on one day. Bangladeshi chambers work by
 * serial number, so the patient gets a serial and an approximate reporting
 * time (chamber start + 15 minutes per patient ahead).
 */
final class Appointment
{
    public const SLOT_MINUTES = 15;

    public const BOOKED = 'booked';
    public const CONFIRMED = 'confirmed';
    public const CANCELLED = 'cancelled';

    public function __construct(
        public readonly int $id,
        public readonly int $patientId,
        public readonly string $doctorId,
        public readonly string $doctorName,
        public readonly string $date,
        public readonly int $serial,
        public readonly string $status,
        public readonly int $fee,
        public readonly ?string $reportingTime,
    ) {
    }

    public static function reportingTime(string $chamberStart, int $serial): string
    {
        [$h, $m] = array_map('intval', explode(':', $chamberStart));
        $minutes = $h * 60 + $m + ($serial - 1) * self::SLOT_MINUTES;

        return sprintf('%02d:%02d', intdiv($minutes, 60) % 24, $minutes % 60);
    }

    public function withStatus(string $status): self
    {
        return new self($this->id, $this->patientId, $this->doctorId, $this->doctorName,
            $this->date, $this->serial, $status, $this->fee, $this->reportingTime);
    }

    public function isActive(): bool
    {
        return $this->status !== self::CANCELLED;
    }

    /** @return array<string, int|string|null> */
    public function toArray(): array
    {
        return [
            'id' => $this->id,
            'doctorId' => $this->doctorId,
            'doctorName' => $this->doctorName,
            'date' => $this->date,
            'serial' => $this->serial,
            'reportingTime' => $this->reportingTime,
            'status' => $this->status,
            'fee' => $this->fee,
        ];
    }
}
