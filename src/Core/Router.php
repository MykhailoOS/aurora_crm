<?php

declare(strict_types=1);

namespace Aurora\Core;

class Router
{
    private array $routes = [];

    public function get(string $path, $handler): void
    {
        $this->addRoute('GET', $path, $handler);
    }

    public function post(string $path, $handler): void
    {
        $this->addRoute('POST', $path, $handler);
    }

    public function put(string $path, $handler): void
    {
        $this->addRoute('PUT', $path, $handler);
    }

    public function delete(string $path, $handler): void
    {
        $this->addRoute('DELETE', $path, $handler);
    }

    private function addRoute(string $method, string $path, $handler): void
    {
        $this->routes[] = [
            'method' => $method,
            'path' => $path,
            'handler' => $handler,
            'pattern' => $this->pathToPattern($path)
        ];
    }

    private function pathToPattern(string $path): string
    {
        // Convert /users/{id} to regex pattern
        $pattern = preg_replace('/\{(\w+)\}/', '(?P<$1>[^/]+)', $path);
        return '#^' . $pattern . '$#';
    }

    public function dispatch(Request $request): Response
    {
        $method = $request->getMethod();
        $uri = $request->getUri();

        foreach ($this->routes as $route) {
            if ($route['method'] !== $method) {
                continue;
            }

            if (preg_match($route['pattern'], $uri, $matches)) {
                // Extract named parameters
                $params = array_filter($matches, 'is_string', ARRAY_FILTER_USE_KEY);
                
                // Call handler
                $handler = $route['handler'];
                
                if (is_callable($handler)) {
                    return $handler($request, $params);
                }

                if (is_array($handler) && count($handler) === 2) {
                    [$controller, $method] = $handler;
                    
                    if (is_string($controller)) {
                        $controller = new $controller();
                    }
                    
                    return $controller->$method($request, $params);
                }

                return Response::json(['error' => 'Invalid handler'], 500);
            }
        }

        // No route found
        if ($request->isApi()) {
            return Response::json([
                'error' => [
                    'code' => 'not_found',
                    'message' => 'Route not found'
                ]
            ], 404);
        }

        return $this->notFoundPage();
    }

    private function notFoundPage(): Response
    {
        $html = <<<HTML
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>404 - Page Not Found</title>
    <script src="https://cdn.tailwindcss.com"></script>
</head>
<body class="bg-gray-50">
    <div class="flex min-h-screen items-center justify-center">
        <div class="text-center">
            <h1 class="text-6xl font-bold text-gray-900">404</h1>
            <p class="mt-4 text-xl text-gray-600">Page not found</p>
            <a href="/" class="mt-6 inline-block rounded-md bg-blue-600 px-6 py-3 text-white hover:bg-blue-700">
                Go to Home
            </a>
        </div>
    </div>
</body>
</html>
HTML;

        return Response::html($html, 404);
    }
}
