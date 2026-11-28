<?php

declare(strict_types=1);

namespace HealthFinder\Notifications;

/** An SMS provider (e.g. a local gateway's HTTP API). */
interface SmsSender
{
    public function send(string $phone, string $text): void;
}
