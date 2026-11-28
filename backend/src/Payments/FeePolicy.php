<?php

declare(strict_types=1);

namespace HealthFinder\Payments;

/**
 * Strategy: one way of turning a doctor's consultation fee into the amount
 * a patient pays. New pricing rules (e.g. a senior-citizen discount) are new
 * classes; PaymentService does not change.
 */
interface FeePolicy
{
    public function name(): string;

    /**
     * @param int $consultationFee whole taka
     * @return int amount to charge in poisha
     */
    public function amountPoisha(int $consultationFee): int;
}
