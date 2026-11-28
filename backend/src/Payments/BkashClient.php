<?php

declare(strict_types=1);

namespace HealthFinder\Payments;

/**
 * Shape of bKash's tokenized-checkout API (create, then execute). The real
 * client would call bKash over HTTPS with an app key and grant token; the
 * project ships SandboxBkashClient instead. Field names follow bKash's docs.
 */
interface BkashClient
{
    /**
     * @param array<string, string> $payload mode, payerReference, amount, currency, intent, merchantInvoiceNumber
     * @return array<string, string> statusCode ("0000" = success), paymentID, statusMessage
     */
    public function createPayment(array $payload): array;

    /** @return array<string, string> statusCode, transactionStatus, trxID, statusMessage */
    public function executePayment(string $paymentId): array;
}
