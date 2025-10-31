<?php

declare(strict_types=1);

namespace Aurora\Controllers\Api;

use Aurora\Core\Request;
use Aurora\Core\Response;
use Aurora\Core\Database;

class AuthController
{
    private Database $db;

    public function __construct()
    {
        global $database;
        $this->db = $database;
    }

    public function login(Request $request): Response
    {
        $data = $request->json();
        $email = $data['email'] ?? '';
        $password = $data['password'] ?? '';

        if (empty($email) || empty($password)) {
            return Response::json([
                'error' => [
                    'code' => 'validation_error',
                    'message' => 'Email and password are required'
                ]
            ], 422);
        }

        try {
            // Find user by email
            $user = $this->db->queryOne(
                'SELECT * FROM users WHERE email = ? AND status = ?',
                [$email, 'active']
            );

            if (!$user || !password_verify($password, $user['password_hash'])) {
                return Response::json([
                    'error' => [
                        'code' => 'invalid_credentials',
                        'message' => 'Invalid email or password'
                    ]
                ], 401);
            }

            // Create session
            $_SESSION['user_id'] = $user['id'];
            $_SESSION['email'] = $user['email'];
            $_SESSION['logged_in_at'] = time();

            // Generate mock JWT tokens (implement proper JWT later)
            $accessToken = base64_encode(json_encode([
                'user_id' => $user['id'],
                'email' => $user['email'],
                'exp' => time() + 900 // 15 minutes
            ]));

            $refreshToken = base64_encode(json_encode([
                'user_id' => $user['id'],
                'exp' => time() + 604800 // 7 days
            ]));

            unset($user['password_hash']);

            return Response::json([
                'access_token' => $accessToken,
                'refresh_token' => $refreshToken,
                'token_type' => 'Bearer',
                'expires_in' => 900,
                'user' => $user
            ]);
        } catch (\Exception $e) {
            error_log("Login error: " . $e->getMessage());
            
            return Response::json([
                'error' => [
                    'code' => 'internal_error',
                    'message' => 'An error occurred during login'
                ]
            ], 500);
        }
    }

    public function refresh(Request $request): Response
    {
        return Response::json([
            'error' => [
                'code' => 'not_implemented',
                'message' => 'Token refresh not yet implemented'
            ]
        ], 501);
    }

    public function logout(Request $request): Response
    {
        session_destroy();
        
        return Response::json([
            'message' => 'Logged out successfully'
        ]);
    }

    public function me(Request $request): Response
    {
        if (!isset($_SESSION['user_id'])) {
            return Response::json([
                'error' => [
                    'code' => 'unauthorized',
                    'message' => 'Not authenticated'
                ]
            ], 401);
        }

        try {
            $user = $this->db->queryOne(
                'SELECT id, email, first_name, last_name, status, created_at FROM users WHERE id = ?',
                [$_SESSION['user_id']]
            );

            if (!$user) {
                session_destroy();
                return Response::json([
                    'error' => [
                        'code' => 'user_not_found',
                        'message' => 'User not found'
                    ]
                ], 404);
            }

            return Response::json($user);
        } catch (\Exception $e) {
            error_log("Get user error: " . $e->getMessage());
            
            return Response::json([
                'error' => [
                    'code' => 'internal_error',
                    'message' => 'An error occurred'
                ]
            ], 500);
        }
    }
}
