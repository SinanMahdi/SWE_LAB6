<?php

declare(strict_types=1);

namespace HealthFinder\Tests\Unit\Payments;

use HealthFinder\Payments\Money;
use PHPUnit\Framework\Attributes\TestWith;
use PHPUnit\Framework\TestCase;

final class MoneyTest extends TestCase
{
    #[TestWith([50000, '500.00'])]
    #[TestWith([100000, '1000.00'])]
    #[TestWith([37550, '375.50'])]
    #[TestWith([5, '0.05'])]
    #[TestWith([123456789, '1234567.89'])]
    public function testFormatsPoishaAsPlainTwoDecimalTaka(int $poisha, string $text): void
    {
        self::assertSame($text, Money::format($poisha));
    }

    public function testTakaToPoisha(): void
    {
        self::assertSame(80000, Money::fromTaka(800));
    }
}
