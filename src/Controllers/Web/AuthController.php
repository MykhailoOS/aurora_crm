<?php

declare(strict_types=1);

namespace Aurora\Controllers\Web;

use Aurora\Core\Request;
use Aurora\Core\Response;

class AuthController
{
    public function showLogin(Request $request): Response
    {
        // If already logged in, redirect to dashboard
        if (isset($_SESSION['user_id'])) {
            return Response::redirect('/dashboard');
        }

        $html = <<<HTML
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Login - Aurora CRM</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <script defer src="https://cdn.jsdelivr.net/npm/alpinejs@3/dist/cdn.min.js"></script>
</head>
<body class="bg-gray-50">
    <div class="flex min-h-screen items-center justify-center p-4" x-data="loginForm()">
        <div class="w-full max-w-md">
            <div class="text-center mb-8">
                <h1 class="text-3xl font-bold text-gray-900">Aurora CRM</h1>
                <p class="mt-2 text-gray-600">Sign in to your account</p>
            </div>

            <div class="bg-white rounded-lg shadow-lg p-8">
                <!-- Error Message -->
                <div x-show="error" x-text="error" class="mb-4 rounded-md bg-red-50 p-4 text-sm text-red-800" x-cloak></div>

                <!-- Login Form -->
                <form @submit.prevent="submitLogin" class="space-y-4">
                    <div>
                        <label class="block text-sm font-medium text-gray-700 mb-1">Email</label>
                        <input 
                            type="email" 
                            x-model="email" 
                            required
                            placeholder="admin@aurora-crm.local"
                            class="w-full rounded-md border border-gray-300 px-3 py-2 focus:border-blue-500 focus:outline-none focus:ring-1 focus:ring-blue-500">
                    </div>
                    
                    <div>
                        <label class="block text-sm font-medium text-gray-700 mb-1">Password</label>
                        <input 
                            type="password" 
                            x-model="password" 
                            required
                            placeholder="••••••••"
                            class="w-full rounded-md border border-gray-300 px-3 py-2 focus:border-blue-500 focus:outline-none focus:ring-1 focus:ring-blue-500">
                    </div>

                    <div class="flex items-center justify-between">
                        <label class="flex items-center">
                            <input type="checkbox" class="rounded border-gray-300 text-blue-600">
                            <span class="ml-2 text-sm text-gray-600">Remember me</span>
                        </label>
                        <a href="#" class="text-sm text-blue-600 hover:underline">Forgot password?</a>
                    </div>
                    
                    <button 
                        type="submit" 
                        :disabled="loading"
                        class="w-full rounded-md bg-blue-600 px-4 py-2 text-white font-semibold hover:bg-blue-700 disabled:opacity-50 disabled:cursor-not-allowed transition">
                        <span x-show="!loading">Sign In</span>
                        <span x-show="loading">Signing in...</span>
                    </button>
                </form>

                <!-- Divider -->
                <div class="my-6 flex items-center">
                    <div class="flex-1 border-t border-gray-300"></div>
                    <span class="px-4 text-sm text-gray-500">OR</span>
                    <div class="flex-1 border-t border-gray-300"></div>
                </div>

                <!-- Telegram Login (Placeholder) -->
                <div class="text-center">
                    <p class="text-sm text-gray-600 mb-3">Login with Telegram</p>
                    <div class="inline-block p-4 bg-gray-100 rounded-lg">
                        <p class="text-xs text-gray-500">Telegram widget will be here</p>
                        <p class="text-xs text-gray-500 mt-1">Configure TELEGRAM_BOT_TOKEN in .env</p>
                    </div>
                </div>
            </div>

            <div class="mt-6 text-center">
                <a href="/" class="text-sm text-gray-600 hover:text-gray-900">← Back to home</a>
            </div>

            <!-- Demo Credentials -->
            <div class="mt-6 bg-blue-50 rounded-lg p-4">
                <p class="text-sm font-semibold text-blue-900 mb-2">Demo Credentials:</p>
                <p class="text-sm text-blue-800">Email: <code class="bg-blue-100 px-2 py-1 rounded">admin@aurora-crm.local</code></p>
                <p class="text-sm text-blue-800 mt-1">Password: <code class="bg-blue-100 px-2 py-1 rounded">admin123</code></p>
                <p class="text-xs text-blue-600 mt-2">⚠️ Change default password after first login</p>
            </div>
        </div>
    </div>

    <script>
    function loginForm() {
        return {
            email: '',
            password: '',
            loading: false,
            error: '',

            async submitLogin() {
                this.loading = true;
                this.error = '';

                try {
                    const response = await fetch('/api/v1/auth/login', {
                        method: 'POST',
                        headers: { 'Content-Type': 'application/json' },
                        body: JSON.stringify({
                            email: this.email,
                            password: this.password
                        })
                    });

                    const data = await response.json();

                    if (response.ok) {
                        // Store token
                        localStorage.setItem('access_token', data.access_token);
                        if (data.refresh_token) {
                            localStorage.setItem('refresh_token', data.refresh_token);
                        }
                        
                        // Redirect to dashboard
                        window.location.href = '/dashboard';
                    } else {
                        this.error = data.error?.message || 'Login failed. Please check your credentials.';
                    }
                } catch (error) {
                    console.error('Login error:', error);
                    this.error = 'An error occurred. Please try again.';
                } finally {
                    this.loading = false;
                }
            }
        };
    }
    </script>
</body>
</html>
HTML;

        return Response::html($html);
    }

    public function login(Request $request): Response
    {
        // This is handled by API controller
        return Response::redirect('/api/v1/auth/login');
    }

    public function logout(Request $request): Response
    {
        session_destroy();
        return Response::redirect('/login');
    }
}
