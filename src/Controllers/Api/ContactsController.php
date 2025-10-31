<?php

declare(strict_types=1);

namespace Aurora\Controllers\Api;

use Aurora\Core\Request;
use Aurora\Core\Response;
use Aurora\Core\Database;

class ContactsController
{
    private Database $db;

    public function __construct()
    {
        global $database;
        $this->db = $database;
    }

    public function index(Request $request): Response
    {
        try {
            $page = (int) ($request->query('page') ?: 1);
            $perPage = min((int) ($request->query('per_page') ?: 25), 100);
            $offset = ($page - 1) * $perPage;

            $contacts = $this->db->query(
                'SELECT c.*, a.name as account_name, u.first_name as owner_first_name, u.last_name as owner_last_name
                 FROM contacts c
                 LEFT JOIN accounts a ON c.account_id = a.id
                 LEFT JOIN users u ON c.owner_id = u.id
                 ORDER BY c.created_at DESC
                 LIMIT ? OFFSET ?',
                [$perPage, $offset]
            );

            $total = $this->db->queryOne('SELECT COUNT(*) as count FROM contacts');

            return Response::json([
                'data' => $contacts,
                'meta' => [
                    'current_page' => $page,
                    'per_page' => $perPage,
                    'total' => $total['count'],
                    'last_page' => ceil($total['count'] / $perPage)
                ]
            ]);
        } catch (\Exception $e) {
            error_log("Get contacts error: " . $e->getMessage());
            
            return Response::json([
                'error' => [
                    'code' => 'internal_error',
                    'message' => 'An error occurred while fetching contacts'
                ]
            ], 500);
        }
    }

    public function show(Request $request, array $params): Response
    {
        $id = (int) $params['id'];

        try {
            $contact = $this->db->queryOne(
                'SELECT c.*, a.name as account_name, u.first_name as owner_first_name, u.last_name as owner_last_name
                 FROM contacts c
                 LEFT JOIN accounts a ON c.account_id = a.id
                 LEFT JOIN users u ON c.owner_id = u.id
                 WHERE c.id = ?',
                [$id]
            );

            if (!$contact) {
                return Response::json([
                    'error' => [
                        'code' => 'not_found',
                        'message' => 'Contact not found'
                    ]
                ], 404);
            }

            return Response::json($contact);
        } catch (\Exception $e) {
            error_log("Get contact error: " . $e->getMessage());
            
            return Response::json([
                'error' => [
                    'code' => 'internal_error',
                    'message' => 'An error occurred'
                ]
            ], 500);
        }
    }

    public function store(Request $request): Response
    {
        $data = $request->json();

        // Validation
        $errors = [];
        if (empty($data['first_name'])) {
            $errors[] = ['field' => 'first_name', 'message' => 'First name is required'];
        }
        if (empty($data['last_name'])) {
            $errors[] = ['field' => 'last_name', 'message' => 'Last name is required'];
        }
        if (empty($data['owner_id'])) {
            $errors[] = ['field' => 'owner_id', 'message' => 'Owner is required'];
        }

        if (!empty($errors)) {
            return Response::json([
                'error' => [
                    'code' => 'validation_error',
                    'message' => 'Validation failed',
                    'details' => $errors
                ]
            ], 422);
        }

        try {
            $this->db->execute(
                'INSERT INTO contacts (account_id, first_name, last_name, email, phone, mobile, position, owner_id, created_at)
                 VALUES (?, ?, ?, ?, ?, ?, ?, ?, NOW())',
                [
                    $data['account_id'] ?? null,
                    $data['first_name'],
                    $data['last_name'],
                    $data['email'] ?? null,
                    $data['phone'] ?? null,
                    $data['mobile'] ?? null,
                    $data['position'] ?? null,
                    $data['owner_id']
                ]
            );

            $id = $this->db->lastInsertId();
            return $this->show($request, ['id' => (string) $id]);
        } catch (\Exception $e) {
            error_log("Create contact error: " . $e->getMessage());
            
            return Response::json([
                'error' => [
                    'code' => 'internal_error',
                    'message' => 'An error occurred while creating contact'
                ]
            ], 500);
        }
    }

    public function update(Request $request, array $params): Response
    {
        return Response::json([
            'error' => [
                'code' => 'not_implemented',
                'message' => 'Update contact not yet implemented'
            ]
        ], 501);
    }

    public function destroy(Request $request, array $params): Response
    {
        return Response::json([
            'error' => [
                'code' => 'not_implemented',
                'message' => 'Delete contact not yet implemented'
            ]
        ], 501);
    }
}
