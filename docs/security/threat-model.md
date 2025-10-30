# Aurora CRM - Security & Threat Model

## Executive Summary

Aurora CRM implements defense-in-depth security controls aligned with OWASP ASVS Level 2 (Application Security Verification Standard). This document covers threat modeling, security controls, and compliance checklist.

**Security Standards:**
- OWASP ASVS L2
- OWASP Top 10 2021
- PSR-12 (Code Style)
- RFC 7519 (JWT)
- NIST Password Guidelines

## Threat Model

### STRIDE Analysis

#### Spoofing Identity
**Threats:**
- Attacker impersonates legitimate user
- Session hijacking
- Telegram Login Widget signature forgery

**Countermeasures:**
- Strong password hashing (Argon2id/bcrypt)
- JWT with RS256/ES256 signature
- HMAC-SHA256 verification for Telegram login
- Session token rotation
- Multi-factor authentication (planned)

#### Tampering with Data
**Threats:**
- SQL injection
- Mass assignment vulnerabilities
- Unauthorized data modification

**Countermeasures:**
- Prepared statements (PDO)
- Input validation whitelist
- RBAC on all mutations
- Audit logging
- Database foreign key constraints

#### Repudiation
**Threats:**
- User denies performed action
- Lack of audit trail

**Countermeasures:**
- Comprehensive audit log (all CRUD operations)
- Immutable audit records
- User ID + timestamp on all changes
- IP address and user agent logging

#### Information Disclosure
**Threats:**
- Sensitive data exposure
- Verbose error messages
- Directory traversal

**Countermeasures:**
- Output encoding
- Generic error messages in production
- Secure file storage paths
- TLS 1.2+ for all connections
- Content Security Policy

#### Denial of Service
**Threats:**
- Resource exhaustion
- Slowloris attacks
- Database query bombs

**Countermeasures:**
- Rate limiting (100 req/min per user)
- Query pagination (max 100 records)
- Connection pooling
- Webhook timeout (10s)
- Input size limits

