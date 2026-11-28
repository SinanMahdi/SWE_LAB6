<?php

declare(strict_types=1);

namespace HealthFinder\Directory;

final class Hospital
{
    public function __construct(
        public readonly string $id,
        public readonly string $name,
        public readonly string $division,
        public readonly string $district,
        public readonly string $address,
        public readonly string $contact,
        public readonly ?string $email,
        public readonly ?string $website,
    ) {
    }

    /** @return array<string, string|null> */
    public function toArray(): array
    {
        return [
            'id' => $this->id,
            'name' => $this->name,
            'division' => $this->division,
            'district' => $this->district,
            'address' => $this->address,
            'contact' => $this->contact,
            'email' => $this->email,
            'website' => $this->website,
        ];
    }
}
