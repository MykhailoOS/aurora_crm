# Aurora CRM - Telegram Integration Guide

## Overview

Aurora CRM provides deep integration with Telegram for:
1. **Login Widget**: OAuth authentication via Telegram account
2. **Bot Webhook**: Receive and send messages through Telegram bot
3. **Chat Management**: Link Telegram conversations to CRM contacts/accounts
4. **Lead Capture**: Auto-create leads from incoming Telegram messages

## Architecture

```
┌─────────────────┐
│  Telegram API   │
└────────┬────────┘
         │
         │ HTTPS (TLS 1.2+)
         │ Port: 443/80/88/8443
         │
┌────────▼────────┐
│  Aurora CRM     │
│  Webhook        │
│  Endpoint       │
└────────┬────────┘
         │
┌────────▼────────┐
│  Message        │
│  Processor      │
└────────┬────────┘
         │
┌────────▼────────┐
│  Database       │
│  telegram_*     │
│  tables         │
└─────────────────┘
```

## Prerequisites

### 1. Create Telegram Bot

1. Open Telegram and search for `@BotFather`
2. Send `/newbot` command
3. Choose a name (e.g., "Aurora CRM Bot")
4. Choose a username (e.g., "auroracrm_bot")
5. Save the **Bot Token** (format: `1234567890:ABCdefGHIjklMNOpqrsTUVwxyz`)

### 2. Bot Settings

**Enable Groups (Optional):**
```
/setjoingroups
@your_bot_name
Enable
```

**Set Bot Commands:**
```
/setcommands
@your_bot_name

start - Start conversation
help - Get help
link - Link account to CRM contact
status - Check link status
```

**Set Bot Description:**
```
/setdescription
@your_bot_name

Aurora CRM integration bot. Link your Telegram account to manage contacts and deals.
```

### 3. Configure Aurora CRM

**Environment Variables (.env):**
```bash
# Telegram Configuration
TELEGRAM_BOT_TOKEN=1234567890:ABCdefGHIjklMNOpqrsTUVwxyz
TELEGRAM_WEBHOOK_URL=https://auroracrm.example.com/api/integrations/telegram/webhook
TELEGRAM_LOGIN_ENABLED=true

# Bot Username (for login widget)
TELEGRAM_BOT_USERNAME=auroracrm_bot
```

**Database Settings:**
```sql
UPDATE system_settings 
SET setting_value = '1234567890:ABCdefGHIjklMNOpqrsTUVwxyz' 
WHERE setting_key = 'telegram_bot_token';

UPDATE system_settings 
SET setting_value = 'true' 
WHERE setting_key = 'enable_telegram_login';
```

## Feature 1: Telegram Login Widget

### Overview
Allows users to authenticate to Aurora CRM using their Telegram account. Uses HMAC-SHA256 for signature verification.

### Implementation

#### Backend: Signature Verification

**File: `src/Integrations/Telegram/LoginVerifier.php`**

```php
<?php

declare(strict_types=1);

namespace Aurora\Integrations\Telegram;

class LoginVerifier
{
    private string $botToken;

    public function __construct(string $botToken)
    {
        $this->botToken = $botToken;
    }

    /**
     * Verify Telegram Login Widget data
     * 
     * @param array $authData Data from Telegram widget
     * @return bool True if signature is valid
     */
    public function verify(array $authData): bool
    {
        // 1. Extract and remove hash
        if (!isset($authData['hash'])) {
            return false;
        }
        
        $receivedHash = $authData['hash'];
        unset($authData['hash']);

        // 2. Check auth_date (not older than 24 hours)
        if (!isset($authData['auth_date'])) {
            return false;
        }
        
        $authDate = (int) $authData['auth_date'];
        if (time() - $authDate > 86400) {
            // Authentication data is older than 24 hours
            return false;
        }

        // 3. Create data check string
        $dataCheckArr = [];
        foreach ($authData as $key => $value) {
            $dataCheckArr[] = $key . '=' . $value;
        }
        sort($dataCheckArr);
        $dataCheckString = implode("\n", $dataCheckArr);

        // 4. Create secret key: SHA256(bot_token)
        $secretKey = hash('sha256', $this->botToken, true);

        // 5. Calculate HMAC-SHA256
        $calculatedHash = hash_hmac('sha256', $dataCheckString, $secretKey);

        // 6. Compare hashes (timing-safe comparison)
        return hash_equals($calculatedHash, $receivedHash);
    }

    /**
     * Extract user data from auth payload
     */
    public function extractUserData(array $authData): array
    {
        return [
            'telegram_user_id' => (int) $authData['id'],
            'username' => $authData['username'] ?? null,
            'first_name' => $authData['first_name'] ?? '',
            'last_name' => $authData['last_name'] ?? '',
            'photo_url' => $authData['photo_url'] ?? null,
            'auth_date' => (int) $authData['auth_date']
        ];
    }
}
```

