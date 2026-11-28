<?php

declare(strict_types=1);

namespace HealthFinder\Auth;

use HealthFinder\Http\Request;
use HealthFinder\Http\Response;
use HealthFinder\Http\Router;
use HealthFinder\Shared\NotFoundException;

final class AuthController
{
    public function __construct(private readonly AuthService $auth)
    {
    }

    public function register(Router $router): void
    {
        $router->post('/api/auth/register', $this->signUp(...));
        $router->post('/api/auth/login', $this->login(...));
        $router->get('/api/auth/me', $this->me(...), auth: true);
        $router->post('/api/auth/logout', $this->logout(...), auth: true);
    }

    public function signUp(Request $request): Response
    {
        return $this->session($this->auth->register($request->body), 201);
    }

    public function login(Request $request): Response
    {
        return $this->session($this->auth->login($request->body), 200);
    }

    public function me(Request $request): Response
    {
        $user = $this->auth->user((int) $request->attribute('userId'))
            ?? throw new NotFoundException('User not found.');

        return Response::json(['data' => $user->toArray()]);
    }

    public function logout(Request $request): Response
    {
        $this->auth->logout((string) $request->bearerToken());

        return Response::noContent();
    }

    /** @param array{user: User, token: string} $session */
    private function session(array $session, int $status): Response
    {
        return Response::json([
            'data' => ['token' => $session['token'], 'user' => $session['user']->toArray()],
        ], $status);
    }
}
