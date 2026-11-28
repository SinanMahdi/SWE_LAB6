<?php

declare(strict_types=1);

namespace HealthFinder\Payments;

final class Payment
{
    public function __construct(
        public readonly int $id,
        public readonly int $appointmentId,
        public readonly string $method,
        public readonly int $amountPoisha,
        public readonly string $status,
        public readonly ?string $reference,
        public readonly string $policy,
    ) {
    }

    /** @return array<string, int|string|null> */
    public function toArray(): array
    {
        return [
            'id' => $this->id,
            'appointmentId' => $this->appointmentId,
            'method' => $this->method,
            'amountPoisha' => $this->amountPoisha,
            'status' => $this->status,
            'reference' => $this->reference,
            'policy' => $this->policy,
        ];
    }
}
