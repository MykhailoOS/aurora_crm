<?php

declare(strict_types=1);

namespace Aurora\Controllers\Api;

use Aurora\Core\Request;
use Aurora\Core\Response;

class ActivitiesController
{
    public function index(Request $request): Response
    {
        return Response::json(['data' => [], 'meta' => ['total' => 0]]);
    }

    public function show(Request $request, array $params): Response
    {
        return Response::json(['error' => ['code' => 'not_implemented', 'message' => 'Not implemented yet']], 501);
    }

    public function store(Request $request): Response
    {
        return Response::json(['error' => ['code' => 'not_implemented', 'message' => 'Not implemented yet']], 501);
    }

    public function update(Request $request, array $params): Response
    {
        return Response::json(['error' => ['code' => 'not_implemented', 'message' => 'Not implemented yet']], 501);
    }

    public function destroy(Request $request, array $params): Response
    {
        return Response::json(['error' => ['code' => 'not_implemented', 'message' => 'Not implemented yet']], 501);
    }

    public function complete(Request $request, array $params): Response
    {
        return Response::json(['error' => ['code' => 'not_implemented', 'message' => 'Not implemented yet']], 501);
    }
}
