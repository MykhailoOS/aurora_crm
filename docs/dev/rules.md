# Aurora CRM - Development Rules & Standards

## Code Style Standards

### PSR-12: Extended Coding Style

Aurora CRM follows **[PSR-12](https://www.php-fig.org/psr/psr-12/)** coding style standard.

**Key Requirements:**

#### Files
```php
<?php

declare(strict_types=1);

namespace Aurora\Domain\Contacts;

use Aurora\Domain\Users\User;
use Aurora\Repositories\ContactRepository;

class ContactService
{
    // Class content
}
```

- **Declare statements**: Always use `declare(strict_types=1);`
- **Namespace**: One line per namespace
- **Imports**: One `use` statement per line, alphabetically sorted
- **Line length**: Soft limit 120 characters, hard limit 160 characters
- **Indentation**: 4 spaces (no tabs)
- **Line ending**: Unix LF (`\n`)
- **File encoding**: UTF-8 without BOM

#### Classes

```php
<?php

declare(strict_types=1);

namespace Aurora\Api;

class ContactController extends BaseController
{
    private ContactService $contactService;
    private Validator $validator;

    public function __construct(ContactService $contactService, Validator $validator)
    {
        $this->contactService = $contactService;
        $this->validator = $validator;
    }

    public function index(Request $request): JsonResponse
    {
        $filters = $request->query('filter', []);
        $page = (int) $request->query('page', 1);
        $perPage = (int) $request->query('per_page', 25);

        $contacts = $this->contactService->paginate($filters, $page, $perPage);

        return $this->json($contacts);
    }

    public function store(Request $request): JsonResponse
    {
        $data = $request->json();

        $this->validator->validate($data, [
            'first_name' => 'required|string|max:100',
            'last_name' => 'required|string|max:100',
            'email' => 'nullable|email',
            'owner_id' => 'required|integer|exists:users,id'
        ]);

        $contact = $this->contactService->create($data);

        return $this->json($contact, 201);
    }
}
```

- **Opening braces**: Same line for classes, methods, functions
- **Visibility**: Always declare (`public`, `private`, `protected`)
- **Type hints**: Use wherever possible (arguments, return types, properties)
- **Constants**: `UPPER_CASE_WITH_UNDERSCORES`
- **Properties**: `$camelCase`
- **Methods**: `camelCase()`

#### Control Structures

```php
if ($condition) {
    // Code
} elseif ($otherCondition) {
    // Code
} else {
    // Code
}

foreach ($items as $item) {
    // Code
}

while ($condition) {
    // Code
}

switch ($value) {
    case 1:
        // Code
        break;
    case 2:
        // Code
        break;
    default:
        // Code
}
```

- **Spaces**: After keywords, around operators
- **Braces**: Always use, even for single statements
- **Line breaks**: Opening brace on same line

### PSR-7: HTTP Message Interfaces

While Aurora CRM uses a custom lightweight framework, we follow **[PSR-7](https://www.php-fig.org/psr/psr-7/)** concepts for HTTP messages.

**Request Interface Concept:**
```php
interface RequestInterface
{
    public function getMethod(): string;
    public function getUri(): UriInterface;
    public function getHeaders(): array;
    public function getHeader(string $name): array;
    public function getBody(): StreamInterface;
}
```

**Response Interface Concept:**
```php
interface ResponseInterface
{
    public function getStatusCode(): int;
    public function getReasonPhrase(): string;
    public function getHeaders(): array;
    public function getBody(): StreamInterface;
}
```

**Implementation Example:**
```php
class Request
{
    private string $method;
    private array $headers;
    private array $query;
    private array $body;

    public function getMethod(): string
    {
        return $this->method;
    }

    public function query(string $key, $default = null)
    {
        return $this->query[$key] ?? $default;
    }

    public function json(): array
    {
        return json_decode(file_get_contents('php://input'), true) ?? [];
    }

    public function header(string $name): ?string
    {
        $name = strtolower($name);
        return $this->headers[$name] ?? null;
    }
}

class JsonResponse
{
    private int $statusCode;
    private array $data;

    public function __construct(array $data, int $statusCode = 200)
    {
        $this->data = $data;
        $this->statusCode = $statusCode;
    }

    public function send(): void
    {
        http_response_code($this->statusCode);
        header('Content-Type: application/json');
        echo json_encode($this->data, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
    }
}
```

## Architecture Patterns

### Repository Pattern

**Interface:**
```php
namespace Aurora\Repositories;

interface ContactRepositoryInterface
{
    public function find(int $id): ?array;
    public function findAll(array $filters = []): array;
    public function create(array $data): array;
    public function update(int $id, array $data): bool;
    public function delete(int $id): bool;
    public function paginate(array $filters, int $page, int $perPage): array;
}
```

**Implementation:**
```php
namespace Aurora\Repositories;

use PDO;

class ContactRepository implements ContactRepositoryInterface
{
    private PDO $pdo;

    public function __construct(PDO $pdo)
    {
        $this->pdo = $pdo;
    }

    public function find(int $id): ?array
    {
        $stmt = $this->pdo->prepare('
            SELECT * FROM contacts WHERE id = :id
        ');
        $stmt->execute(['id' => $id]);
        $result = $stmt->fetch(PDO::FETCH_ASSOC);

        return $result ?: null;
    }

    public function create(array $data): array
    {
        $stmt = $this->pdo->prepare('
            INSERT INTO contacts (first_name, last_name, email, owner_id, created_at)
            VALUES (:first_name, :last_name, :email, :owner_id, NOW())
        ');

        $stmt->execute([
            'first_name' => $data['first_name'],
            'last_name' => $data['last_name'],
            'email' => $data['email'] ?? null,
            'owner_id' => $data['owner_id']
        ]);

        $id = (int) $this->pdo->lastInsertId();
        return $this->find($id);
    }

    public function paginate(array $filters, int $page, int $perPage): array
    {
        $offset = ($page - 1) * $perPage;

        // Build WHERE clause
        $where = ['1=1'];
        $params = [];

        if (!empty($filters['owner_id'])) {
            $where[] = 'owner_id = :owner_id';
            $params['owner_id'] = $filters['owner_id'];
        }

        if (!empty($filters['search'])) {
            $where[] = '(first_name LIKE :search OR last_name LIKE :search OR email LIKE :search)';
            $params['search'] = '%' . $filters['search'] . '%';
        }

        $whereClause = implode(' AND ', $where);

        // Get total count
        $countStmt = $this->pdo->prepare("SELECT COUNT(*) FROM contacts WHERE {$whereClause}");
        $countStmt->execute($params);
        $total = (int) $countStmt->fetchColumn();

        // Get paginated data
        $stmt = $this->pdo->prepare("
            SELECT * FROM contacts 
            WHERE {$whereClause}
            ORDER BY created_at DESC
            LIMIT :limit OFFSET :offset
        ");

        foreach ($params as $key => $value) {
            $stmt->bindValue($key, $value);
        }
        $stmt->bindValue('limit', $perPage, PDO::PARAM_INT);
        $stmt->bindValue('offset', $offset, PDO::PARAM_INT);

        $stmt->execute();
        $data = $stmt->fetchAll(PDO::FETCH_ASSOC);

        return [
            'data' => $data,
            'meta' => [
                'current_page' => $page,
                'per_page' => $perPage,
                'total' => $total,
                'last_page' => (int) ceil($total / $perPage),
                'from' => $offset + 1,
                'to' => min($offset + $perPage, $total)
            ]
        ];
    }
}
```

### Service Layer

```php
namespace Aurora\Services;

use Aurora\Repositories\ContactRepository;
use Aurora\Services\AuditService;
use Aurora\Exceptions\ValidationException;

class ContactService
{
    private ContactRepository $contactRepo;
    private AuditService $auditService;

    public function __construct(ContactRepository $contactRepo, AuditService $auditService)
    {
        $this->contactRepo = $contactRepo;
        $this->auditService = $auditService;
    }

    public function create(array $data, int $userId): array
    {
        // Business logic
        if (empty($data['owner_id'])) {
            $data['owner_id'] = $userId;
        }

        // Create contact
        $contact = $this->contactRepo->create($data);

        // Audit log
        $this->auditService->log('contact', $contact['id'], 'create', null, $contact, $userId);

        return $contact;
    }

    public function update(int $id, array $data, int $userId): array
    {
        $existing = $this->contactRepo->find($id);

        if (!$existing) {
            throw new ValidationException('Contact not found');
        }

        // Authorization check
        if (!$this->canAccess($existing, $userId)) {
            throw new UnauthorizedException('You do not have permission to update this contact');
        }

        $this->contactRepo->update($id, $data);
        $updated = $this->contactRepo->find($id);

        // Audit log
        $this->auditService->log('contact', $id, 'update', $existing, $updated, $userId);

        return $updated;
    }

    private function canAccess(array $contact, int $userId): bool
    {
        // Implement RBAC logic
        return $contact['owner_id'] === $userId || $this->userIsAdmin($userId);
    }
}
```

## Database Guidelines

### Query Optimization

**Always use prepared statements:**
```php
// GOOD
$stmt = $pdo->prepare('SELECT * FROM contacts WHERE email = :email');
$stmt->execute(['email' => $email]);

// BAD - SQL injection vulnerability
$result = $pdo->query("SELECT * FROM contacts WHERE email = '{$email}'");
```

**Use indexes for filter columns:**
```sql
-- Index on commonly filtered columns
CREATE INDEX idx_contacts_owner_status ON contacts(owner_id, status);

-- Composite index for multi-column queries
CREATE INDEX idx_deals_pipeline_stage ON deals(pipeline_id, stage_id, status);
```

**Avoid SELECT *:**
```php
// GOOD - Select only needed columns
$stmt = $pdo->prepare('SELECT id, first_name, last_name, email FROM contacts WHERE id = :id');

// BAD - Fetches all columns (wasteful)
$stmt = $pdo->prepare('SELECT * FROM contacts WHERE id = :id');
```

**Use EXPLAIN to analyze queries:**
```sql
EXPLAIN SELECT c.*, a.name as account_name 
FROM contacts c 
LEFT JOIN accounts a ON c.account_id = a.id 
WHERE c.owner_id = 123;
```

**Limit result sets:**
```php
// Always paginate large result sets
$stmt = $pdo->prepare('SELECT * FROM contacts LIMIT :limit OFFSET :offset');
$stmt->bindValue('limit', 25, PDO::PARAM_INT);
$stmt->bindValue('offset', 0, PDO::PARAM_INT);
```

### Migrations

**File naming convention:**
```
db/migrations/
├── 001_initial_schema.sql
├── 002_add_telegram_columns.sql
├── 003_create_custom_fields.sql
└── 004_add_indexes.sql
```

**Migration structure:**
```sql
-- Migration: 002_add_telegram_columns.sql
-- Description: Add Telegram integration columns
-- Date: 2024-01-15

-- UP
ALTER TABLE users 
ADD COLUMN telegram_id BIGINT NULL UNIQUE AFTER email;

CREATE TABLE telegram_accounts (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT UNSIGNED NOT NULL UNIQUE,
    telegram_user_id BIGINT NOT NULL UNIQUE,
    username VARCHAR(100) NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- DOWN (for rollback)
-- DROP TABLE telegram_accounts;
-- ALTER TABLE users DROP COLUMN telegram_id;
```

## Error Handling

### Custom Exceptions

```php
namespace Aurora\Exceptions;

class ValidationException extends \Exception
{
    private array $errors;

    public function __construct(string $message, array $errors = [])
    {
        parent::__construct($message);
        $this->errors = $errors;
    }

    public function getErrors(): array
    {
        return $this->errors;
    }
}

class UnauthorizedException extends \Exception {}
class NotFoundException extends \Exception {}
class RateLimitException extends \Exception {}
```

### Global Exception Handler

```php
set_exception_handler(function (Throwable $e) {
    $statusCode = 500;
    $errorCode = 'internal_error';
    $message = 'An error occurred';
    $details = [];

    if ($e instanceof ValidationException) {
        $statusCode = 422;
        $errorCode = 'validation_error';
        $message = $e->getMessage();
        $details = $e->getErrors();
    } elseif ($e instanceof UnauthorizedException) {
        $statusCode = 401;
        $errorCode = 'unauthorized';
        $message = $e->getMessage();
    } elseif ($e instanceof NotFoundException) {
        $statusCode = 404;
        $errorCode = 'not_found';
        $message = $e->getMessage();
    } elseif ($e instanceof RateLimitException) {
        $statusCode = 429;
        $errorCode = 'rate_limit_exceeded';
        $message = $e->getMessage();
    }

    // Log error
    error_log(sprintf(
        '[%s] %s: %s in %s:%d',
        date('Y-m-d H:i:s'),
        get_class($e),
        $e->getMessage(),
        $e->getFile(),
        $e->getLine()
    ));

    // Return JSON error
    http_response_code($statusCode);
    header('Content-Type: application/json');
    echo json_encode([
        'error' => [
            'code' => $errorCode,
            'message' => $message,
            'details' => $details
        ]
    ], JSON_UNESCAPED_UNICODE);
});
```

## Testing

### Unit Tests (PHPUnit)

```php
namespace Tests\Unit\Services;

use PHPUnit\Framework\TestCase;
use Aurora\Services\ContactService;
use Aurora\Repositories\ContactRepository;
use Aurora\Exceptions\ValidationException;

class ContactServiceTest extends TestCase
{
    private ContactService $contactService;
    private ContactRepository $contactRepo;

    protected function setUp(): void
    {
        $this->contactRepo = $this->createMock(ContactRepository::class);
        $this->contactService = new ContactService($this->contactRepo);
    }

    public function testCreateContact(): void
    {
        $data = [
            'first_name' => 'John',
            'last_name' => 'Doe',
            'email' => 'john@example.com',
            'owner_id' => 1
        ];

        $expected = array_merge(['id' => 1], $data);

        $this->contactRepo
            ->expects($this->once())
            ->method('create')
            ->with($data)
            ->willReturn($expected);

        $result = $this->contactService->create($data, 1);

        $this->assertEquals($expected, $result);
    }

    public function testCreateContactWithoutEmail(): void
    {
        $data = [
            'first_name' => 'John',
            'last_name' => 'Doe',
            'owner_id' => 1
        ];

        $this->contactRepo
            ->expects($this->once())
            ->method('create')
            ->with($data)
            ->willReturn(['id' => 1] + $data);

        $result = $this->contactService->create($data, 1);

        $this->assertIsArray($result);
        $this->assertArrayHasKey('id', $result);
    }
}
```

**Run tests:**
```bash
./vendor/bin/phpunit tests/
```

## Linting & Formatting

### PHP CodeSniffer (PSR-12)

**Install:**
```bash
composer require --dev squizlabs/php_codesniffer
```

**Configuration (phpcs.xml):**
```xml
<?xml version="1.0"?>
<ruleset name="Aurora CRM">
    <description>PSR-12 coding standard for Aurora CRM</description>
    
    <arg name="basepath" value="."/>
    <arg name="extensions" value="php"/>
    <arg name="parallel" value="80"/>
    <arg name="colors"/>
    <arg value="p"/>
    
    <file>src/</file>
    <file>public/</file>
    
    <exclude-pattern>*/vendor/*</exclude-pattern>
    <exclude-pattern>*/storage/*</exclude-pattern>
    
    <rule ref="PSR12"/>
</ruleset>
```

**Run linter:**
```bash
./vendor/bin/phpcs

# Auto-fix issues
./vendor/bin/phpcbf
```

### PHPStan (Static Analysis)

**Install:**
```bash
composer require --dev phpstan/phpstan
```

**Configuration (phpstan.neon):**
```neon
parameters:
    level: 8
    paths:
        - src
    excludePaths:
        - vendor
```

**Run analysis:**
```bash
./vendor/bin/phpstan analyse
```

## Git Workflow

### Branch Naming

```
main                          # Production-ready code
develop                       # Integration branch
feature/contact-management    # New features
bugfix/fix-contact-validation # Bug fixes
hotfix/security-patch         # Critical production fixes
```

### Commit Messages

**Format:**
```
<type>(<scope>): <subject>

<body>

<footer>
```

**Types:**
- `feat`: New feature
- `fix`: Bug fix
- `docs`: Documentation
- `style`: Formatting
- `refactor`: Code restructuring
- `test`: Tests
- `chore`: Maintenance

**Example:**
```
feat(contacts): add Telegram username field

Add telegram_username column to contacts table and update
create/edit forms to capture Telegram handles for easier
chat linking.

Closes #123
```

### Pre-commit Hook

**File: `.git/hooks/pre-commit`**
```bash
#!/bin/bash

echo "Running PHP CodeSniffer..."
./vendor/bin/phpcs

if [ $? -ne 0 ]; then
    echo "❌ Code style issues found. Please fix before committing."
    exit 1
fi

echo "Running PHPStan..."
./vendor/bin/phpstan analyse

if [ $? -ne 0 ]; then
    echo "❌ Static analysis issues found. Please fix before committing."
    exit 1
fi

echo "✅ All checks passed!"
exit 0
```

**Make executable:**
```bash
chmod +x .git/hooks/pre-commit
```

## Documentation

### PHPDoc Comments

```php
/**
 * Create a new contact
 *
 * @param array $data Contact data (first_name, last_name, email, etc.)
 * @param int $userId ID of the user creating the contact
 * @return array Created contact data with ID
 * @throws ValidationException If validation fails
 */
public function create(array $data, int $userId): array
{
    // Implementation
}
```

### README Files

Each module should have a README:

```
src/
├── Api/
│   └── README.md           # API controllers documentation
├── Domain/
│   └── README.md           # Domain entities documentation
├── Services/
│   └── README.md           # Business logic services
└── Integrations/
    └── Telegram/
        └── README.md       # Telegram integration guide
```

## Environment Configuration

**File: `.env.example`**
```bash
# Application
APP_NAME="Aurora CRM"
APP_ENV=production
APP_DEBUG=false
APP_URL=https://auroracrm.example.com

# Database
DB_HOST=localhost
DB_PORT=3306
DB_DATABASE=aurora_crm
DB_USERNAME=aurora_user
DB_PASSWORD=

# Redis
REDIS_HOST=127.0.0.1
REDIS_PORT=6379
REDIS_PASSWORD=

# JWT
JWT_SECRET=
JWT_ALGO=RS256
JWT_PRIVATE_KEY_PATH=/path/to/private.pem
JWT_PUBLIC_KEY_PATH=/path/to/public.pem

# Telegram
TELEGRAM_BOT_TOKEN=
TELEGRAM_BOT_USERNAME=
TELEGRAM_WEBHOOK_URL=
TELEGRAM_WEBHOOK_SECRET=
TELEGRAM_LOGIN_ENABLED=false

# Email
MAIL_MAILER=smtp
MAIL_HOST=smtp.mailtrap.io
MAIL_PORT=2525
MAIL_USERNAME=
MAIL_PASSWORD=
MAIL_FROM_ADDRESS=noreply@auroracrm.example.com
MAIL_FROM_NAME="Aurora CRM"

# Logging
LOG_CHANNEL=stack
LOG_LEVEL=info
```

## Security Checklist

Before deployment:

- [ ] All secrets in `.env` (not hardcoded)
- [ ] `.env` file not in version control
- [ ] `display_errors` off in production
- [ ] HTTPS enforced
- [ ] Security headers set (CSP, HSTS, etc.)
- [ ] SQL injection protection (prepared statements)
- [ ] XSS protection (output encoding)
- [ ] CSRF tokens implemented
- [ ] Rate limiting configured
- [ ] Input validation on all endpoints
- [ ] File upload restrictions
- [ ] Dependency versions locked (composer.lock)
- [ ] Error logging configured
- [ ] Audit logging implemented

## Performance Best Practices

1. **Database Connection Pooling**: Reuse connections
2. **Query Optimization**: Use indexes, avoid N+1 queries
3. **Caching**: Redis for sessions, frequently accessed data
4. **Lazy Loading**: Load related data only when needed
5. **Pagination**: Never fetch all records at once
6. **Asset Optimization**: Minify CSS/JS, optimize images
7. **CDN**: Serve static assets from CDN
8. **OPcache**: Enable PHP opcode caching
9. **HTTP/2**: Use for multiplexing
10. **Monitoring**: Track slow queries, memory usage

## Conclusion

Following these development rules ensures:
- **Consistent code style** across the team
- **Maintainable codebase** with clear patterns
- **Secure application** by default
- **Performant queries** and optimizations
- **Quality assurance** through testing and linting

Always refer to official PSR documentation for detailed specifications:
- [PSR-12](https://www.php-fig.org/psr/psr-12/)
- [PSR-7](https://www.php-fig.org/psr/psr-7/)
