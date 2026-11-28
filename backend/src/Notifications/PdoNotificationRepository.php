<?php

declare(strict_types=1);

namespace HealthFinder\Notifications;

use PDO;

final class PdoNotificationRepository implements NotificationRepository
{
    public function __construct(private readonly PDO $pdo)
    {
    }

    public function add(int $userId, string $title, string $body): void
    {
        $this->pdo->prepare('INSERT INTO notifications (user_id, title, body) VALUES (?, ?, ?)')
            ->execute([$userId, $title, $body]);
    }

    public function forUser(int $userId): array
    {
        $stmt = $this->pdo->prepare(
            'SELECT id, title, body, is_read, created_at FROM notifications WHERE user_id = ? ORDER BY id DESC LIMIT 100'
        );
        $stmt->execute([$userId]);

        return array_map(fn (array $r) => [
            'id' => (int) $r['id'],
            'title' => $r['title'],
            'body' => $r['body'],
            'read' => (bool) $r['is_read'],
            'createdAt' => $r['created_at'],
        ], $stmt->fetchAll());
    }

    public function markRead(int $userId, int $id): bool
    {
        $stmt = $this->pdo->prepare('UPDATE notifications SET is_read = 1 WHERE id = ? AND user_id = ?');
        $stmt->execute([$id, $userId]);
        if ($stmt->rowCount() > 0) {
            return true;
        }
        $check = $this->pdo->prepare('SELECT 1 FROM notifications WHERE id = ? AND user_id = ?');
        $check->execute([$id, $userId]);

        return $check->fetchColumn() !== false; // already read still counts as found
    }
}
