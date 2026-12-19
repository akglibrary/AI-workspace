# <Module> - <Endpoint Title>

| Item | Value |
|---|---|
| Version | v1 |
| Status | Draft / Stable / Deprecated |
| Last Updated | YYYY-MM-DD |
| Owner | <team or person> |
| Related CR/BUG | <ticket id or N/A> |

## 1. Overview
<What this API does and when it is used.>

## 2. Endpoint

| Item | Value |
|---|---|
| Method | GET / POST / PUT / PATCH / DELETE |
| URL | `/api/v1/<resource>` |
| Route name | `<route.name>` |
| Handler | `App\Handler\<Name>Handler` |
| Content-Type | `application/json` |

## 3. Authentication & Authorization
- Auth type: <Bearer token / Session / API key / None>
- Required role or permission: <role>
- Middleware pipeline: <Middleware1, Middleware2>

## 4. Request

### 4.1 Headers

| Header | Required | Description |
|---|---|---|
| Authorization | Yes | `Bearer <token>` |
| Content-Type | Yes | `application/json` |

### 4.2 Path Parameters

| Name | Type | Required | Description |
|---|---|---|---|
| | | | |

### 4.3 Query Parameters

| Name | Type | Required | Default | Description |
|---|---|---|---|---|
| | | | | |

### 4.4 Body Parameters

| Field | Type | Required | Validation | Description |
|---|---|---|---|---|
| | | | | |

### 4.5 Sample Request
```json
{
}
```

## 5. Response

### 5.1 Success
- HTTP status: `<200 / 201>`

```json
{
  "success": true,
  "message": "",
  "data": {}
}
```

### 5.2 Response Fields

| Field | Type | Nullable | Description |
|---|---|---|---|
| | | | |

### 5.3 Error Responses

| HTTP Status | Error Code | Message | When it happens |
|---|---|---|---|
| 400 | VALIDATION_ERROR | | |
| 401 | UNAUTHORIZED | | |
| 403 | FORBIDDEN | | |
| 404 | NOT_FOUND | | |
| 500 | SERVER_ERROR | | |

```json
{
  "success": false,
  "message": "",
  "errors": {}
}
```

## 6. Business Rules
1. <Rule 1>
2. <Rule 2>

## 7. Database Impact

| Table | Operation | Columns / Condition |
|---|---|---|
| | SELECT / INSERT / UPDATE / DELETE | |

- Transactions: Yes / No
- Indexes relied on: <list or N/A>

## 8. Examples

### 8.1 cURL
```bash
curl -X <METHOD> "https://<host>/api/v1/<resource>" \
  -H "Authorization: Bearer <token>" \
  -H "Content-Type: application/json" \
  -d '{}'
```

### 8.2 Frontend (JS/TS)
```ts
const response = await fetch('/api/v1/<resource>', {
  method: '<METHOD>',
  headers: {
    'Authorization': `Bearer ${token}`,
    'Content-Type': 'application/json',
  },
  body: JSON.stringify({}),
});
const result = await response.json();
```

## 9. Notes
- <Pagination, rate limit, idempotency, deprecation plan>

## 10. Change Log

| Date | Version | Change | By |
|---|---|---|---|
| YYYY-MM-DD | v1 | Initial document | <name> |

## 11. Open Questions
- <TBD items or None>
