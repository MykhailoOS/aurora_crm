<?php

declare(strict_types=1);

namespace Aurora\Controllers\Web;

use Aurora\Core\Request;
use Aurora\Core\Response;

class DashboardController
{
    public function index(Request $request): Response
    {
        $html = file_get_contents(BASE_PATH . '/views/dashboard.html');
        return Response::html($html);
    }
}
