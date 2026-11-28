<?php

declare(strict_types=1);

namespace HealthFinder\Payments;

final class PaymentResult
{
    private function __construct(
        public readonly string $status,
        public readonly ?string $reference,
        public readonly ?string $message,
    ) {
    }

    public static function paid(string $reference): self
    {
        return new self('paid', $reference, null);
    }

    /** Money will be collected later (e.g. cash at the chamber). */
    public static function pending(string $message): self
    {
        return new self('pending', null, $message);
    }

    public static function declined(string $message): self
    {
        return new self('declined', null, $message);
    }
}
