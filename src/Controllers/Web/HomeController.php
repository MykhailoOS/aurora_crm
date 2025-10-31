<?php

declare(strict_types=1);

namespace Aurora\Controllers\Web;

use Aurora\Core\Request;
use Aurora\Core\Response;

class HomeController
{
    public function index(Request $request): Response
    {
        $locale = locale();
        
        $html = <<<HTML
<!DOCTYPE html>
<html lang="{$locale}">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>{$this->t('app.name')} - {$this->t('app.tagline')}</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <script defer src="https://cdn.jsdelivr.net/npm/alpinejs@3/dist/cdn.min.js"></script>
    <style>[x-cloak] { display: none !important; }</style>
</head>
<body class="bg-gradient-to-br from-blue-50 to-indigo-100">
    <!-- Language Switcher (Top Right) -->
    <div class="fixed top-4 right-4 z-50">
        {$this->languageSwitcher()}
    </div>

    <div class="min-h-screen flex items-center justify-center p-4">
        <div class="max-w-4xl w-full">
            <div class="text-center mb-12">
                <h1 class="text-6xl font-bold text-gray-900 mb-4">
                    🌟 {$this->t('home.welcome')}
                </h1>
                <p class="text-2xl text-gray-600">
                    {$this->t('home.subtitle')}
                </p>
            </div>

            <div class="bg-white rounded-2xl shadow-2xl p-8 mb-8">
                <div class="grid grid-cols-1 md:grid-cols-3 gap-6 mb-8">
                    <div class="text-center p-6 bg-blue-50 rounded-lg">
                        <div class="text-4xl mb-3">📊</div>
                        <h3 class="font-semibold text-lg mb-2">{$this->t('home.complete_crm')}</h3>
                        <p class="text-sm text-gray-600">{$this->t('home.complete_crm_desc')}</p>
                    </div>
                    <div class="text-center p-6 bg-purple-50 rounded-lg">
                        <div class="text-4xl mb-3">💬</div>
                        <h3 class="font-semibold text-lg mb-2">{$this->t('home.telegram_integration')}</h3>
                        <p class="text-sm text-gray-600">{$this->t('home.telegram_desc')}</p>
                    </div>
                    <div class="text-center p-6 bg-green-50 rounded-lg">
                        <div class="text-4xl mb-3">🔒</div>
                        <h3 class="font-semibold text-lg mb-2">{$this->t('home.secure')}</h3>
                        <p class="text-sm text-gray-600">{$this->t('home.secure_desc')}</p>
                    </div>
                </div>

                <div class="flex justify-center gap-4">
                    <a href="/login" class="inline-flex items-center px-8 py-4 bg-blue-600 text-white rounded-lg font-semibold hover:bg-blue-700 transition">
                        <svg class="w-5 h-5 mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M11 16l-4-4m0 0l4-4m-4 4h14m-5 4v1a3 3 0 01-3 3H6a3 3 0 01-3-3V7a3 3 0 013-3h7a3 3 0 013 3v1"/>
                        </svg>
                        {$this->t('home.login_to_dashboard')}
                    </a>
                    <a href="/api/health" class="inline-flex items-center px-8 py-4 bg-gray-200 text-gray-800 rounded-lg font-semibold hover:bg-gray-300 transition">
                        {$this->t('home.api_health')}
                    </a>
                </div>
            </div>

            <div class="bg-white rounded-2xl shadow-xl p-8">
                <h2 class="text-2xl font-bold mb-4">✨ {$this->t('home.features')}</h2>
                <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
                    <div class="flex items-start">
                        <div class="text-green-500 mr-3 mt-1">✓</div>
                        <div>
                            <h4 class="font-semibold">{$this->t('home.contact_management')}</h4>
                            <p class="text-sm text-gray-600">{$this->t('home.contact_management_desc')}</p>
                        </div>
                    </div>
                    <div class="flex items-start">
                        <div class="text-green-500 mr-3 mt-1">✓</div>
                        <div>
                            <h4 class="font-semibold">{$this->t('home.deal_pipeline')}</h4>
                            <p class="text-sm text-gray-600">{$this->t('home.deal_pipeline_desc')}</p>
                        </div>
                    </div>
                    <div class="flex items-start">
                        <div class="text-green-500 mr-3 mt-1">✓</div>
                        <div>
                            <h4 class="font-semibold">{$this->t('home.lead_scoring')}</h4>
                            <p class="text-sm text-gray-600">{$this->t('home.lead_scoring_desc')}</p>
                        </div>
                    </div>
                    <div class="flex items-start">
                        <div class="text-green-500 mr-3 mt-1">✓</div>
                        <div>
                            <h4 class="font-semibold">{$this->t('home.telegram_bot')}</h4>
                            <p class="text-sm text-gray-600">{$this->t('home.telegram_bot_desc')}</p>
                        </div>
                    </div>
                    <div class="flex items-start">
                        <div class="text-green-500 mr-3 mt-1">✓</div>
                        <div>
                            <h4 class="font-semibold">{$this->t('home.automation')}</h4>
                            <p class="text-sm text-gray-600">{$this->t('home.automation_desc')}</p>
                        </div>
                    </div>
                    <div class="flex items-start">
                        <div class="text-green-500 mr-3 mt-1">✓</div>
                        <div>
                            <h4 class="font-semibold">{$this->t('home.analytics')}</h4>
                            <p class="text-sm text-gray-600">{$this->t('home.analytics_desc')}</p>
                        </div>
                    </div>
                </div>
            </div>

            <div class="text-center mt-8 text-gray-600">
                <p>{$this->t('home.built_with')}</p>
                <p class="text-sm mt-2">
                    <a href="/docs/architecture.md" class="text-blue-600 hover:underline">{$this->t('home.documentation')}</a> • 
                    <a href="/docs/api/openapi.yaml" class="text-blue-600 hover:underline">{$this->t('home.api')}</a> • 
                    <a href="/roadmap/roadmap.md" class="text-blue-600 hover:underline">{$this->t('home.roadmap')}</a>
                </p>
            </div>
        </div>
    </div>
</body>
</html>
HTML;

        return Response::html($html);
    }

    private function t(string $key): string
    {
        return htmlspecialchars(__($key));
    }

    private function languageSwitcher(): string
    {
        return file_get_contents(BASE_PATH . '/views/components/language-switcher.html');
    }
}
