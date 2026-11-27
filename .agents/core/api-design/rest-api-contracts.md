# REST API Design, Contracts & Error Handling

## 1. RESTful URI & Resource Standards

* Use plural nouns for resource collections: `/api/v1/users`, `/api/v1/orders`.
* Use nested URIs strictly for natural child relationships: `/api/v1/users/{userId}/orders`.
* Use query parameters for filtering, sorting, and pagination: `/api/v1/orders?status=active&sort=-createdAt`.

### HTTP Method Semantics
* `GET`: Safe and idempotent. Retrieve resources without modifying state.
* `POST`: Unsafe and non-idempotent. Create new resources or trigger actions.
* `PUT`: Unsafe and idempotent. Replace the entire target resource state.
* `PATCH`: Unsafe and non-idempotent. Apply partial modifications to a resource.
* `DELETE`: Unsafe and idempotent. Remove a resource.

---

## 2. Standardized Error Responses (RFC 7807)

All API errors must follow the **RFC 7807 Problem Details** standard format:

```json
{
  "type": "https://api.example.com/errors/validation-failed",
  "title": "Validation Failed",
  "status": 422,
  "detail": "One or more request parameters failed validation.",
  "instance": "/api/v1/orders",
  "invalidParams": [
    {
      "name": "quantity",
      "reason": "Must be greater than 0"
    }
  ]
}
```

---

## 3. Pagination Standards

* **Cursor-Based Pagination (Recommended for dynamic/high-volume data):**
  * Request: `GET /api/v1/posts?limit=20&cursor=eyJpZCI6MTAwfQ`
  * Response:
    ```json
    {
      "data": [...],
      "pagination": {
        "limit": 20,
        "nextCursor": "eyJpZCI6MTIwfQ",
        "hasNextPage": true
      }
    }
    ```
* **Offset Pagination (For predictable administrative grids):**
  * Request: `GET /api/v1/posts?page=2&pageSize=20`
