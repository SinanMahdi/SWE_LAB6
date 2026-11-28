<?php

declare(strict_types=1);

namespace HealthFinder\Payments;

/** Keeps the serial and records that the fee will be paid in cash. */
final class CashAtChamberGateway implements PaymentGateway
{
    public function charge(PaymentRequest $request): PaymentResult
    {
        return PaymentResult::pending('Pay the fee at the chamber reception.');
    }
}
