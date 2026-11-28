<?php

declare(strict_types=1);

namespace HealthFinder\Payments;

use Closure;
use HealthFinder\Shared\ValidationException;

/**
 * Factory Method (parameterised): turns the method the patient picked
 * ("bkash", "card", "cash") into a PaymentGateway object. Adding a provider
 * means registering one more creator in the composition root; neither this
 * class nor PaymentService changes.
 */
final class PaymentGatewayFactory
{
    /** @var array<string, Closure(): PaymentGateway> */
    private array $creators = [];

    /** Gateways used in development, CI and the demo: no real money moves. */
    public static function sandbox(): self
    {
        $factory = new self();
        $factory->register('bkash', fn () => new BkashGatewayAdapter(new SandboxBkashClient()));
        $factory->register('card', fn () => new SandboxCardGateway());
        $factory->register('cash', fn () => new CashAtChamberGateway());

        return $factory;
    }

    /** @param callable(): PaymentGateway $creator */
    public function register(string $method, callable $creator): void
    {
        $this->creators[$method] = Closure::fromCallable($creator);
    }

    public function create(string $method): PaymentGateway
    {
        $creator = $this->creators[$method]
            ?? throw new ValidationException(['method' => 'Choose one of: ' . implode(', ', $this->methods()) . '.']);

        return $creator();
    }

    /** @return list<string> */
    public function methods(): array
    {
        return array_keys($this->creators);
    }
}
