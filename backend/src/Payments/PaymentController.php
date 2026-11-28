<?php

declare(strict_types=1);

namespace HealthFinder\Payments;

use HealthFinder\Http\Request;
use HealthFinder\Http\Response;
use HealthFinder\Http\Router;
use HealthFinder\Shared\NotFoundException;

final class PaymentController
{
    public function __construct(private readonly PaymentService $payments)
    {
    }

    public function register(Router $router): void
    {
        $router->get('/api/appointments/{id}/fee', $this->quote(...), auth: true);
        $router->post('/api/appointments/{id}/pay', $this->pay(...), auth: true);
    }

    public function quote(Request $request): Response
    {
        return Response::json(['data' => $this->payments->quote((int) $request->attribute('userId'), $this->id($request))]);
    }

    public function pay(Request $request): Response
    {
        $payment = $this->payments->pay((int) $request->attribute('userId'), $this->id($request), $request->body);

        return Response::json(['data' => $payment->toArray()], 201);
    }

    private function id(Request $request): int
    {
        $id = (string) $request->attribute('id');

        return ctype_digit($id) ? (int) $id : throw new NotFoundException('Appointment not found.');
    }
}