#### Backend: Login Endpoint

**File: `src/Api/TelegramController.php`**

```php
<?php

declare(strict_types=1);

namespace Aurora\Api;

use Aurora\Integrations\Telegram\LoginVerifier;
use Aurora\Services\AuthService;

class TelegramController
{
    private LoginVerifier $loginVerifier;
    private AuthService $authService;

    public function __construct(LoginVerifier $loginVerifier, AuthService $authService)
    {
        $this->loginVerifier = $loginVerifier;
        $this->authService = $authService;
    }

    /**
     * POST /api/integrations/telegram/login/verify
     */
    public function verifyLogin(): array
    {
        $authData = json_decode(file_get_contents('php://input'), true);

        // Verify signature
        if (!$this->loginVerifier->verify($authData)) {
            http_response_code(401);
            return ['error' => ['code' => 'invalid_signature', 'message' => 'Invalid Telegram signature']];
        }

        // Extract user data
        $telegramUserData = $this->loginVerifier->extractUserData($authData);

        // Find or create user
        $user = $this->authService->findOrCreateUserByTelegram($telegramUserData);

        // Generate JWT tokens
        $accessToken = $this->authService->generateAccessToken($user);
        $refreshToken = $this->authService->generateRefreshToken($user);

        // Log successful authentication
        $this->authService->logAuthentication($user->id, 'telegram', $_SERVER['REMOTE_ADDR']);

        return [
            'access_token' => $accessToken,
            'refresh_token' => $refreshToken,
            'token_type' => 'Bearer',
            'expires_in' => 900,
            'user' => $user->toArray()
        ];
    }
}
```

#### Frontend: Widget Integration

**File: `public/login.html`**

```html
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Login - Aurora CRM</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <script defer src="https://cdn.jsdelivr.net/npm/alpinejs@3/dist/cdn.min.js"></script>
</head>
<body class="bg-gray-50">
    <div class="flex min-h-screen items-center justify-center">
        <div class="w-full max-w-md rounded-lg bg-white p-8 shadow-lg">
            <h1 class="mb-6 text-2xl font-bold">Login to Aurora CRM</h1>
            
            <!-- Traditional Login Form -->
            <form x-data="loginForm()" @submit.prevent="submitLogin" class="space-y-4">
                <div>
                    <label class="block text-sm font-medium text-gray-700">Email</label>
                    <input type="email" x-model="email" required
                           class="mt-1 w-full rounded-md border px-3 py-2">
                </div>
                
                <div>
                    <label class="block text-sm font-medium text-gray-700">Password</label>
                    <input type="password" x-model="password" required
                           class="mt-1 w-full rounded-md border px-3 py-2">
                </div>
                
                <button type="submit" class="w-full rounded-md bg-blue-600 px-4 py-2 text-white hover:bg-blue-700">
                    Sign In
                </button>
            </form>
            
            <!-- Divider -->
            <div class="my-6 flex items-center">
                <div class="flex-1 border-t"></div>
                <span class="px-4 text-sm text-gray-500">OR</span>
                <div class="flex-1 border-t"></div>
            </div>
            
            <!-- Telegram Login Widget -->
            <div class="flex justify-center">
                <script async 
                        src="https://telegram.org/js/telegram-widget.js?22" 
                        data-telegram-login="auroracrm_bot" 
                        data-size="large" 
                        data-onauth="onTelegramAuth(user)" 
                        data-request-access="write">
                </script>
            </div>
        </div>
    </div>

    <script>
    function loginForm() {
        return {
            email: '',
            password: '',
            async submitLogin() {
                try {
                    const response = await fetch('/api/v1/auth/login', {
                        method: 'POST',
                        headers: { 'Content-Type': 'application/json' },
                        body: JSON.stringify({ email: this.email, password: this.password })
                    });
                    
                    if (response.ok) {
                        const data = await response.json();
                        localStorage.setItem('access_token', data.access_token);
                        window.location.href = '/dashboard';
                    } else {
                        alert('Login failed. Please check your credentials.');
                    }
                } catch (error) {
                    alert('An error occurred. Please try again.');
                }
            }
        };
    }

    // Telegram Login Callback
    async function onTelegramAuth(user) {
        try {
            const response = await fetch('/api/v1/integrations/telegram/login/verify', {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify(user)
            });
            
            if (response.ok) {
                const data = await response.json();
                localStorage.setItem('access_token', data.access_token);
                localStorage.setItem('refresh_token', data.refresh_token);
                window.location.href = '/dashboard';
            } else {
                const error = await response.json();
                alert('Telegram login failed: ' + error.error.message);
            }
        } catch (error) {
            console.error('Telegram login error:', error);
            alert('An error occurred during Telegram login.');
        }
    }
    </script>
</body>
</html>
```

