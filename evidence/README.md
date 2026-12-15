# Evidence workflow

Use Node.js 22 or newer. No install is needed. From the repository root run `node scripts/evidence.mjs init` once per clone. The private journal lives in `.local/journal.json`. Back it up separately, since Git deliberately ignores it.

1. Add an entry after each meaningful task. Use the sample below as a schema. Use null for unknown telemetry. Keep project conversations in chronological order in messages. Mark partial exports and the scope of any reported usage.
2. Run `node scripts/evidence.mjs` to build `.local/evidence.md`. The report names stages without entries. Inclusion alone does not prove a stage was completed.
3. Read the file before sharing. Remove secrets, identifiers and third-party data from inputs and regenerate. Check transcript coverage and compare test claims with the release commit. Confirm the accepted file format on the submission form.

```json
{
  "at": "2026-12-15T10:00:00+05:30",
  "stage": "Test",
  "task": "Example only — replace with real work",
  "capabilities": ["terminal"],
  "model": null,
  "effort": null,
  "tokens": null,
  "scope": "Telemetry unavailable",
  "decision": "Describe the choice and why",
  "proof": "Replace with an observed result or commit",
  "messages": [{"role":"user","text":"Example only"}]
}
```

Avoid copying raw terminal output with local paths. The pack generator measures bytes using a conservative 10,000,000-byte limit. It does not collect chats, inspect hidden reasoning, upload files or certify eligibility.
