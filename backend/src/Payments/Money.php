<?php

declare(strict_types=1);

namespace HealthFinder\Payments;

/**
 * Money is kept in poisha (1 taka = 100 poisha) as an integer everywhere,
 * so there is no float rounding. Only gateways turn it into text.
 */
final class Money
{
    public static function fromTaka(int $taka): int
    {
        return $taka * 100;
    }

    /** 100000 -> "1000.00" (no thousands separator, two decimals). */
    public static function format(int $poisha): string
    {
        return sprintf('%d.%02d', intdiv($poisha, 100), $poisha % 100);
    }
}
