<?php

declare(strict_types=1);

namespace HealthFinder\Bootstrap;

use HealthFinder\Appointments\AppointmentController;
use HealthFinder\Appointments\AppointmentService;
use HealthFinder\Appointments\PdoAppointmentRepository;
use HealthFinder\Auth\AuthController;
use HealthFinder\Auth\AuthService;
use HealthFinder\Auth\PdoTokenRepository;
use HealthFinder\Auth\PdoUserRepository;
use HealthFinder\Database\ConnectionFactory;
use HealthFinder\Directory\DirectoryController;
use HealthFinder\Directory\PdoDoctorRepository;
use HealthFinder\Directory\PdoHospitalRepository;
use HealthFinder\Events\EventDispatcher;
use HealthFinder\Http\Kernel;
use HealthFinder\Http\Response;
use HealthFinder\Http\Router;
use HealthFinder\Notifications\InAppNotifier;
use HealthFinder\Notifications\LogSmsSender;
use HealthFinder\Notifications\NotificationController;
use HealthFinder\Notifications\PdoNotificationRepository;
use HealthFinder\Notifications\SmsNotifier;
use HealthFinder\Payments\PaymentController;
use HealthFinder\Payments\PaymentGatewayFactory;
use HealthFinder\Payments\PaymentService;
use HealthFinder\Payments\PdoPaymentRepository;
use HealthFinder\Shared\SystemClock;
use PDO;

/**
 * Composition root: the only place that creates concrete classes and wires
 * them together. Each module registers its routes here.
 */
final class App
{
    /** @param array<string, mixed> $config */
    public static function create(array $config, ?PDO $pdo = null): Kernel
    {
        [$router, $auth] = self::build($config, $pdo ?? ConnectionFactory::create($config['db']));

        return new Kernel($router, $auth, $config['cors_origin']);
    }

    /**
     * Wires every module and returns the router plus the authenticator.
     * Separate from create() so tests can inspect the real routes.
     *
     * @param array<string, mixed> $config
     * @return array{0: Router, 1: AuthService}
     */
    public static function build(array $config, PDO $pdo): array
    {
        $router = new Router();
        $clock = new SystemClock();

        $router->get('/api/health', fn () => Response::json([
            'status' => 'ok',
            'service' => 'healthfinder-api',
            'database' => $pdo->query('SELECT 1')->fetchColumn() == 1 ? 'up' : 'down',
        ]));

        // --- modules ---------------------------------------------------
        $doctors = new PdoDoctorRepository($pdo);
        $hospitals = new PdoHospitalRepository($pdo);
        (new DirectoryController($doctors, $hospitals))->register($router);

        $users = new PdoUserRepository($pdo);
        $auth = new AuthService($users, new PdoTokenRepository($pdo), $clock);
        (new AuthController($auth))->register($router);

        $events = new EventDispatcher();
        $appointments = new PdoAppointmentRepository($pdo);
        $appointmentService = new AppointmentService($doctors, $appointments, $clock, $events);
        (new AppointmentController($appointmentService))->register($router);

        $payments = new PaymentService($appointments, new PdoPaymentRepository($pdo), PaymentGatewayFactory::sandbox(), $clock, $events);
        (new PaymentController($payments))->register($router);

        $notifications = new PdoNotificationRepository($pdo);
        $sms = new LogSmsSender($config['storage_dir'] . '/logs/sms.log');
        foreach (['appointment.booked', 'appointment.cancelled', 'payment.completed'] as $event) {
            $events->subscribe($event, new InAppNotifier($notifications));
            $events->subscribe($event, new SmsNotifier($users, $sms));
        }
        (new NotificationController($notifications))->register($router);

        return [$router, $auth];
    }
}
