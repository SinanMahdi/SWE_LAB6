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
use HealthFinder\Http\Kernel;
use HealthFinder\Http\Response;
use HealthFinder\Http\Router;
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
        $pdo ??= ConnectionFactory::create($config['db']);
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

        $auth = new AuthService(new PdoUserRepository($pdo), new PdoTokenRepository($pdo), $clock);
        (new AuthController($auth))->register($router);

        $appointments = new PdoAppointmentRepository($pdo);
        $appointmentService = new AppointmentService($doctors, $appointments, $clock);
        (new AppointmentController($appointmentService))->register($router);

        $payments = new PaymentService($appointments, new PdoPaymentRepository($pdo), PaymentGatewayFactory::sandbox(), $clock);
        (new PaymentController($payments))->register($router);

        return new Kernel($router, $auth, $config['cors_origin']);
    }
}
