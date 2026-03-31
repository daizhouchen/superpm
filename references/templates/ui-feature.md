# Template: UI Feature

Use this template when building a new frontend component, page, or user-facing feature.

## PRD Sections to Emphasize
- User flow / wireframes
- Accessibility requirements (WCAG level)
- Responsive design breakpoints
- Browser/device support matrix

## Suggested Epic Structure

### Architecture Decisions
- Component library (existing vs new)
- State management approach
- Client-side routing changes
- API integration pattern (REST hooks, GraphQL queries, etc.)

### Task Breakdown Preview
1. **Component scaffolding** — base components, storybook setup (P1, S, parallel: true)
2. **Layout & routing** — page structure, navigation (P1, M, parallel: true)
3. **Core UI components** — interactive elements, forms (P0, L, depends_on: [1])
4. **API integration** — data fetching, mutations, loading states (P0, M, depends_on: [3])
5. **State management** — local/global state, caching (P1, M, depends_on: [3, 4])
6. **Styling & responsive** — CSS, breakpoints, theming (P2, M, parallel: true)
7. **Accessibility** — ARIA labels, keyboard nav, screen reader (P1, S, depends_on: [3])
8. **UI tests** — component tests, E2E tests (P0, M, depends_on: [4])

### Common Risks
- Accessibility regressions
- Performance issues with large lists/data
- Inconsistent styling with existing pages
- Missing loading/error/empty states

### Typical Effort Range
- Simple component: 4-8h
- Full page with API integration: 16-32h
- Multi-page feature with state: 40-80h
