<?php

declare(strict_types=1);

namespace Aurora\Controllers\Web;

use Aurora\Core\Request;
use Aurora\Core\Response;

class ContactsController
{
    public function index(Request $request): Response
    {
        $html = file_get_contents(BASE_PATH . '/views/contacts.html');
        return Response::html($html);
    }

    public function show(Request $request, array $params): Response
    {
        $id = $params['id'] ?? '';
        $html = str_replace(
            '{{CONTACT_ID}}',
            htmlspecialchars($id),
            file_get_contents(BASE_PATH . '/views/contact-detail.html')
        );
        return Response::html($html);
    }
}
