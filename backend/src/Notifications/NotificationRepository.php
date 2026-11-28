<?php

declare(strict_types=1);

namespace HealthFinder\Notifications;

interface NotificationRepository
{
    public function add(int $userId, string $title, string $body): void;

    /** @return list<array{id: int, title: string, body: string, read: bool, createdAt: string}> newest first */
    public function forUser(int $userId): array;

    /** @return bool false when the notification is not this user's */
    public function markRead(int $userId, int $id): bool;
}
