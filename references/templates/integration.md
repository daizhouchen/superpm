# Template: Third-Party Integration

Use this template when integrating with an external service, API, or platform.

## PRD Sections to Emphasize
- Third-party API documentation link
- Authentication method (API key, OAuth, etc.)
- Rate limits & quotas
- SLA / uptime guarantees
- Fallback behavior when service is down

## Suggested Epic Structure

### Architecture Decisions
- Sync vs async integration
- Direct API calls vs SDK vs message queue
- Retry & circuit breaker strategy
- Data caching approach

### Task Breakdown Preview
1. **API client setup** — SDK install, auth config, base client (P0, S, parallel: false)
2. **Core integration** — main API calls, request/response mapping (P0, L, depends_on: [1])
3. **Error handling** — retries, circuit breaker, timeout handling (P0, M, depends_on: [2])
4. **Fallback behavior** — graceful degradation when service is down (P1, M, depends_on: [2])
5. **Webhook handling** — incoming events, signature verification (P1, M, parallel: true)
6. **Data mapping** — transform external data to internal models (P1, M, depends_on: [2])
7. **Integration tests** — mock server, contract tests (P0, M, depends_on: [2])
8. **Monitoring** — health checks, alert on failures (P2, S, depends_on: [3])

### Common Risks
- Third-party API changes without notice
- Rate limit exceeded under load
- Authentication token expiry handling
- Data format mismatches
- Service outage cascading to our system

### Typical Effort Range
- Simple API integration (1-2 endpoints): 8-16h
- Full integration with webhooks: 24-40h
- Complex multi-service integration: 40-80h
