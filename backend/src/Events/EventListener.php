<?php

declare(strict_types=1);

namespace HealthFinder\Events;

/** Observer: reacts to the events it subscribed to. */
interface EventListener
{
    public function handle(DomainEvent $event): void;
}
