# Template: API Feature

Use this template when building a new REST/GraphQL API endpoint or service.

## PRD Sections to Emphasize
- API contract (request/response schemas)
- Authentication & authorization requirements
- Rate limiting & quotas
- Backwards compatibility constraints

## Suggested Epic Structure

### Architecture Decisions
- REST vs GraphQL vs gRPC
- Versioning strategy (URL path vs header)
- Pagination approach (cursor vs offset)
- Error response format

### Task Breakdown Preview
1. **Data model** — schema, migrations, models (P1, S, parallel: true)
2. **Service layer** — business logic, validation (P0, M, depends_on: [1])
3. **API endpoints** — routes, controllers, serialization (P0, M, depends_on: [2])
4. **Auth middleware** — authentication, authorization checks (P1, S, parallel: true)
5. **Input validation** — request schema validation, sanitization (P1, S, parallel: true)
6. **Error handling** — error codes, response format (P2, S, depends_on: [3])
7. **API tests** — unit + integration tests (P0, M, depends_on: [3])
8. **API documentation** — OpenAPI/Swagger spec (P2, S, depends_on: [3])

### Common Risks
- Breaking changes to existing consumers
- N+1 query patterns in new endpoints
- Missing rate limiting on public endpoints
- Inconsistent error response format

### Typical Effort Range
- Simple CRUD endpoint: 8-16h
- Complex business logic API: 24-40h
- Full API service with auth: 40-80h
