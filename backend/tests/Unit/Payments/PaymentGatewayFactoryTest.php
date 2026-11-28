<?php

declare(strict_types=1);

namespace HealthFinder\Tests\Unit\Payments;

use HealthFinder\Payments\BkashGatewayAdapter;
use HealthFinder\Payments\CashAtChamberGateway;
use HealthFinder\Payments\PaymentGateway;
use HealthFinder\Payments\PaymentGatewayFactory;
use HealthFinder\Payments\PaymentRequest;
use HealthFinder\Payments\PaymentResult;
use HealthFinder\Payments\SandboxCardGateway;
use HealthFinder\Shared\ValidationException;
use PHPUnit\Framework\TestCase;

final class PaymentGatewayFactoryTest extends TestCase
{
    public function testSandboxFactoryCreatesOneGatewayPerMethod(): void
    {
        $factory = PaymentGatewayFactory::sandbox();

        self::assertInstanceOf(BkashGatewayAdapter::class, $factory->create('bkash'));
        self::assertInstanceOf(SandboxCardGateway::class, $factory->create('card'));
        self::assertInstanceOf(CashAtChamberGateway::class, $factory->create('cash'));
        self::assertSame(['bkash', 'card', 'cash'], $factory->methods());
    }

    public function testUnknownMethodIsAValidationError(): void
    {
        $this->expectException(ValidationException::class);
        PaymentGatewayFactory::sandbox()->create('bitcoin');
    }

    public function testNewMethodCanBeAddedWithoutChangingTheFactory(): void
    {
        $nagad = new class implements PaymentGateway {
            public function charge(PaymentRequest $request): PaymentResult
            {
                return PaymentResult::paid('NGD-1');
            }
        };
        $factory = PaymentGatewayFactory::sandbox();
        $factory->register('nagad', fn () => $nagad);

        self::assertSame($nagad, $factory->create('nagad'));
    }

    public function testCardSandboxChecksTheLuhnDigitAndKeepsOnlyLastFour(): void
    {
        $card = new SandboxCardGateway();

        $ok = $card->charge(new PaymentRequest(500.0, 'HF-1', ['cardNumber' => '4242 4242 4242 4242']));
        $declined = $card->charge(new PaymentRequest(500.0, 'HF-1', ['cardNumber' => '4000000000000002']));

        self::assertSame('paid', $ok->status);
        self::assertStringEndsWith('4242', (string) $ok->reference);
        self::assertSame('declined', $declined->status);

        $this->expectException(ValidationException::class);
        $card->charge(new PaymentRequest(500.0, 'HF-1', ['cardNumber' => '4242424242424241']));
    }

    public function testCashIsPendingUntilPaidAtTheChamber(): void
    {
        self::assertSame('pending', (new CashAtChamberGateway())->charge(new PaymentRequest(500.0, 'HF-1', []))->status);
    }
}
