<?php

declare(strict_types=1);

namespace HealthFinder\Notifications;

use HealthFinder\Appointments\AppointmentBooked;
use HealthFinder\Appointments\AppointmentCancelled;
use HealthFinder\Events\DomainEvent;
use HealthFinder\Payments\Money;
use HealthFinder\Payments\PaymentCompleted;

/** Patient-facing wording for each event, shared by every channel. */
final class MessageText
{
    /** @return array{0: int, 1: string, 2: string}|null user id, title, body */
    public static function for(DomainEvent $event): ?array
    {
        if ($event instanceof AppointmentBooked) {
            $a = $event->appointment;

            return [$a->patientId, "Serial {$a->serial} booked",
                "{$a->doctorName} on {$a->date}. Please arrive by {$a->reportingTime}."];
        }
        if ($event instanceof AppointmentCancelled) {
            $a = $event->appointment;

            return [$a->patientId, "Serial {$a->serial} cancelled",
                "Your serial with {$a->doctorName} on {$a->date} was cancelled."];
        }
        if ($event instanceof PaymentCompleted) {
            $a = $event->appointment;
            $p = $event->payment;

            return [$a->patientId, 'Payment received',
                'Tk ' . Money::format($p->amountPoisha) . " paid by {$p->method} for serial {$a->serial}"
                    . " with {$a->doctorName} (ref {$p->reference})."];
        }

        return null;
    }
}
