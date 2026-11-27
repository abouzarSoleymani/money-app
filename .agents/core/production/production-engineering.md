# Production Engineering, Observability & CI/CD Standards

## 1. The Twelve-Factor App Principles for Production

1. **Codebase:** One codebase tracked in revision control, many deploys.
2. **Dependencies:** Explicitly declare and isolate dependencies via lockfiles.
3. **Config:** Store config in the environment; validate variables on startup.
4. **Backing Services:** Treat databases, queues, and caches as attached resources.
5. **Build, Release, Run:** Strictly separate build and run stages.
6. **Processes:** Execute the app as one or more stateless processes.
7. **Port Binding:** Export services via port binding.
8. **Concurrency:** Scale out via the process model.
9. **Disposability:** Maximize robustness with fast startup and graceful shutdown.
10. **Dev/Prod Parity:** Keep development, staging, and production as similar as possible.
11. **Logs:** Treat logs as event streams.
12. **Admin Processes:** Run administrative/management tasks as one-off processes.

---

## 2. Observability: Metrics, Logs & Distributed Tracing

* **Structured Logging:** Emit logs in structured JSON format including `timestamp`, `level`, `service`, `traceId`, `spanId`, and sanitized message.
* **OpenTelemetry Standards:** Instrument HTTP requests, database queries, and background jobs with OpenTelemetry spans. Propagate W3C `traceparent` headers across microservices.
* **Health Checks:**
  * Liveness Probe (`/health/liveness`): Returns 200 if the process is responsive.
  * Readiness Probe (`/health/readiness`): Returns 200 only when database connections and backing services are established and ready to accept traffic.
