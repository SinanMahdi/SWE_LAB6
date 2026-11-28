<?php

declare(strict_types=1);

namespace HealthFinder\Payments;

/** The one interface PaymentService knows; every provider hides behind it. */
interface PaymentGateway
{
    public function charge(PaymentRequest $request): PaymentResult;
}
