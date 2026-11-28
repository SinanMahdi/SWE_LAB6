<?php

declare(strict_types=1);

namespace HealthFinder\Http;

use Closure;

/**
 * Minimal router: "/api/doctors/{id}" style patterns, 404 for unknown paths
 * and 405 when the path exists but not for the requested method.
 */
final class Router
{
    /** @var list<array{method: string, pattern: string, regex: string, handler: Closure, auth: bool}> */
    private array $routes = [];

    public function get(string $pattern, callable $handler, bool $auth = false): void
    {
        $this->add('GET', $pattern, $handler, $auth);
    }

    public function post(string $pattern, callable $handler, bool $auth = false): void
    {
        $this->add('POST', $pattern, $handler, $auth);
    }

    public function add(string $method, string $pattern, callable $handler, bool $auth = false): void
    {
        $regex = '#^' . preg_replace('#\{(\w+)\}#', '(?P<$1>[^/]+)', rtrim($pattern, '/')) . '$#';
        $this->routes[] = [
            'method' => strtoupper($method),
            'pattern' => $pattern,
            'regex' => $regex,
            'handler' => Closure::fromCallable($handler),
            'auth' => $auth,
        ];
    }

    public function match(string $method, string $path): RouteMatch
    {
        $path = $path === '/' ? '/' : rtrim($path, '/');
        $allowed = [];

        foreach ($this->routes as $route) {
            if (!preg_match($route['regex'], $path, $m)) {
                continue;
            }
            if ($route['method'] !== strtoupper($method)) {
                $allowed[] = $route['method'];
                continue;
            }
            $params = array_filter($m, 'is_string', ARRAY_FILTER_USE_KEY);

            return new RouteMatch($route['handler'], array_map('urldecode', $params), $route['auth']);
        }

        throw $allowed !== []
            ? HttpException::methodNotAllowed(array_values(array_unique($allowed)))
            : HttpException::notFound('No route for ' . $path);
    }

    public function dispatch(Request $request): Response
    {
        $match = $this->match($request->method, $request->path);
        foreach ($match->params as $name => $value) {
            $request = $request->withAttribute($name, $value);
        }

        return ($match->handler)($request);
    }

    /** @return list<array{0: string, 1: string}> method and pattern of every route */
    public function routes(): array
    {
        return array_map(fn (array $r) => [$r['method'], $r['pattern']], $this->routes);
    }

    /** @return list<array{method: string, path: string, auth: bool}> used by the OpenAPI contract test */
    public function describe(): array
    {
        return array_map(fn (array $r) => ['method' => $r['method'], 'path' => $r['pattern'], 'auth' => $r['auth']], $this->routes);
    }
}
