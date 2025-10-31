<?php

declare(strict_types=1);

namespace Aurora\Core;

class I18n
{
    private static ?self $instance = null;
    private string $currentLocale = 'en';
    private array $translations = [];
    private array $supportedLocales = [
        'en' => 'English',
        'uk' => 'Українська',
        'pl' => 'Polski',
        'ru' => 'Русский',
        'ro' => 'Română',
        'es' => 'Español',
        'fr' => 'Français',
        'de' => 'Deutsch'
    ];

    private function __construct()
    {
        // Singleton
    }

    public static function getInstance(): self
    {
        if (self::$instance === null) {
            self::$instance = new self();
        }
        return self::$instance;
    }

    public function setLocale(string $locale): void
    {
        if (!isset($this->supportedLocales[$locale])) {
            $locale = 'en';
        }

        $this->currentLocale = $locale;
        $_SESSION['locale'] = $locale;
        
        // Load translations
        $this->loadTranslations($locale);
    }

    public function getLocale(): string
    {
        return $this->currentLocale;
    }

    public function getSupportedLocales(): array
    {
        return $this->supportedLocales;
    }

    private function loadTranslations(string $locale): void
    {
        $file = BASE_PATH . "/resources/lang/{$locale}.json";
        
        if (file_exists($file)) {
            $content = file_get_contents($file);
            $this->translations = json_decode($content, true) ?? [];
        } else {
            $this->translations = [];
        }
    }

    public function translate(string $key, array $params = []): string
    {
        // Support nested keys like 'dashboard.title'
        $keys = explode('.', $key);
        $value = $this->translations;

        foreach ($keys as $k) {
            if (isset($value[$k])) {
                $value = $value[$k];
            } else {
                return $key; // Return key if translation not found
            }
        }

        if (!is_string($value)) {
            return $key;
        }

        // Replace parameters
        foreach ($params as $param => $replacement) {
            $value = str_replace(":{$param}", (string) $replacement, $value);
        }

        return $value;
    }

    public function t(string $key, array $params = []): string
    {
        return $this->translate($key, $params);
    }

    public function initFromRequest(): void
    {
        // Check session first
        if (isset($_SESSION['locale'])) {
            $this->setLocale($_SESSION['locale']);
            return;
        }

        // Check cookie
        if (isset($_COOKIE['locale'])) {
            $this->setLocale($_COOKIE['locale']);
            return;
        }

        // Check Accept-Language header
        if (isset($_SERVER['HTTP_ACCEPT_LANGUAGE'])) {
            $locale = $this->detectLocaleFromHeader($_SERVER['HTTP_ACCEPT_LANGUAGE']);
            $this->setLocale($locale);
            return;
        }

        // Default to English
        $this->setLocale('en');
    }

    private function detectLocaleFromHeader(string $header): string
    {
        $languages = explode(',', $header);
        
        foreach ($languages as $language) {
            $locale = substr($language, 0, 2);
            if (isset($this->supportedLocales[$locale])) {
                return $locale;
            }
        }

        return 'en';
    }
}

// Global helper function
if (!function_exists('__')) {
    function __(string $key, array $params = []): string
    {
        return \Aurora\Core\I18n::getInstance()->t($key, $params);
    }
}

if (!function_exists('locale')) {
    function locale(): string
    {
        return \Aurora\Core\I18n::getInstance()->getLocale();
    }
}
