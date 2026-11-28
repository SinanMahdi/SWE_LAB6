<?php

declare(strict_types=1);

namespace HealthFinder\Auth;

final class User
{
    public function __construct(
        public readonly int $id,
        public readonly string $name,
        public readonly string $phone,
        public readonly string $passwordHash,
    ) {
    }

    /** @return array{id: int, name: string, phone: string} never includes the hash */
    public function toArray(): array
    {
        return ['id' => $this->id, 'name' => $this->name, 'phone' => $this->phone];
    }
}
