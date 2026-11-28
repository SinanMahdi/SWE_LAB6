<?php

declare(strict_types=1);

namespace HealthFinder\Appointments;

use HealthFinder\Http\Request;
use HealthFinder\Http\Response;
use HealthFinder\Http\Router;
use HealthFinder\Shared\NotFoundException;

final class AppointmentController
{
    public function __construct(private readonly AppointmentService $service)
    {
    }

    public function register(Router $router): void
    {
        $router->get('/api/doctors/{id}/availability', $this->availability(...));
        $router->get('/api/appointments', $this->mine(...), auth: true);
        $router->post('/api/appointments', $this->book(...), auth: true);
        $router->post('/api/appointments/{id}/cancel', $this->cancel(...), auth: true);
    }

    public function availability(Request $request): Response
    {
        return Response::json(['data' => $this->service->availability((string) $request->attribute('id'))]);
    }

    public function mine(Request $request): Response
    {
        $list = $this->service->forPatient((int) $request->attribute('userId'));

        return Response::json(['data' => array_map(fn (Appointment $a) => $a->toArray(), $list)]);
    }

    public function book(Request $request): Response
    {
        $appointment = $this->service->book((int) $request->attribute('userId'), $request->body);

        return Response::json(['data' => $appointment->toArray()], 201);
    }

    public function cancel(Request $request): Response
    {
        $id = (string) $request->attribute('id');
        if (!ctype_digit($id)) {
            throw new NotFoundException('Appointment not found.');
        }
        $appointment = $this->service->cancel((int) $request->attribute('userId'), (int) $id);

        return Response::json(['data' => $appointment->toArray()]);
    }
}
