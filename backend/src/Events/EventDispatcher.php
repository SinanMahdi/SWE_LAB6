<?php

declare(strict_types=1);

namespace HealthFinder\Events;

use Closure;
use Throwable;

/**
 * Observer pattern, Subject side. Services publish events; listeners
 * (notifiers, audit log, ...) subscribe in the composition root. A new
 * reaction to an event is a new listener; the publishing service is never
 * edited. One broken listener (e.g. SMS provider down) cannot stop the
 * others or fail the booking.
 */
final class EventDispatcher
{
    /** @var array<string, list<EventListener>> */
    private array $listeners = [];

    /** @var Closure(string): void */
    private readonly Closure $logger;

    public function __construct(?Closure $logger = null)
    {
        $this->logger = $logger ?? static fn (string $line) => error_log($line);
    }

    public function subscribe(string $eventName, EventListener $listener): void
    {
        $this->listeners[$eventName][] = $listener;
    }

    public function dispatch(DomainEvent $event): void
    {
        foreach ($this->listeners[$event->name()] ?? [] as $listener) {
            try {
                $listener->handle($event);
            } catch (Throwable $e) {
                ($this->logger)('[healthfinder] listener ' . $listener::class . ' failed: ' . $e->getMessage());
            }
        }
    }
}
