<?php

declare(strict_types=1);

namespace HealthFinder\Tests\Integration;

use HealthFinder\Auth\PdoUserRepository;
use HealthFinder\Notifications\PdoNotificationRepository;

final class PdoNotificationRepositoryTest extends DatabaseTestCase
{
    public function testUsersSeeOnlyTheirOwnNotificationsNewestFirst(): void
    {
        $users = new PdoUserRepository(self::$pdo);
        $me = $users->create('Me', '01760000001', 'hash')->id;
        $other = $users->create('Other', '01760000002', 'hash')->id;
        $repo = new PdoNotificationRepository(self::$pdo);
        $repo->add($me, 'First', 'one');
        $repo->add($me, 'Second', 'two');
        $repo->add($other, 'Not mine', 'x');

        $mine = $repo->forUser($me);

        self::assertSame(['Second', 'First'], array_column($mine, 'title'));
        self::assertFalse($mine[0]['read']);
    }

    public function testMarkReadOnlyWorksForTheOwner(): void
    {
        $users = new PdoUserRepository(self::$pdo);
        $me = $users->create('Me', '01760000003', 'hash')->id;
        $other = $users->create('Other', '01760000004', 'hash')->id;
        $repo = new PdoNotificationRepository(self::$pdo);
        $repo->add($me, 'Hello', 'body');
        $id = $repo->forUser($me)[0]['id'];

        self::assertFalse($repo->markRead($other, $id));
        self::assertTrue($repo->markRead($me, $id));
        self::assertTrue($repo->markRead($me, $id), 'marking twice is fine');
        self::assertTrue($repo->forUser($me)[0]['read']);
    }
}
