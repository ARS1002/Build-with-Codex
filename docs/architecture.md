# Local development architecture

## Decision 001 · Keep the starter runnable offline

The evidence tool needs Node.js and local files. A plain terminal must be able to
test it without an account, extension, database server, container or AI service.
Keeping those tools optional makes failures easier to isolate on a small laptop.

```mermaid
flowchart LR
    J["Private journal in .local"] --> R["Node evidence renderer"]
    R --> M["Private Markdown draft"]
    M --> H["Human review"]
    F["Synthetic fixtures"] --> T["Node test runner"]
    T --> R
    G["Git index"] --> S["Whitespace and Gitleaks checks"]
    S --> C["Local commit"]
```

The CLI writes a draft only when explicitly run. Tests call the renderer in
memory and do not update the journal. Git ignores the journal and draft. The
separate SQLite sandbox has no connection to the evidence workflow.

The trade-off is that this checkout has no shared database or hosted review
requirement. Revisit when a chosen product needs concurrent writes or a service
boundary. Preview this diagram in VS Code with Ctrl+Shift+V.

## Record the next decision

Copy the headings below, assign the next number and link the relevant change.

- **Context** — What problem and constraints led to the decision?
- **Alternatives** — Compare costs, maintenance, failure modes and data handling.
- **Choice** — What changes and why?
- **Verification** — Give a repeatable check and a rollback plan.
- **Status** — Proposed, accepted or superseded, with date and reference.
