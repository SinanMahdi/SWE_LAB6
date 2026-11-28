<?php

declare(strict_types=1);

namespace HealthFinder\Notifications;

use HealthFinder\Events\DomainEvent;
use HealthFinder\Events\EventListener;

/** Observer: writes a message to the patient's in-app inbox. */
final class InAppNotifier implements EventListener
{
    public function __construct(private readonly NotificationRepository $notifications)
    {
    }

    public function handle(DomainEvent $event): void
    {
        $message = MessageText::for($event);
        if ($message !== null) {
            $this->notifications->add(...$message);
        }
    }
}
