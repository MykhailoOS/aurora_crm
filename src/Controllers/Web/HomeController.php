<?php

declare(strict_types=1);

namespace Aurora\Controllers\Web;

use Aurora\Core\Request;
use Aurora\Core\Response;

class HomeController
{
    public function index(Request $request): Response
    {
        $html = <<<HTML
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Aurora CRM - Modern CRM System</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <script defer src="https://cdn.jsdelivr.net/npm/alpinejs@3/dist/cdn.min.js"></script>
</head>
<body class="bg-gradient-to-br from-blue-50 to-indigo-100">
    <div class="min-h-screen flex items-center justify-center p-4">
        <div class="max-w-4xl w-full">
            <div class="text-center mb-12">
                <h1 class="text-6xl font-bold text-gray-900 mb-4">
                    🌟 Aurora CRM
                </h1>
                <p class="text-2xl text-gray-600">
                    Modern Customer Relationship Management with Telegram Integration
                </p>
            </div>

            <div class="bg-white rounded-2xl shadow-2xl p-8 mb-8">
                <div class="grid grid-cols-1 md:grid-cols-3 gap-6 mb-8">
                    <div class="text-center p-6 bg-blue-50 rounded-lg">
                        <div class="text-4xl mb-3">📊</div>
                        <h3 class="font-semibold text-lg mb-2">Complete CRM</h3>
                        <p class="text-sm text-gray-600">Contacts, Deals, Activities & More</p>
                    </div>
                    <div class="text-center p-6 bg-purple-50 rounded-lg">
                        <div class="text-4xl mb-3">💬</div>
                        <h3 class="font-semibold text-lg mb-2">Telegram Integration</h3>
                        <p class="text-sm text-gray-600">Native messaging & authentication</p>
                    </div>
                    <div class="text-center p-6 bg-green-50 rounded-lg">
                        <div class="text-4xl mb-3">🔒</div>
                        <h3 class="font-semibold text-lg mb-2">Secure</h3>
                        <p class="text-sm text-gray-600">OWASP ASVS L2 Compliant</p>
                    </div>
                </div>

                <div class="flex justify-center gap-4">
                    <a href="/login" class="inline-flex items-center px-8 py-4 bg-blue-600 text-white rounded-lg font-semibold hover:bg-blue-700 transition">
                        <svg class="w-5 h-5 mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M11 16l-4-4m0 0l4-4m-4 4h14m-5 4v1a3 3 0 01-3 3H6a3 3 0 01-3-3V7a3 3 0 013-3h7a3 3 0 013 3v1"/>
                        </svg>
                        Login to Dashboard
                    </a>
                    <a href="/api/health" class="inline-flex items-center px-8 py-4 bg-gray-200 text-gray-800 rounded-lg font-semibold hover:bg-gray-300 transition">
                        API Health
                    </a>
                </div>
            </div>

            <div class="bg-white rounded-2xl shadow-xl p-8">
                <h2 class="text-2xl font-bold mb-4">✨ Features</h2>
                <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
                    <div class="flex items-start">
                        <div class="text-green-500 mr-3 mt-1">✓</div>
                        <div>
                            <h4 class="font-semibold">Contact Management</h4>
                            <p class="text-sm text-gray-600">Comprehensive contact database</p>
                        </div>
                    </div>
                    <div class="flex items-start">
                        <div class="text-green-500 mr-3 mt-1">✓</div>
                        <div>
                            <h4 class="font-semibold">Deal Pipeline</h4>
                            <p class="text-sm text-gray-600">Visual Kanban boards</p>
                        </div>
                    </div>
                    <div class="flex items-start">
                        <div class="text-green-500 mr-3 mt-1">✓</div>
                        <div>
                            <h4 class="font-semibold">Lead Scoring</h4>
                            <p class="text-sm text-gray-600">Qualification workflows</p>
                        </div>
                    </div>
                    <div class="flex items-start">
                        <div class="text-green-500 mr-3 mt-1">✓</div>
                        <div>
                            <h4 class="font-semibold">Telegram Bot</h4>
                            <p class="text-sm text-gray-600">Two-way messaging</p>
                        </div>
                    </div>
                    <div class="flex items-start">
                        <div class="text-green-500 mr-3 mt-1">✓</div>
                        <div>
                            <h4 class="font-semibold">Automation</h4>
                            <p class="text-sm text-gray-600">Workflow triggers</p>
                        </div>
                    </div>
                    <div class="flex items-start">
                        <div class="text-green-500 mr-3 mt-1">✓</div>
                        <div>
                            <h4 class="font-semibold">Analytics</h4>
                            <p class="text-sm text-gray-600">Reports & dashboards</p>
                        </div>
                    </div>
                </div>
            </div>

            <div class="text-center mt-8 text-gray-600">
                <p>Built with ❤️ using PHP 8.2, MySQL 8, and Pines UI</p>
                <p class="text-sm mt-2">
                    <a href="/docs/architecture.md" class="text-blue-600 hover:underline">Documentation</a> • 
                    <a href="/docs/api/openapi.yaml" class="text-blue-600 hover:underline">API</a> • 
                    <a href="/roadmap/roadmap.md" class="text-blue-600 hover:underline">Roadmap</a>
                </p>
            </div>
        </div>
    </div>
</body>
</html>
HTML;

        return Response::html($html);
    }
}
