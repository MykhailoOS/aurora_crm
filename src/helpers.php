<?php

declare(strict_types=1);

/**
 * Aurora CRM - Helper Functions
 */

use Aurora\Core\I18n;

if (!function_exists('__')) {
    /**
     * Translate a key
     */
    function __(string $key, array $params = []): string
    {
        return I18n::getInstance()->t($key, $params);
    }
}

if (!function_exists('locale')) {
    /**
     * Get current locale
     */
    function locale(): string
    {
        return I18n::getInstance()->getLocale();
    }
}

if (!function_exists('trans')) {
    /**
     * Translate a key (alias for __)
     */
    function trans(string $key, array $params = []): string
    {
        return __($key, $params);
    }
}

if (!function_exists('view')) {
    /**
     * Load and process view with translations
     */
    function view(string $viewPath, array $data = []): string
    {
        $html = file_get_contents(BASE_PATH . '/views/' . $viewPath);
        
        // Replace translation placeholders like {{ __('key') }}
        $html = preg_replace_callback('/\{\{\s*__\([\'"]([^\'"]+)[\'"]\)\s*\}\}/', function ($matches) {
            return __($matches[1]);
        }, $html);
        
        // Replace data placeholders like {{ $variable }}
        foreach ($data as $key => $value) {
            $html = str_replace('{{ $' . $key . ' }}', htmlspecialchars((string) $value), $html);
        }
        
        return $html;
    }
}
