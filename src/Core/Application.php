<?php

declare(strict_types=1);

namespace Aurora\Core;

class Application
{
    private Router $router;
    private Database $database;

    public function __construct(Router $router, Database $database)
    {
        $this->router = $router;
        $this->database = $database;
    }

    public function run(): void
    {
        $request = Request::fromGlobals();
        $response = $this->router->dispatch($request);
        $response->send();
    }

    public function getDatabase(): Database
    {
        return $this->database;
    }
}
