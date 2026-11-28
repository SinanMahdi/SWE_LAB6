<?php

declare(strict_types=1);

namespace HealthFinder\Tests\Unit\Notifications;

use HealthFinder\Events\DomainEvent;
use HealthFinder\Events\EventDispatcher;
use HealthFinder\Events\EventListener;
use PHPUnit\Framework\TestCase;
use RuntimeException;

final class EventDispatcherTest extends TestCase
{
    public function testEveryListenerOfAnEventIsNotifiedOnce(): void
    {
        $event = self::event('appointment.booked');
        $first = $this->createMock(EventListener::class);
        $second = $this->createMock(EventListener::class);
        $first->expects(self::once())->method('handle')->with($event);
        $second->expects(self::once())->method('handle')->with($event);
        $dispatcher = new EventDispatcher();
        $dispatcher->subscribe('appointment.booked', $first);
        $dispatcher->subscribe('appointment.booked', $second);

        $dispatcher->dispatch($event);
    }

    public function testListenersOfOtherEventsAreNotCalled(): void
    {
        $listener = $this->createMock(EventListener::class);
        $listener->expects(self::never())->method('handle');
        $dispatcher = new EventDispatcher();
        $dispatcher->subscribe('appointment.cancelled', $listener);

        $dispatcher->dispatch(self::event('appointment.booked'));
    }

    public function testAFailingListenerDoesNotStopTheOthers(): void
    {
        $broken = $this->createStub(EventListener::class);
        $broken->method('handle')->willThrowException(new RuntimeException('SMS provider down'));
        $working = $this->createMock(EventListener::class);
        $working->expects(self::once())->method('handle');
        $logged = [];
        $dispatcher = new EventDispatcher(function (string $line) use (&$logged): void {
            $logged[] = $line;
        });
        $dispatcher->subscribe('appointment.booked', $broken);
        $dispatcher->subscribe('appointment.booked', $working);

        $dispatcher->dispatch(self::event('appointment.booked'));

        self::assertStringContainsString('SMS provider down', $logged[0]);
    }

    private static function event(string $name): DomainEvent
    {
        return new class ($name) implements DomainEvent {
            public function __construct(private readonly string $name)
            {
            }

            public function name(): string
            {
                return $this->name;
            }
        };
    }
}
