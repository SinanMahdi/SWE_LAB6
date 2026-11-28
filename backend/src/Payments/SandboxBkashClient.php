<?php

declare(strict_types=1);

namespace HealthFinder\Payments;

/**
 * Offline stand-in for bKash used in development, CI and the live demo.
 * Wallet 01700000000 simulates "Insufficient Balance"; every other valid
 * wallet succeeds. No network call, no real money.
 */
final class SandboxBkashClient implements BkashClient
{
    public const POOR_WALLET = '01700000000';

    /** @var array<string, string> paymentID => wallet */
    private array $pending = [];

    public function createPayment(array $payload): array
    {
        $id = 'SBX' . strtoupper(bin2hex(random_bytes(6)));
        $this->pending[$id] = $payload['payerReference'];

        return ['statusCode' => '0000', 'statusMessage' => 'Successful', 'paymentID' => $id];
    }

    public function executePayment(string $paymentId): array
    {
        if (($this->pending[$paymentId] ?? null) === self::POOR_WALLET) {
            return ['statusCode' => '2023', 'statusMessage' => 'Insufficient Balance'];
        }

        return [
            'statusCode' => '0000',
            'statusMessage' => 'Successful',
            'transactionStatus' => 'Completed',
            'trxID' => 'TRX' . strtoupper(bin2hex(random_bytes(4))),
        ];
    }
}
