<?php

declare(strict_types=1);

namespace HealthFinder\Tests\Unit\Payments;

use HealthFinder\Payments\BkashClient;
use HealthFinder\Payments\BkashGatewayAdapter;
use HealthFinder\Payments\PaymentRequest;
use HealthFinder\Shared\ValidationException;
use PHPUnit\Framework\MockObject\MockObject;
use PHPUnit\Framework\TestCase;

/**
 * BkashClient stands for bKash's HTTP API, so it is mocked: no network.
 */
final class BkashGatewayAdapterTest extends TestCase
{
    private BkashClient&MockObject $client;

    protected function setUp(): void
    {
        $this->client = $this->createMock(BkashClient::class);
    }

    public function testTranslatesOneChargeIntoBkashCreateAndExecuteCalls(): void
    {
        $this->client->expects(self::once())->method('createPayment')
            ->with([
                'mode' => '0011',
                'payerReference' => '01712345678',
                'amount' => '500.00',
                'currency' => 'BDT',
                'intent' => 'sale',
                'merchantInvoiceNumber' => 'HF-31',
            ])
            ->willReturn(['statusCode' => '0000', 'paymentID' => 'PAY123']);
        $this->client->expects(self::once())->method('executePayment')->with('PAY123')
            ->willReturn(['statusCode' => '0000', 'transactionStatus' => 'Completed', 'trxID' => 'TRX9']);

        $result = (new BkashGatewayAdapter($this->client))
            ->charge(new PaymentRequest(50000, 'HF-31', ['wallet' => '01712345678']));

        self::assertSame('paid', $result->status);
        self::assertSame('TRX9', $result->reference);
    }

    public function testFeesOfOneThousandTakaOrMoreAreSentWithoutThousandsSeparator(): void
    {
        // Review feedback on the payments PR: bKash expects "1000.00", not "1,000.00".
        $this->client->expects(self::once())->method('createPayment')
            ->with(self::callback(fn (array $payload) => $payload['amount'] === '1000.00'))
            ->willReturn(['statusCode' => '0000', 'paymentID' => 'PAY1']);
        $this->client->method('executePayment')
            ->willReturn(['statusCode' => '0000', 'transactionStatus' => 'Completed', 'trxID' => 'TRX1']);

        (new BkashGatewayAdapter($this->client))
            ->charge(new PaymentRequest(100000, 'HF-1', ['wallet' => '01712345678']));
    }

    public function testFailedExecutionBecomesADeclinedResult(): void
    {
        $this->client->method('createPayment')->willReturn(['statusCode' => '0000', 'paymentID' => 'PAY1']);
        $this->client->method('executePayment')
            ->willReturn(['statusCode' => '2023', 'statusMessage' => 'Insufficient Balance']);

        $result = (new BkashGatewayAdapter($this->client))
            ->charge(new PaymentRequest(50000, 'HF-1', ['wallet' => '01700000000']));

        self::assertSame('declined', $result->status);
        self::assertSame('Insufficient Balance', $result->message);
    }

    public function testRejectedCreateIsDeclinedWithoutExecuting(): void
    {
        $this->client->method('createPayment')->willReturn(['statusCode' => '2001', 'statusMessage' => 'Invalid App Key']);
        $this->client->expects(self::never())->method('executePayment');

        $result = (new BkashGatewayAdapter($this->client))
            ->charge(new PaymentRequest(50000, 'HF-1', ['wallet' => '01712345678']));

        self::assertSame('declined', $result->status);
    }

    public function testWalletNumberIsValidatedBeforeCallingBkash(): void
    {
        $this->client->expects(self::never())->method('createPayment');

        $this->expectException(ValidationException::class);
        (new BkashGatewayAdapter($this->client))->charge(new PaymentRequest(50000, 'HF-1', ['wallet' => '123']));
    }
}
