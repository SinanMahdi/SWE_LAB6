<?php

declare(strict_types=1);

namespace HealthFinder\Payments;

final class StandardFee implements FeePolicy
{
    public function name(): string
    {
        return 'standard';
    }

    public function amount(int $consultationFee): float
    {
        return (float) $consultationFee;
    }
}
