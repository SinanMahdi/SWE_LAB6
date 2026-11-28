<?php

declare(strict_types=1);

namespace HealthFinder\Payments;

/** Common practice in Bangladesh: a follow-up within 30 days costs half. */
final class FollowUpFee implements FeePolicy
{
    public const WINDOW_DAYS = 30;

    public function name(): string
    {
        return 'follow_up';
    }

    public function amountPoisha(int $consultationFee): int
    {
        return intdiv(Money::fromTaka($consultationFee), 2);
    }
}