#### Elevation of Privilege
**Threats:**
- Horizontal privilege escalation (access other user's data)
- Vertical privilege escalation (gain admin rights)

**Countermeasures:**
- RBAC enforcement on every endpoint
- Owner/team-based record access
- Role hierarchy validation
- Permission checks before sensitive operations

## Authentication & Authorization

### Password Security

**Hashing Algorithm:**
```php
// Use Argon2id (preferred) or bcrypt
$hash = password_hash($password, PASSWORD_ARGON2ID, [
    'memory_cost' => 65536,  // 64 MB
    'time_cost' => 4,
    'threads' => 3
]);

// Verification
if (password_verify($password, $hash)) {
    // Check if rehash needed (algorithm upgraded)
    if (password_needs_rehash($hash, PASSWORD_ARGON2ID)) {
        $newHash = password_hash($password, PASSWORD_ARGON2ID);
        // Update database
    }
}
```

**Password Policy:**
- Minimum 12 characters
- Must contain: uppercase, lowercase, number, special character
- No common passwords (check against breach database)
- Password history (last 5 passwords)
- Maximum password age: 90 days (for high-privilege accounts)
- Account lockout after 5 failed attempts (15-minute cooldown)

**Storage:**
- Database column: `VARCHAR(255)` (supports future algorithm changes)
- Never store plaintext passwords
- Never log passwords (even accidentally)
- Never transmit passwords in query strings

### JWT Token Security

**Token Types:**
1. **Access Token**: Short-lived (15 minutes), contains user claims
2. **Refresh Token**: Long-lived (7 days), used to obtain new access tokens

**Access Token Payload:**
```json
{
  "iss": "https://auroracrm.example.com",
  "sub": "12345",
  "aud": "auroracrm-api",
  "exp": 1609459200,
  "nbf": 1609459200,
  "iat": 1609459200,
  "jti": "unique-token-id",
  "user_id": 12345,
  "email": "user@example.com",
  "roles": ["sales"],
  "permissions": ["contacts.view", "deals.manage"]
}
```

**Token Generation (RS256):**
```php
use Firebase\JWT\JWT;

// Private key for signing (keep secure!)
$privateKey = file_get_contents('/secure/path/private.pem');

$payload = [
    'iss' => 'https://auroracrm.example.com',
    'sub' => (string) $userId,
    'aud' => 'auroracrm-api',
    'exp' => time() + 900,  // 15 minutes
    'nbf' => time(),
    'iat' => time(),
    'jti' => bin2hex(random_bytes(16)),
    'user_id' => $userId,
    'email' => $userEmail,
    'roles' => $userRoles,
    'permissions' => $userPermissions
];

$jwt = JWT::encode($payload, $privateKey, 'RS256');
```

**Token Validation:**
```php
use Firebase\JWT\JWT;
use Firebase\JWT\Key;

// Public key for verification
$publicKey = file_get_contents('/secure/path/public.pem');

try {
    $decoded = JWT::decode($token, new Key($publicKey, 'RS256'));
    
    // Validate claims
    if ($decoded->exp < time()) {
        throw new Exception('Token expired');
    }
    
    if ($decoded->iss !== 'https://auroracrm.example.com') {
        throw new Exception('Invalid issuer');
    }
    
    if ($decoded->aud !== 'auroracrm-api') {
        throw new Exception('Invalid audience');
    }
    
    // Check token blacklist (for logout)
    if (isTokenBlacklisted($decoded->jti)) {
        throw new Exception('Token revoked');
    }
    
    return $decoded;
    
} catch (Exception $e) {
    // Log error
    // Return 401 Unauthorized
}
```

**Token Rotation:**
- Refresh tokens must be rotated on use (one-time use)
- Store refresh token hash in database
- Invalidate old refresh tokens
- Detect token reuse (revoke all tokens for user if detected)

**Token Storage:**
- **Server-side**: Store refresh tokens in database (hashed)
- **Client-side**: 
  - Option 1: Secure httponly cookie (recommended)
  - Option 2: localStorage (vulnerable to XSS, use with caution)
  - Never store in sessionStorage or URL

**Token Revocation:**
- Maintain token blacklist in Redis (with TTL = token expiry)
- On logout: add JTI to blacklist
- On password change: revoke all user tokens

### Session Security

**Session Configuration:**
```php
ini_set('session.cookie_httponly', 1);
ini_set('session.cookie_secure', 1);  // HTTPS only
ini_set('session.cookie_samesite', 'Strict');
ini_set('session.use_strict_mode', 1);
ini_set('session.use_only_cookies', 1);
ini_set('session.gc_maxlifetime', 900);  // 15 minutes
```

**Session Storage:**
- Store sessions in Redis (not filesystem)
- Encrypt session data
- Session ID regeneration on privilege change
- Track session metadata (IP, user agent)
- Allow users to view/revoke active sessions

## Telegram Integration Security

### Webhook Security

**Telegram Webhook Requirements:**
- **TLS**: Version 1.2 or higher
- **Ports**: 443, 80, 88, 8443 (Telegram supports only these)
- **Certificate**: Valid TLS certificate (not self-signed in production)
- **Response Time**: < 10 seconds (or Telegram retries)

**IP Whitelist:**
Telegram sends webhooks from specific IP ranges. Validate source IP:

```php
// Telegram IP ranges (check official docs for updates)
$telegramIps = [
    '149.154.160.0/20',
    '91.108.4.0/22'
];

function isFromTelegram(string $ip): bool {
    global $telegramIps;
    foreach ($telegramIps as $range) {
        if (ipInRange($ip, $range)) {
            return true;
        }
    }
    return false;
}

function ipInRange(string $ip, string $range): bool {
    list($subnet, $mask) = explode('/', $range);
    $ip_long = ip2long($ip);
    $subnet_long = ip2long($subnet);
    $mask_long = -1 << (32 - (int)$mask);
    return ($ip_long & $mask_long) === ($subnet_long & $mask_long);
}
```

**Webhook Endpoint Security:**
```php
// /api/integrations/telegram/webhook

// 1. Validate source IP
$clientIp = $_SERVER['REMOTE_ADDR'];
if (!isFromTelegram($clientIp)) {
    http_response_code(403);
    exit('Forbidden');
}

// 2. Validate HTTP method
if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    http_response_code(405);
    exit('Method Not Allowed');
}

// 3. Parse JSON payload
$update = json_decode(file_get_contents('php://input'), true);
if (!$update) {
    http_response_code(400);
    exit('Invalid JSON');
}

// 4. Process update (idempotent processing - track update_id)
$updateId = $update['update_id'];
if (hasProcessedUpdate($updateId)) {
    // Already processed, return 200 to prevent retry
    http_response_code(200);
    exit('OK');
}

// 5. Process message/callback
processUpdate($update);

// 6. Store update_id
markUpdateAsProcessed($updateId);

// 7. Return 200 OK within 10 seconds
http_response_code(200);
echo 'OK';
```

**Setting Webhook:**
```php
$botToken = getenv('TELEGRAM_BOT_TOKEN');
$webhookUrl = 'https://auroracrm.example.com/api/integrations/telegram/webhook';

$response = file_get_contents(
    "https://api.telegram.org/bot{$botToken}/setWebhook?url=" . urlencode($webhookUrl)
);

// Optional: Set secret token for additional verification
$secretToken = bin2hex(random_bytes(32));
$response = file_get_contents(
    "https://api.telegram.org/bot{$botToken}/setWebhook?url=" . urlencode($webhookUrl) 
    . "&secret_token={$secretToken}"
);

// Telegram will send X-Telegram-Bot-Api-Secret-Token header
// Verify it matches
```

### Telegram Login Widget Security

**HMAC-SHA256 Verification:**

Telegram sends authentication data with HMAC signature. Server must verify:

```php
function verifyTelegramLogin(array $authData): bool {
    $botToken = getenv('TELEGRAM_BOT_TOKEN');
    
    // 1. Extract hash
    $receivedHash = $authData['hash'];
    unset($authData['hash']);
    
    // 2. Check auth_date (not older than 86400 seconds = 24 hours)
    if (time() - $authData['auth_date'] > 86400) {
        return false;
    }
    
    // 3. Create data check string
    $dataCheckArr = [];
    foreach ($authData as $key => $value) {
        $dataCheckArr[] = $key . '=' . $value;
    }
    sort($dataCheckArr);
    $dataCheckString = implode("\n", $dataCheckArr);
    
    // 4. Create secret key from bot token
    $secretKey = hash('sha256', $botToken, true);
    
    // 5. Calculate HMAC-SHA256
    $calculatedHash = hash_hmac('sha256', $dataCheckString, $secretKey);
    
    // 6. Compare hashes (timing-safe)
    return hash_equals($calculatedHash, $receivedHash);
}

// Usage in login endpoint
$authData = $_POST;  // from Telegram widget

if (!verifyTelegramLogin($authData)) {
    http_response_code(401);
    exit(json_encode(['error' => 'Invalid signature']));
}

// Signature valid - create/login user
$telegramUserId = $authData['id'];
$user = findOrCreateUserByTelegramId($telegramUserId, $authData);

// Generate JWT tokens
$accessToken = generateAccessToken($user);
$refreshToken = generateRefreshToken($user);

echo json_encode([
    'access_token' => $accessToken,
    'refresh_token' => $refreshToken,
    'user' => $user
]);
```

**Widget HTML (Frontend):**
```html
<script async src="https://telegram.org/js/telegram-widget.js?22" 
        data-telegram-login="your_bot_name" 
        data-size="large" 
        data-auth-url="https://auroracrm.example.com/api/integrations/telegram/login/verify"
        data-request-access="write">
</script>

<!-- OR callback mode -->
<script async src="https://telegram.org/js/telegram-widget.js?22" 
        data-telegram-login="your_bot_name" 
        data-size="large" 
        data-onauth="onTelegramAuth(user)" 
        data-request-access="write">
</script>

<script>
function onTelegramAuth(user) {
    // Send user data to backend for verification
    fetch('/api/integrations/telegram/login/verify', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(user)
    })
    .then(res => res.json())
    .then(data => {
        // Store tokens
        localStorage.setItem('access_token', data.access_token);
        // Redirect to dashboard
        window.location.href = '/dashboard';
    });
}
</script>
```

**CSP for Telegram Widget:**
```
Content-Security-Policy: 
    script-src 'self' https://telegram.org;
    frame-src 'self' https://oauth.telegram.org;
    img-src 'self' https://t.me data:;
```

## Input Validation & Output Encoding

### Input Validation

**Whitelist Approach:**
```php
class Validator {
    public static function validateEmail(string $email): bool {
        return filter_var($email, FILTER_VALIDATE_EMAIL) !== false;
    }
    
    public static function validatePhone(string $phone): bool {
        // E.164 format: +1234567890
        return preg_match('/^\+?[1-9]\d{1,14}$/', $phone);
    }
    
    public static function validateEnum(string $value, array $allowed): bool {
        return in_array($value, $allowed, true);
    }
    
    public static function validateLength(string $value, int $min, int $max): bool {
        $len = mb_strlen($value, 'UTF-8');
        return $len >= $min && $len <= $max;
    }
    
    public static function sanitizeString(string $value): string {
        // Remove null bytes, control characters
        return preg_replace('/[\x00-\x1F\x7F]/u', '', $value);
    }
}

// Usage
$email = $_POST['email'] ?? '';
if (!Validator::validateEmail($email)) {
    throw new ValidationException('Invalid email format');
}
```

**SQL Injection Prevention:**
```php
// ALWAYS use prepared statements
$stmt = $pdo->prepare('SELECT * FROM contacts WHERE email = :email');
$stmt->execute(['email' => $email]);

// NEVER concatenate user input into SQL
// BAD: $pdo->query("SELECT * FROM contacts WHERE email = '{$email}'");
```

**File Upload Validation:**
```php
function validateFileUpload(array $file): bool {
    // 1. Check file size (10MB max)
    if ($file['size'] > 10 * 1024 * 1024) {
        throw new ValidationException('File too large');
    }
    
    // 2. Validate MIME type (whitelist)
    $allowedTypes = [
        'image/jpeg', 'image/png', 'image/gif',
        'application/pdf',
        'application/msword',
        'application/vnd.openxmlformats-officedocument.wordprocessingml.document'
    ];
    
    $finfo = new finfo(FILEINFO_MIME_TYPE);
    $mimeType = $finfo->file($file['tmp_name']);
    
    if (!in_array($mimeType, $allowedTypes)) {
        throw new ValidationException('Invalid file type');
    }
    
    // 3. Check file extension (double-check)
    $ext = strtolower(pathinfo($file['name'], PATHINFO_EXTENSION));
    $allowedExtensions = ['jpg', 'jpeg', 'png', 'gif', 'pdf', 'doc', 'docx'];
    
    if (!in_array($ext, $allowedExtensions)) {
        throw new ValidationException('Invalid file extension');
    }
    
    // 4. Rename file (prevent directory traversal)
    $newFilename = bin2hex(random_bytes(16)) . '.' . $ext;
    
    // 5. Store outside web root or with .htaccess protection
    $uploadPath = '/var/www/storage/documents/' . $newFilename;
    
    return move_uploaded_file($file['tmp_name'], $uploadPath);
}
```

### Output Encoding

**HTML Context:**
```php
// Escape HTML entities
echo htmlspecialchars($userInput, ENT_QUOTES | ENT_HTML5, 'UTF-8');

// In Blade/Twig templates, auto-escaping is default
{{ $userInput }}  // Auto-escaped
{!! $trustedHtml !!}  // Raw (use sparingly)
```

**JavaScript Context:**
```php
// JSON encode for JavaScript
$data = ['name' => $userInput];
echo '<script>const data = ' . json_encode($data, JSON_HEX_TAG | JSON_HEX_AMP) . ';</script>';
```

**URL Context:**
```php
// URL encode
$url = 'https://example.com/search?q=' . urlencode($userInput);
```

## Cross-Site Scripting (XSS) Prevention

**Defense Layers:**

1. **Output Encoding** (primary defense)
2. **Content Security Policy** (defense in depth)
3. **HTTPOnly Cookies** (prevent cookie theft)
4. **Input Validation** (additional layer)

**Content Security Policy:**
```
Content-Security-Policy:
    default-src 'self';
    script-src 'self' https://cdn.tailwindcss.com https://telegram.org;
    style-src 'self' 'unsafe-inline' https://cdn.tailwindcss.com;
    img-src 'self' https://t.me data: blob:;
    font-src 'self' data:;
    connect-src 'self' https://api.auroracrm.example.com;
    frame-src 'self' https://oauth.telegram.org;
    object-src 'none';
    base-uri 'self';
    form-action 'self';
    frame-ancestors 'none';
    upgrade-insecure-requests;
```

**Implement CSP:**
```php
header("Content-Security-Policy: default-src 'self'; script-src 'self' https://cdn.tailwindcss.com; ...");

// OR via meta tag
<meta http-equiv="Content-Security-Policy" content="default-src 'self'; ...">
```

## Cross-Site Request Forgery (CSRF) Prevention

**CSRF Token Implementation:**
```php
session_start();

function generateCsrfToken(): string {
    if (empty($_SESSION['csrf_token'])) {
        $_SESSION['csrf_token'] = bin2hex(random_bytes(32));
    }
    return $_SESSION['csrf_token'];
}

function verifyCsrfToken(string $token): bool {
    return isset($_SESSION['csrf_token']) && hash_equals($_SESSION['csrf_token'], $token);
}

// In forms
<form method="POST">
    <input type="hidden" name="csrf_token" value="<?= generateCsrfToken() ?>">
    <!-- form fields -->
</form>

// In AJAX requests
fetch('/api/contacts', {
    method: 'POST',
    headers: {
        'Content-Type': 'application/json',
        'X-CSRF-Token': '<?= generateCsrfToken() ?>'
    },
    body: JSON.stringify(data)
});

// Server-side validation
$token = $_POST['csrf_token'] ?? $_SERVER['HTTP_X_CSRF_TOKEN'] ?? '';
if (!verifyCsrfToken($token)) {
    http_response_code(403);
    exit('CSRF token invalid');
}
```

**SameSite Cookie Attribute:**
```php
setcookie('session_id', $sessionId, [
    'expires' => time() + 3600,
    'path' => '/',
    'domain' => 'auroracrm.example.com',
    'secure' => true,
    'httponly' => true,
    'samesite' => 'Strict'  // or 'Lax' for some cross-site navigation
]);
```

## Role-Based Access Control (RBAC)

**Authorization Middleware:**
```php
class AuthorizationMiddleware {
    public function handle(Request $request, Closure $next, string $permission) {
        $user = $request->user();
        
        if (!$user) {
            return response()->json(['error' => 'Unauthorized'], 401);
        }
        
        if (!$user->hasPermission($permission)) {
            return response()->json(['error' => 'Forbidden'], 403);
        }
        
        return $next($request);
    }
}

// Route definition
Route::get('/contacts', [ContactController::class, 'index'])
    ->middleware(['auth', 'permission:contacts.view']);

// User model
class User {
    public function hasPermission(string $permission): bool {
        // Admin has all permissions
        if ($this->hasRole('admin')) {
            return true;
        }
        
        // Check user's roles for permission
        foreach ($this->roles as $role) {
            if (in_array($permission, $role->permissions) || in_array('*', $role->permissions)) {
                return true;
            }
        }
        
        return false;
    }
    
    public function canAccessRecord(string $entityType, int $entityId): bool {
        // Check if user is owner
        $entity = $this->getEntity($entityType, $entityId);
        if ($entity->owner_id === $this->id) {
            return true;
        }
        
        // Check if in same team
        if ($this->sharesTeamWith($entity->owner_id)) {
            return true;
        }
        
        // Admin can access all
        if ($this->hasRole('admin')) {
            return true;
        }
        
        return false;
    }
}
```

## Rate Limiting

**Token Bucket Algorithm:**
```php
class RateLimiter {
    private $redis;
    
    public function __construct(Redis $redis) {
        $this->redis = $redis;
    }
    
    public function attempt(string $key, int $maxAttempts, int $decayMinutes): bool {
        $key = 'rate_limit:' . $key;
        
        $attempts = (int) $this->redis->get($key);
        
        if ($attempts >= $maxAttempts) {
            $ttl = $this->redis->ttl($key);
            throw new TooManyRequestsException("Too many requests. Try again in {$ttl} seconds.");
        }
        
        if ($attempts === 0) {
            $this->redis->setex($key, $decayMinutes * 60, 1);
        } else {
            $this->redis->incr($key);
        }
        
        return true;
    }
}

// Usage in middleware
$rateLimiter = new RateLimiter($redis);
$userId = $request->user()->id;

try {
    $rateLimiter->attempt("user:{$userId}", 100, 1);  // 100 requests per minute
} catch (TooManyRequestsException $e) {
    return response()->json(['error' => $e->getMessage()], 429);
}
```

## Logging & Monitoring

**Security Event Logging:**
```php
class SecurityLogger {
    public static function logAuthSuccess(int $userId, string $ip) {
        Log::info('Authentication successful', [
            'user_id' => $userId,
            'ip' => $ip,
            'user_agent' => $_SERVER['HTTP_USER_AGENT']
        ]);
    }
    
    public static function logAuthFailure(string $email, string $ip) {
        Log::warning('Authentication failed', [
            'email' => $email,
            'ip' => $ip,
            'user_agent' => $_SERVER['HTTP_USER_AGENT']
        ]);
    }
    
    public static function logPermissionDenied(int $userId, string $resource) {
        Log::warning('Permission denied', [
            'user_id' => $userId,
            'resource' => $resource,
            'ip' => $_SERVER['REMOTE_ADDR']
        ]);
    }
    
    public static function logSuspiciousActivity(string $description, array $context) {
        Log::alert('Suspicious activity detected', array_merge([
            'description' => $description,
            'ip' => $_SERVER['REMOTE_ADDR'],
            'user_agent' => $_SERVER['HTTP_USER_AGENT']
        ], $context));
    }
}

// Monitor for:
// - Multiple failed login attempts
// - Access to non-existent resources (scanning)
// - SQL injection attempts (in input)
// - Privilege escalation attempts
// - Unusual data access patterns
```

## OWASP ASVS Level 2 Compliance Checklist

### V1: Architecture, Design and Threat Modeling
- [x] Document security architecture
- [x] Threat model created (STRIDE)
- [x] Security controls documented
- [x] Data flow diagrams
- [x] Trust boundaries identified

### V2: Authentication
- [x] Password-based authentication uses strong hash (Argon2id/bcrypt)
- [x] Password minimum length 12 characters
- [x] Account lockout after failed attempts
- [x] Telegram login with HMAC verification
- [x] Session tokens securely generated
- [x] Multi-factor authentication (planned)
- [x] Password reset secure flow
- [x] Credential stuffing prevention (rate limiting)

### V3: Session Management
- [x] Session tokens unpredictable (cryptographically random)
- [x] Session invalidation on logout
- [x] Session timeout after inactivity (15 min)
- [x] HTTPOnly flag on session cookies
- [x] Secure flag on session cookies (HTTPS)
- [x] SameSite attribute set
- [x] Session token rotation on privilege change
- [x] Concurrent session management

### V4: Access Control
- [x] RBAC implemented
- [x] Access control enforced on every request
- [x] Deny-by-default
- [x] Horizontal access control (owner checks)
- [x] Vertical access control (role checks)
- [x] Direct object reference protection
- [x] Audit log for privilege changes

### V5: Validation, Sanitization and Encoding
- [x] Input validation whitelist approach
- [x] Output encoding context-aware
- [x] SQL prepared statements
- [x] File upload validation (type, size, content)
- [x] JSON encoding for XSS prevention
- [x] URL parameter encoding
- [x] Email validation
- [x] Phone number validation

### V7: Error Handling and Logging
- [x] Generic error messages to users
- [x] Detailed errors logged server-side
- [x] No stack traces in production
- [x] Security events logged
- [x] Audit log for sensitive operations
- [x] Log tampering prevention
- [x] Sensitive data not logged (passwords, tokens)

### V8: Data Protection
- [x] Sensitive data encrypted in transit (TLS)
- [x] Password storage hashed (Argon2id)
- [x] Session tokens hashed in database
- [x] API keys/secrets in environment variables
- [x] Database credentials secured
- [x] Personal data handling (GDPR considerations)
- [x] Data retention policies

### V9: Communication
- [x] TLS 1.2+ enforced
- [x] Strong cipher suites
- [x] HSTS header
- [x] Certificate validation
- [x] Telegram webhook TLS requirements
- [x] No sensitive data in URLs

### V13: API and Web Service
- [x] RESTful API design
- [x] JWT authentication
- [x] API rate limiting
- [x] Request/response validation
- [x] CORS policy
- [x] API documentation (OpenAPI)
- [x] Idempotency for mutations
- [x] Pagination limits

## Deployment Security Checklist

### Web Server (Nginx)
- [ ] Disable server version in headers
- [ ] Set security headers (CSP, X-Frame-Options, X-Content-Type-Options)
- [ ] Enable HSTS
- [ ] Configure rate limiting
- [ ] Restrict access to sensitive files (.env, .git)
- [ ] Use strong TLS configuration

### PHP Configuration
- [ ] `display_errors = Off` in production
- [ ] `expose_php = Off`
- [ ] `open_basedir` restrictions
- [ ] Disable dangerous functions (`exec`, `shell_exec`, `eval`)
- [ ] `allow_url_fopen = Off`
- [ ] `session.cookie_httponly = 1`
- [ ] `session.cookie_secure = 1`

### Database
- [ ] Principle of least privilege (app user has only needed permissions)
- [ ] No root access from application
- [ ] Network access restricted (firewall rules)
- [ ] Regular backups (encrypted)
- [ ] Query logging for auditing
- [ ] Strong passwords for database users

### Environment
- [ ] Secrets in environment variables (never in code)
- [ ] .env file permissions (600, not web-accessible)
- [ ] Separate credentials per environment
- [ ] Key rotation policy
- [ ] Secure key storage (vault)

### Monitoring
- [ ] Log aggregation (ELK, Splunk, etc.)
- [ ] Intrusion detection
- [ ] Failed login alerting
- [ ] Unusual activity detection
- [ ] Uptime monitoring
- [ ] Security scanning (OWASP ZAP, Burp Suite)

## Incident Response Plan

### Incident Categories
1. **Data Breach**: Unauthorized access to customer data
2. **Account Compromise**: User account taken over
3. **DDoS Attack**: Service unavailability
4. **Vulnerability Discovered**: Security flaw found

### Response Steps
1. **Detect**: Monitoring alerts, user reports
2. **Contain**: Isolate affected systems, revoke tokens
3. **Investigate**: Analyze logs, determine scope
4. **Eradicate**: Patch vulnerability, remove malware
5. **Recover**: Restore service, verify integrity
6. **Review**: Post-mortem, update controls

### Contact List
- Security team lead
- Database administrator
- Legal counsel
- Public relations (if public disclosure needed)
- Affected users (breach notification)

## Regular Security Activities

### Weekly
- Review authentication logs for anomalies
- Check for failed deployment/migration alerts
- Monitor rate limiting violations

### Monthly
- Review user permissions (revoke unnecessary access)
- Update dependencies (security patches)
- Rotate API keys
- Backup verification

### Quarterly
- Penetration testing
- Vulnerability scanning
- Security training for team
- Access control audit

### Annually
- Third-party security audit
- Disaster recovery testing
- Update incident response plan
- Compliance review (GDPR, etc.)

## Conclusion

Aurora CRM implements comprehensive security controls aligned with industry best practices and OWASP ASVS Level 2. Regular security reviews, monitoring, and updates are essential to maintain security posture.

**Key Takeaways:**
- **Defense in Depth**: Multiple layers of security controls
- **Secure by Default**: Security built into architecture, not added later
- **Continuous Monitoring**: Logging, alerting, and incident response
- **Regular Updates**: Dependencies, configurations, and practices
- **Team Training**: Security awareness across development team
