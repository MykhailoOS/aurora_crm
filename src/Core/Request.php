<?php

declare(strict_types=1);

namespace Aurora\Core;

class Request
{
    private string $method;
    private string $uri;
    private array $query;
    private array $post;
    private array $headers;
    private array $server;

    public function __construct(
        string $method,
        string $uri,
        array $query = [],
        array $post = [],
        array $headers = [],
        array $server = []
    ) {
        $this->method = strtoupper($method);
        $this->uri = $uri;
        $this->query = $query;
        $this->post = $post;
        $this->headers = $headers;
        $this->server = $server;
    }

    public static function fromGlobals(): self
    {
        $method = $_SERVER['REQUEST_METHOD'] ?? 'GET';
        $uri = parse_url($_SERVER['REQUEST_URI'] ?? '/', PHP_URL_PATH) ?: '/';
        
        // Parse headers
        $headers = [];
        foreach ($_SERVER as $key => $value) {
            if (strpos($key, 'HTTP_') === 0) {
                $headerKey = str_replace('_', '-', substr($key, 5));
                $headers[strtolower($headerKey)] = $value;
            }
        }

        return new self(
            $method,
            $uri,
            $_GET,
            $_POST,
            $headers,
            $_SERVER
        );
    }

    public function getMethod(): string
    {
        return $this->method;
    }

    public function getUri(): string
    {
        return $this->uri;
    }

    public function query(string $key, $default = null)
    {
        return $this->query[$key] ?? $default;
    }

    public function post(string $key, $default = null)
    {
        return $this->post[$key] ?? $default;
    }

    public function json(): array
    {
        $content = file_get_contents('php://input');
        return json_decode($content, true) ?? [];
    }

    public function header(string $name): ?string
    {
        $name = strtolower($name);
        return $this->headers[$name] ?? null;
    }

    public function getClientIp(): string
    {
        return $this->server['REMOTE_ADDR'] ?? '0.0.0.0';
    }

    public function getUserAgent(): string
    {
        return $this->server['HTTP_USER_AGENT'] ?? '';
    }

    public function isJson(): bool
    {
        return strpos($this->header('content-type') ?? '', 'application/json') !== false;
    }

    public function isApi(): bool
    {
        return strpos($this->uri, '/api/') === 0;
    }

    public function all(): array
    {
        if ($this->isJson()) {
            return $this->json();
        }
        return array_merge($this->query, $this->post);
    }
}
