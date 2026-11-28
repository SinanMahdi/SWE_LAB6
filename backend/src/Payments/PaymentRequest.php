<?php

declare(strict_types=1);

namespace HealthFinder\Payments;

final class PaymentRequest
{
    /** @param array<string, mixed> $details method-specific input (wallet, cardNumber) */
    public function __construct(
        public readonly float $amount,
        public readonly string $invoice,
        public readonly array $details,
    ) {
    }
}
