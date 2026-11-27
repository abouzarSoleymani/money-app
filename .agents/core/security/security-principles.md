# Universal Engineering Security Principles

- **Zero Secrets in Code:** Never commit API keys, tokens, or private credentials in source code. Use environment variables validated at startup.
- **Input Sanitization:** Validate all external inputs at system boundaries using typed validators (Zod, class-validator, typed DTOs).
- **Principle of Least Privilege:** Restrict database roles, API scope, and token lifespans to minimal requirements.

> 📚 **Deep Dive Guide:** For OWASP ASVS v4.0 verification checklists and implementation patterns, see [`../security/owasp-security-engineering.md`](../security/owasp-security-engineering.md).
