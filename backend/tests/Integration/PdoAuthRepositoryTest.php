<?php

declare(strict_types=1);

namespace HealthFinder\Tests\Integration;

use DateTimeImmutable;
use HealthFinder\Auth\PdoTokenRepository;
use HealthFinder\Auth\PdoUserRepository;
use PDOException;

final class PdoAuthRepositoryTest extends DatabaseTestCase
{
    public function testCreatedUserCanBeFoundByPhoneAndId(): void
    {
        $users = new PdoUserRepository(self::$pdo);
        $created = $users->create('Test Patient', '01711111111', 'hash');

        self::assertSame($created->id, $users->findByPhone('01711111111')?->id);
        self::assertSame('Test Patient', $users->findById($created->id)?->name);
    }

    public function testPhoneMustBeUnique(): void
    {
        $users = new PdoUserRepository(self::$pdo);
        $users->create('First', '01722222222', 'hash');

        $this->expectException(PDOException::class);
        $users->create('Second', '01722222222', 'hash');
    }

    public function testTokenIsValidOnlyUntilItExpires(): void
    {
        $user = (new PdoUserRepository(self::$pdo))->create('Token User', '01733333333', 'hash');
        $tokens = new PdoTokenRepository(self::$pdo);
        $tokens->store(str_repeat('a', 64), $user->id, new DateTimeImmutable('2026-12-08 10:00:00'));

        self::assertSame($user->id, $tokens->userIdFor(str_repeat('a', 64), new DateTimeImmutable('2026-12-08 09:59:59')));
        self::assertNull($tokens->userIdFor(str_repeat('a', 64), new DateTimeImmutable('2026-12-08 10:00:00')));

        $tokens->delete(str_repeat('a', 64));
        self::assertNull($tokens->userIdFor(str_repeat('a', 64), new DateTimeImmutable('2026-12-01 00:00:00')));
    }
}
