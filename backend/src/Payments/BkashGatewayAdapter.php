<?php

declare(strict_types=1);

namespace HealthFinder\Payments;

use HealthFinder\Auth\AuthService;
use HealthFinder\Shared\Input;
use HealthFinder\Shared\ValidationException;

/**
 * Adapter: bKash speaks "createPayment + executePayment" with its own
 * field names and status codes; the rest of HealthFinder speaks
 * PaymentGateway::charge(). This class translates between the two.
 */
final class BkashGatewayAdapter implements PaymentGateway
{
    private const OK = '0000';

    public function __construct(private readonly BkashClient $client)
    {
    }

    public function charge(PaymentRequest $request): PaymentResult
    {
        $wallet = Input::string($request->details, 'wallet');
        if (!AuthService::isBangladeshMobile($wallet)) {
            throw new ValidationException(['wallet' => 'Enter the 11-digit bKash wallet number.']);
        }

        $created = $this->client->createPayment([
            'mode' => '0011',
            'payerReference' => $wallet,
            'amount' => Money::format($request->amountPoisha),
            'currency' => 'BDT',
            'intent' => 'sale',
            'merchantInvoiceNumber' => $request->invoice,
        ]);
        if (($created['statusCode'] ?? '') !== self::OK) {
            return PaymentResult::declined($created['statusMessage'] ?? 'bKash could not start the payment.');
        }

        $executed = $this->client->executePayment($created['paymentID']);
        if (($executed['statusCode'] ?? '') === self::OK && ($executed['transactionStatus'] ?? '') === 'Completed') {
            return PaymentResult::paid($executed['trxID']);
        }

        return PaymentResult::declined($executed['statusMessage'] ?? 'bKash declined the payment.');
    }
}
