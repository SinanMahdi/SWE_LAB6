<?php

declare(strict_types=1);

namespace HealthFinder\Payments;

use HealthFinder\Shared\Input;
use HealthFinder\Shared\ValidationException;

/**
 * Test card gateway. It checks the Luhn digit, declines the well-known test
 * number 4000 0000 0000 0002 and never stores more than the last 4 digits.
 * A production build would use a hosted payment page instead (PCI DSS).
 */
final class SandboxCardGateway implements PaymentGateway
{
    public const DECLINED_CARD = '4000000000000002';

    public function charge(PaymentRequest $request): PaymentResult
    {
        $number = preg_replace('/\D/', '', Input::string($request->details, 'cardNumber')) ?? '';
        if (strlen($number) < 12 || strlen($number) > 19 || !self::luhn($number)) {
            throw new ValidationException(['cardNumber' => 'Card number is not valid.']);
        }
        if ($number === self::DECLINED_CARD) {
            return PaymentResult::declined('The card was declined.');
        }

        return PaymentResult::paid('CARD-' . substr($number, -4));
    }

    public static function luhn(string $digits): bool
    {
        $sum = 0;
        $double = false;
        for ($i = strlen($digits) - 1; $i >= 0; $i--) {
            $d = (int) $digits[$i];
            if ($double) {
                $d *= 2;
                if ($d > 9) {
                    $d -= 9;
                }
            }
            $sum += $d;
            $double = !$double;
        }

        return $sum % 10 === 0;
    }
}
