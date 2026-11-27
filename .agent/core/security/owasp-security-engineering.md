# OWASP Security Engineering & Secure Coding Standards

## 1. OWASP ASVS v4.0 Compliance Baseline

This standard maps directly to the **OWASP Application Security Verification Standard (ASVS)**.

### V1: Architecture & Threat Modeling
* Maintain clear trust boundaries between client, edge, API, and database.
* Implement Defense-in-Depth: Never rely on client-side validation alone.

### V2: Authentication Standards
* Passwords must be hashed using modern algorithms: **Argon2id** (preferred) or **bcrypt** with appropriate cost factors. Never use MD5, SHA-1, or plain SHA-256.
* Enforce brute-force protection and IP-based/account-based rate limiting on all authentication endpoints.

### V3: Session Management
* Web session cookies must enforce: `HttpOnly`, `Secure`, and `SameSite=Strict` (or `Lax`).
* Access tokens (JWT) must have short lifetimes (5–15 minutes). Refresh tokens must be rotated and stored securely.

### V4: Access Control (Authorization)
* Enforce **Deny-by-Default** on all endpoints.
* Prevent **Broken Object Level Authorization (BOLA / IDOR)**: Always verify that the authenticated user owns or is authorized to access the specific requested resource ID.

### V5: Input Validation & Sanitization
* Validate all incoming data at the application boundary against a strict, strongly-typed schema (Zod, class-validator, Dart typed models).
* Reject unexpected fields (whitelist validation).

### V6: Injection Prevention
* **SQL Injection:** Always use parameterized queries or trusted ORM abstraction. Never concatenate user input into SQL queries.
* **XSS:** Sanitize and escape all user-generated content before rendering. Enforce strict Content Security Policy (CSP).

### V8: Secrets Management & Cryptography
* **Zero Secrets in Code:** Never commit credentials, private keys, or API tokens.
* Enforce startup environment schema validation.
