---
description: Room Flex Backend Development Rules - Mandatory standards for all Laravel API development
---

# Room Flex Backend Development Rules

These rules are **NON-NEGOTIABLE** and must be followed for every file, function, and feature in the backend.

---

## ARCHITECTURE PRINCIPLES
1. Follow **SOLID**, **DRY**, **KISS** principles
2. Apply **Clean Architecture / Domain-Driven Design**
3. Controllers MUST be thin (no business logic)
4. Business logic lives in **Services / Use Cases**
5. Database access via **Repository pattern**
6. No hardcoded values; use **Enums, Constants, Config**

---

## DIRECTORY STRUCTURE
```
app/
├── Domain/           # Entities, Enums, Domain Exceptions
├── Application/      # Services, DTOs, Repository Interfaces
├── Infrastructure/   # Repository Implementations, External Services
└── Http/             # Controllers, Requests, Resources, Middleware
```

---

## API DESIGN
- RESTful APIs only
- Version all APIs: `/api/v1/`
- HTTP Status Codes:
  - `200` OK, `201` Created, `204` No Content
  - `400` Bad Request, `401` Unauthorized, `403` Forbidden
  - `404` Not Found, `409` Conflict, `422` Validation Error
  - `500` Internal Server Error

---

## PAGINATION (MANDATORY)
ALL list endpoints MUST be paginated.
- Default: `per_page=10`
- Parameters: `page`, `per_page`, `cursor` (for infinite scroll)
- Response format:
```json
{
  "success": true,
  "data": [],
  "meta": {
    "current_page": 1,
    "per_page": 10,
    "total": 120,
    "last_page": 12,
    "has_more": true
  }
}
```

---

## ERROR HANDLING
- Centralized exception handling
- Custom exception classes per domain
- NEVER expose stack traces
- Format:
```json
{
  "success": false,
  "message": "Human readable message",
  "error_code": "DOMAIN_ERROR_CODE",
  "errors": {}
}
```

---

## VALIDATION
- Use **FormRequest** classes for all input validation
- Never trust client input
- Return `422` for validation errors with field-level messages

---

## DATABASE
- Use migrations for ALL schema changes
- Enforce foreign keys and indexes
- Use transactions for multi-step operations
- Prevent N+1 queries (use eager loading)
- Soft deletes where appropriate

---

## SECURITY
- **Sanctum** token-based authentication
- Role-based authorization via **Policies**
- Rate limiting on all endpoints
- Protect against SQL Injection, XSS, CSRF, Mass Assignment

---

## RESPONSES
- NEVER return raw Eloquent models
- Use **API Resources** for all responses
- Standard success format:
```json
{
  "success": true,
  "data": {},
  "meta": {}
}
```

---

## DELIVERABLES PER API
For EACH endpoint, create:
1. Migration(s)
2. Model(s) with relationships
3. Repository Interface + Implementation
4. Service class
5. Controller
6. FormRequest validation
7. API Resource
8. Route entry
9. Custom Exceptions
10. Feature Test

---

## EXECUTION RULES
- Build APIs **ONE BY ONE**
- Do NOT skip steps
- Explain architectural decisions briefly
- Pause after each module for confirmation
