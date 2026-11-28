<?php

declare(strict_types=1);

namespace HealthFinder\Notifications;

/** Development SMS provider: appends messages to storage/logs/sms.log. */
final class LogSmsSender implements SmsSender
{
    public function __construct(private readonly string $file)
    {
    }

    public function send(string $phone, string $text): void
    {
        if (!is_dir(dirname($this->file))) {
            mkdir(dirname($this->file), 0775, true);
        }
        file_put_contents($this->file, sprintf("[%s] to %s: %s\n", date('c'), $phone, $text), FILE_APPEND | LOCK_EX);
    }
}