#### CSP Configuration for Widget

```php
// Allow Telegram scripts and frames
header(
    "Content-Security-Policy: " .
    "default-src 'self'; " .
    "script-src 'self' https://telegram.org; " .
    "frame-src 'self' https://oauth.telegram.org; " .
    "img-src 'self' https://t.me data:; " .
    "style-src 'self' 'unsafe-inline';"
);
```

## Feature 2: Bot Webhook

### Overview
Receive real-time updates from Telegram (messages, commands, callbacks) via webhook.

### Network Requirements

**Telegram Webhook Requirements:**
- **Protocol**: HTTPS only (TLS 1.2 or higher)
- **Ports**: 443, 80, 88, 8443 (Telegram only supports these)
- **Certificate**: Valid TLS certificate (Let's Encrypt acceptable)
- **Response Time**: Must respond within 10 seconds or Telegram will retry
- **Source IPs**: Telegram sends requests from specific IP ranges

**Telegram IP Ranges (as of 2024):**
```
149.154.160.0/20
91.108.4.0/22
```

**Firewall Configuration (example for iptables):**
```bash
# Allow Telegram IP ranges to webhook endpoint
iptables -A INPUT -p tcp --dport 443 -s 149.154.160.0/20 -j ACCEPT
iptables -A INPUT -p tcp --dport 443 -s 91.108.4.0/22 -j ACCEPT

# Log other access attempts to webhook
iptables -A INPUT -p tcp --dport 443 -m string --string "/api/integrations/telegram/webhook" --algo bm -j LOG --log-prefix "TELEGRAM_WEBHOOK_BLOCKED: "
```

### Setting Up Webhook

**Set Webhook URL:**

```php
<?php

function setTelegramWebhook(string $botToken, string $webhookUrl): array
{
    $url = "https://api.telegram.org/bot{$botToken}/setWebhook";
    
    $params = [
        'url' => $webhookUrl,
        'max_connections' => 40,
        'allowed_updates' => ['message', 'edited_message', 'callback_query'],
        // Optional: secret token for additional verification
        'secret_token' => bin2hex(random_bytes(32))
    ];
    
    $response = file_get_contents($url . '?' . http_build_query($params));
    return json_decode($response, true);
}

// Usage
$botToken = getenv('TELEGRAM_BOT_TOKEN');
$webhookUrl = 'https://auroracrm.example.com/api/integrations/telegram/webhook';

$result = setTelegramWebhook($botToken, $webhookUrl);

if ($result['ok']) {
    echo "Webhook set successfully!\n";
    echo "URL: {$webhookUrl}\n";
} else {
    echo "Error: " . $result['description'] . "\n";
}
```

**Check Webhook Status:**

```php
<?php

function getWebhookInfo(string $botToken): array
{
    $url = "https://api.telegram.org/bot{$botToken}/getWebhookInfo";
    $response = file_get_contents($url);
    return json_decode($response, true);
}

$info = getWebhookInfo(getenv('TELEGRAM_BOT_TOKEN'));
print_r($info);
```

**Delete Webhook (for testing with getUpdates):**

```php
<?php

function deleteWebhook(string $botToken): array
{
    $url = "https://api.telegram.org/bot{$botToken}/deleteWebhook";
    $response = file_get_contents($url);
    return json_decode($response, true);
}
```

### Webhook Endpoint Implementation

**File: `src/Api/TelegramWebhookController.php`**

```php
<?php

declare(strict_types=1);

namespace Aurora\Api;

use Aurora\Integrations\Telegram\UpdateProcessor;
use Psr\Log\LoggerInterface;

class TelegramWebhookController
{
    private UpdateProcessor $processor;
    private LoggerInterface $logger;
    private array $telegramIpRanges = [
        '149.154.160.0/20',
        '91.108.4.0/22'
    ];

    public function __construct(UpdateProcessor $processor, LoggerInterface $logger)
    {
        $this->processor = $processor;
        $this->logger = $logger;
    }

    /**
     * POST /api/integrations/telegram/webhook
     */
    public function handleWebhook(): void
    {
        // 1. Verify source IP
        $clientIp = $_SERVER['REMOTE_ADDR'];
        if (!$this->isFromTelegram($clientIp)) {
            $this->logger->warning('Webhook request from unauthorized IP', ['ip' => $clientIp]);
            http_response_code(403);
            exit('Forbidden');
        }

        // 2. Verify HTTP method
        if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
            http_response_code(405);
            exit('Method Not Allowed');
        }

        // 3. Verify secret token (if set)
        $secretToken = getenv('TELEGRAM_WEBHOOK_SECRET');
        if ($secretToken) {
            $receivedToken = $_SERVER['HTTP_X_TELEGRAM_BOT_API_SECRET_TOKEN'] ?? '';
            if (!hash_equals($secretToken, $receivedToken)) {
                $this->logger->warning('Invalid webhook secret token');
                http_response_code(403);
                exit('Forbidden');
            }
        }

        // 4. Parse JSON payload
        $json = file_get_contents('php://input');
        $update = json_decode($json, true);
        
        if (!$update || !isset($update['update_id'])) {
            $this->logger->error('Invalid webhook payload', ['body' => $json]);
            http_response_code(400);
            exit('Bad Request');
        }

        // 5. Idempotent processing (check if already processed)
        $updateId = $update['update_id'];
        if ($this->processor->hasProcessed($updateId)) {
            // Already processed, return 200 to prevent retry
            http_response_code(200);
            echo 'OK';
            return;
        }

        // 6. Process update (async if possible)
        try {
            $this->processor->process($update);
            $this->processor->markAsProcessed($updateId);
            
            // 7. Return 200 OK within 10 seconds
            http_response_code(200);
            echo 'OK';
            
        } catch (\Exception $e) {
            $this->logger->error('Error processing Telegram update', [
                'update_id' => $updateId,
                'error' => $e->getMessage()
            ]);
            
            // Return 200 even on error to prevent retry (log for manual review)
            http_response_code(200);
            echo 'OK';
        }
    }

    private function isFromTelegram(string $ip): bool
    {
        foreach ($this->telegramIpRanges as $range) {
            if ($this->ipInRange($ip, $range)) {
                return true;
            }
        }
        return false;
    }

    private function ipInRange(string $ip, string $range): bool
    {
        list($subnet, $mask) = explode('/', $range);
        $ipLong = ip2long($ip);
        $subnetLong = ip2long($subnet);
        $maskLong = -1 << (32 - (int)$mask);
        return ($ipLong & $maskLong) === ($subnetLong & $maskLong);
    }
}
```

### Update Processor

**File: `src/Integrations/Telegram/UpdateProcessor.php`**

```php
<?php

declare(strict_types=1);

namespace Aurora\Integrations\Telegram;

use Aurora\Repositories\TelegramMessageRepository;
use Aurora\Services\LeadService;
use Psr\Log\LoggerInterface;

class UpdateProcessor
{
    private TelegramMessageRepository $messageRepo;
    private LeadService $leadService;
    private BotApi $botApi;
    private LoggerInterface $logger;

    public function __construct(
        TelegramMessageRepository $messageRepo,
        LeadService $leadService,
        BotApi $botApi,
        LoggerInterface $logger
    ) {
        $this->messageRepo = $messageRepo;
        $this->leadService = $leadService;
        $this->botApi = $botApi;
        $this->logger = $logger;
    }

    public function process(array $update): void
    {
        $updateId = $update['update_id'];

        // Handle different update types
        if (isset($update['message'])) {
            $this->processMessage($update['message']);
        } elseif (isset($update['edited_message'])) {
            $this->processEditedMessage($update['edited_message']);
        } elseif (isset($update['callback_query'])) {
            $this->processCallbackQuery($update['callback_query']);
        } else {
            $this->logger->info('Unhandled update type', ['update' => $update]);
        }
    }

    private function processMessage(array $message): void
    {
        $chatId = $message['chat']['id'];
        $messageId = $message['message_id'];
        $fromUserId = $message['from']['id'];
        $text = $message['text'] ?? '';

        // Store message in database
        $this->messageRepo->create([
            'telegram_chat_id' => $chatId,
            'telegram_message_id' => $messageId,
            'from_telegram_user_id' => $fromUserId,
            'text' => $text,
            'message_type' => $this->detectMessageType($message),
            'direction' => 'inbound',
            'raw_data' => json_encode($message),
            'message_date' => date('Y-m-d H:i:s', $message['date'])
        ]);

        // Handle commands
        if (str_starts_with($text, '/')) {
            $this->handleCommand($chatId, $text, $fromUserId);
            return;
        }

        // Check if chat is linked to contact
        $chat = $this->messageRepo->getChatByChatId($chatId);
        
        if ($chat && $chat['linked_contact_id']) {
            // Existing contact - log communication
            $this->logger->info('Message from linked contact', [
                'contact_id' => $chat['linked_contact_id'],
                'chat_id' => $chatId
            ]);
        } else {
            // New chat - offer to create lead
            $this->offerLeadCreation($chatId, $fromUserId, $text);
        }
    }

    private function handleCommand(int $chatId, string $text, int $fromUserId): void
    {
        $command = explode(' ', $text)[0];

        switch ($command) {
            case '/start':
                $this->botApi->sendMessage($chatId, 
                    "Welcome to Aurora CRM! 👋\n\n" .
                    "Use /help to see available commands."
                );
                break;

            case '/help':
                $this->botApi->sendMessage($chatId,
                    "Available commands:\n" .
                    "/start - Start conversation\n" .
                    "/link - Link your account to CRM contact\n" .
                    "/status - Check link status\n" .
                    "/help - Show this message"
                );
                break;

            case '/link':
                // Generate link code
                $linkCode = $this->generateLinkCode($chatId, $fromUserId);
                $this->botApi->sendMessage($chatId,
                    "To link your Telegram account to Aurora CRM:\n\n" .
                    "1. Go to: https://auroracrm.example.com/telegram/link\n" .
                    "2. Enter code: `{$linkCode}`\n\n" .
                    "Code expires in 10 minutes."
                );
                break;

            case '/status':
                $chat = $this->messageRepo->getChatByChatId($chatId);
                if ($chat && $chat['linked_contact_id']) {
                    $this->botApi->sendMessage($chatId,
                        "✅ Your account is linked to: {$chat['contact_name']}"
                    );
                } else {
                    $this->botApi->sendMessage($chatId,
                        "❌ Your account is not linked. Use /link to connect."
                    );
                }
                break;

            default:
                $this->botApi->sendMessage($chatId, "Unknown command. Use /help for available commands.");
        }
    }

    private function offerLeadCreation(int $chatId, int $fromUserId, string $text): void
    {
        // Auto-create lead from first message
        $user = $this->botApi->getUser($fromUserId);
        
        $leadData = [
            'first_name' => $user['first_name'] ?? 'Telegram',
            'last_name' => $user['last_name'] ?? 'User',
            'source' => 'Telegram',
            'status' => 'New',
            'notes' => "Initial message: {$text}",
            'telegram_username' => $user['username'] ?? null,
            'telegram_user_id' => $fromUserId
        ];

        $lead = $this->leadService->createFromTelegram($leadData);

        $this->logger->info('Auto-created lead from Telegram', [
            'lead_id' => $lead['id'],
            'chat_id' => $chatId
        ]);

        // Notify user
        $this->botApi->sendMessage($chatId,
            "Thanks for reaching out! We've received your message and will get back to you soon. 😊"
        );
    }

    private function detectMessageType(array $message): string
    {
        if (isset($message['photo'])) return 'photo';
        if (isset($message['document'])) return 'document';
        if (isset($message['voice'])) return 'voice';
        if (isset($message['video'])) return 'video';
        if (isset($message['sticker'])) return 'sticker';
        if (isset($message['location'])) return 'location';
        if (isset($message['contact'])) return 'contact';
        return 'text';
    }

    private function generateLinkCode(int $chatId, int $fromUserId): string
    {
        $code = strtoupper(bin2hex(random_bytes(3)));  // 6-char code
        
        // Store in cache (Redis) with 10-minute expiry
        $redis = new \Redis();
        $redis->connect('127.0.0.1', 6379);
        $redis->setex("telegram_link_code:{$code}", 600, json_encode([
            'chat_id' => $chatId,
            'user_id' => $fromUserId
        ]));
        
        return $code;
    }

    public function hasProcessed(int $updateId): bool
    {
        // Check in cache (Redis)
        $redis = new \Redis();
        $redis->connect('127.0.0.1', 6379);
        return $redis->exists("telegram_update:{$updateId}");
    }

    public function markAsProcessed(int $updateId): void
    {
        // Store in cache with 24-hour expiry
        $redis = new \Redis();
        $redis->connect('127.0.0.1', 6379);
        $redis->setex("telegram_update:{$updateId}", 86400, '1');
    }
}
```

### Sending Messages

**File: `src/Integrations/Telegram/BotApi.php`**

```php
<?php

declare(strict_types=1);

namespace Aurora\Integrations\Telegram;

class BotApi
{
    private string $botToken;

    public function __construct(string $botToken)
    {
        $this->botToken = $botToken;
    }

    public function sendMessage(int $chatId, string $text, array $options = []): array
    {
        return $this->request('sendMessage', array_merge([
            'chat_id' => $chatId,
            'text' => $text,
            'parse_mode' => 'Markdown'
        ], $options));
    }

    public function getUser(int $userId): array
    {
        $result = $this->request('getChat', ['chat_id' => $userId]);
        return $result['result'] ?? [];
    }

    private function request(string $method, array $params): array
    {
        $url = "https://api.telegram.org/bot{$this->botToken}/{$method}";
        
        $ch = curl_init($url);
        curl_setopt($ch, CURLOPT_POST, 1);
        curl_setopt($ch, CURLOPT_POSTFIELDS, json_encode($params));
        curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
        curl_setopt($ch, CURLOPT_HTTPHEADER, ['Content-Type: application/json']);
        
        $response = curl_exec($ch);
        $httpCode = curl_getinfo($ch, CURLINFO_HTTP_CODE);
        curl_close($ch);
        
        if ($httpCode !== 200) {
            throw new \Exception("Telegram API error: HTTP {$httpCode}");
        }
        
        return json_decode($response, true);
    }
}
```

## Local Development with Telegram

### Problem: Telegram requires HTTPS public URL

**Solutions:**

#### Option 1: ngrok (Recommended for local dev)

```bash
# Install ngrok
brew install ngrok  # macOS
# or download from ngrok.com

# Start local server
php -S localhost:8000

# Create tunnel
ngrok http 8000

# Output:
# Forwarding   https://abc123.ngrok.io -> http://localhost:8000

# Set webhook to ngrok URL
curl "https://api.telegram.org/bot<TOKEN>/setWebhook?url=https://abc123.ngrok.io/api/integrations/telegram/webhook"
```

#### Option 2: Cloudflare Tunnel

```bash
# Install cloudflared
brew install cloudflared

# Authenticate
cloudflared tunnel login

# Create tunnel
cloudflared tunnel create aurora-crm

# Run tunnel
cloudflared tunnel --url http://localhost:8000
```

#### Option 3: getUpdates (Polling - for testing only)

```php
<?php
// Delete webhook first
$botToken = getenv('TELEGRAM_BOT_TOKEN');
file_get_contents("https://api.telegram.org/bot{$botToken}/deleteWebhook");

// Poll for updates
$offset = 0;
while (true) {
    $updates = file_get_contents("https://api.telegram.org/bot{$botToken}/getUpdates?offset={$offset}&timeout=30");
    $data = json_decode($updates, true);
    
    foreach ($data['result'] as $update) {
        echo "Processing update: {$update['update_id']}\n";
        // Process update here
        $offset = $update['update_id'] + 1;
    }
    
    sleep(1);
}
```

## Testing Checklist

### Webhook Setup
- [ ] Bot token configured in .env
- [ ] Webhook URL is HTTPS with valid certificate
- [ ] Webhook set successfully (`getWebhookInfo` shows URL)
- [ ] Port is one of: 443, 80, 88, 8443
- [ ] Server responds within 10 seconds
- [ ] IP whitelist configured (if using)

### Login Widget
- [ ] Widget displays on login page
- [ ] Clicking widget opens Telegram auth
- [ ] After auth, user redirected back to CRM
- [ ] HMAC signature verified correctly
- [ ] User created/logged in successfully
- [ ] JWT tokens generated and stored

### Message Handling
- [ ] Incoming messages stored in database
- [ ] Commands (`/start`, `/help`) work correctly
- [ ] Outgoing messages sent successfully
- [ ] Chat linking to contacts works
- [ ] Lead auto-creation from new chats works

### Security
- [ ] Source IP validation working
- [ ] Secret token verified (if set)
- [ ] HMAC signature validation working
- [ ] Rate limiting applied
- [ ] Sensitive data not logged

## Troubleshooting

### Webhook not receiving updates

**Check webhook status:**
```bash
curl "https://api.telegram.org/bot<TOKEN>/getWebhookInfo"
```

**Common issues:**
- Certificate invalid (use Let's Encrypt)
- Port not supported (use 443)
- URL not accessible (firewall blocking)
- Response timeout > 10s

### Login widget not working

**Check:**
- Bot username correct in data-telegram-login
- HMAC verification logic correct
- auth_date not expired (< 24 hours)
- CSP allows telegram.org scripts

### Messages not appearing

**Check:**
- Webhook set correctly
- Update processing not throwing errors
- Database inserts succeeding
- Idempotency not blocking valid updates

## Best Practices

1. **Always verify signatures** (HMAC for login, IP for webhook)
2. **Respond quickly** (< 10s for webhook, or queue for async processing)
3. **Idempotent processing** (track update_id to prevent duplicates)
4. **Rate limit** outgoing messages (20 messages/second to same user)
5. **Log errors** but return 200 OK to prevent endless retries
6. **Store raw payloads** for debugging
7. **Link chats early** to provide better CRM context
8. **Use getUpdates for local development**, webhook for production
9. **Monitor webhook health** (check pending_update_count)
10. **Implement retry logic** for failed outgoing messages

## Additional Resources

- [Telegram Bot API Documentation](https://core.telegram.org/bots/api)
- [Webhook Guide](https://core.telegram.org/bots/webhooks)
- [Login Widget Documentation](https://core.telegram.org/widgets/login)
- [Bot Best Practices](https://core.telegram.org/bots/best-practices)
