# Cross-Stack Database Engineering & Query Optimization

## 1. Data Modeling & Normalization

* Normalize to **Third Normal Form (3NF)** by default to eliminate data redundancy and anomalies.
* Denormalize selectively and intentionally only when justified by measured read-heavy workloads or caching requirements.
* Enforce data integrity via database constraints: Foreign Keys, Unique constraints, Check constraints, and Not-Null constraints.

---

## 2. ACID Transactions & Concurrency

* **Atomicity:** All operations within a transaction succeed or the entire transaction rolls back.
* **Consistency:** Data remains valid according to all schema rules and constraints.
* **Isolation:** Use appropriate isolation levels:
  * `Read Committed`: Default for most workloads; prevents dirty reads.
  * `Repeatable Read` / `Serializable`: Used for financial transactions and critical inventory reservation.
* **Deadlock Prevention:** Always acquire locks and access tables in a consistent, deterministic order across transactions.

---

## 3. Indexing Strategies & Query Tuning

* **B-Tree Indexing:** Apply indexes to columns used in `WHERE`, `JOIN ... ON`, and `ORDER BY`.
* **Composite Indexes & The Leftmost Prefix Rule:** An index on `(status, created_at)` accelerates queries filtering by `status` or `status AND created_at`, but not `created_at` alone.
* **N+1 Query Prevention:** Never execute database queries inside loops. Always batch queries using `JOIN`, `IN (...)`, or DataLoader patterns.
* **Query Analysis:** Inspect query execution plans (`EXPLAIN ANALYZE`) to eliminate Sequential Scans (`Seq Scan`) on large tables.
