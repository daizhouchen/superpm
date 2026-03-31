# Template: Database / Data Migration

Use this template for schema changes, data migrations, or system-to-system data moves.

## PRD Sections to Emphasize
- Data volume & migration time estimate
- Rollback strategy (CRITICAL)
- Downtime requirements (zero-downtime?)
- Data validation & integrity checks

## Suggested Epic Structure

### Architecture Decisions
- Online vs offline migration
- Blue-green vs rolling deployment
- Backwards-compatible schema changes
- Data validation strategy

### Task Breakdown Preview
1. **Migration plan document** — steps, rollback, validation criteria (P0, S, parallel: false)
2. **Schema migration** — new tables/columns, indexes (P0, M, depends_on: [1])
3. **Data migration script** — transform & move data (P0, L, depends_on: [2])
4. **Backwards-compatible code** — support old + new schema (P1, M, parallel: true)
5. **Validation scripts** — data integrity checks, row counts (P0, M, depends_on: [3])
6. **Rollback scripts** — reverse migration if needed (P0, M, depends_on: [2])
7. **Performance testing** — test with production-scale data (P1, M, depends_on: [3])
8. **Cleanup** — remove old schema/code after validation period (P3, S, depends_on: [5])

### Common Risks (HIGH — migrations are inherently risky)
- Data loss during migration (CRITICAL)
- Extended downtime beyond estimate
- Foreign key constraint violations
- Application errors during dual-schema period
- Rollback failure

### Typical Effort Range
- Simple column addition: 4-8h
- Table restructuring: 16-32h
- Cross-system data migration: 40-100h

### Risk Level
Default: **high** (always require impact analysis + rollback plan before execution)
