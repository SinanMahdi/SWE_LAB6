<?php

declare(strict_types=1);

namespace HealthFinder\Notifications;

use HealthFinder\Http\Request;
use HealthFinder\Http\Response;
use HealthFinder\Http\Router;
use HealthFinder\Shared\NotFoundException;

final class NotificationController
{
    public function __construct(private readonly NotificationRepository $notifications)
    {
    }

    public function register(Router $router): void
    {
        $router->get('/api/notifications', $this->list(...), auth: true);
        $router->post('/api/notifications/{id}/read', $this->markRead(...), auth: true);
    }

    public function list(Request $request): Response
    {
        return Response::json(['data' => $this->notifications->forUser((int) $request->attribute('userId'))]);
    }

    public function markRead(Request $request): Response
    {
        $id = (string) $request->attribute('id');
        if (!ctype_digit($id) || !$this->notifications->markRead((int) $request->attribute('userId'), (int) $id)) {
            throw new NotFoundException('Notification not found.');
        }

        return Response::noContent();
    }
}
