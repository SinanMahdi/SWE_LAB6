<?php

declare(strict_types=1);

namespace HealthFinder\Directory;

final class Doctor
{
    /**
     * @param array<int, array{0: string, 1: string}> $schedule ISO weekday (1 = Mon ... 7 = Sun) => [start, end] as HH:MM
     */
    public function __construct(
        public readonly string $id,
        public readonly string $name,
        public readonly string $division,
        public readonly string $district,
        public readonly string $speciality,
        public readonly string $contact,
        public readonly string $degrees,
        public readonly string $chamberDetails,
        public readonly int $consultationFee,
        public readonly int $dailyCapacity,
        public readonly array $schedule,
    ) {
    }

    public function worksOn(int $isoWeekday): bool
    {
        return isset($this->schedule[$isoWeekday]);
    }

    /** @return array<string, mixed> */
    public function toArray(): array
    {
        $schedule = [];
        foreach ($this->schedule as $day => [$start, $end]) {
            $schedule[] = ['weekday' => $day, 'start' => $start, 'end' => $end];
        }

        return [
            'id' => $this->id,
            'name' => $this->name,
            'division' => $this->division,
            'district' => $this->district,
            'speciality' => $this->speciality,
            'contact' => $this->contact,
            'degrees' => $this->degrees,
            'chamberDetails' => $this->chamberDetails,
            'consultationFee' => $this->consultationFee,
            'dailyCapacity' => $this->dailyCapacity,
            'schedule' => $schedule,
        ];
    }
}
