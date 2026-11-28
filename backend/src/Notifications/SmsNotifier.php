<?php

declare(strict_types=1);

namespace HealthFinder\Notifications;

use HealthFinder\Auth\UserRepository;
use HealthFinder\Events\DomainEvent;
use HealthFinder\Events\EventListener;

/** Observer: texts the patient's phone. */
final class SmsNotifier implements EventListener
{
    public function __construct(
        private readonly UserRepository $users,
        private readonly SmsSender $sms,
    ) {
    }

    public function handle(DomainEvent $event): void
    {
        $message = MessageText::for($event);
        $user = $message === null ? null : $this->users->findById($message[0]);
        if ($user !== null) {
            $this->sms->send($user->phone, "HealthFinder: {$message[1]}. {$message[2]}");
        }
    }
}
