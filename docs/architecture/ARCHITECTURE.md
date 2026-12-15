# Architecture proposal (pending approval)

Use a TypeScript modular monolith: Next.js web, NestJS API, PostgreSQL with Prisma, pnpm workspace, local Docker database. Defer Redis, BullMQ and Turborepo until justified. Use a PostgreSQL outbox for durable background jobs. Evaluate Supabase Auth versus a self-hosted alternative before committing to identity provider; verify same-provider multi-account linking and recovery. Keep canonical person IDs separate from authentication subjects. No AI required for core workflows.

Modules: identity, organizations, verification, career passport, taxonomy, recruitment, campus policy, applications, accountability, portfolio, privacy and audit. All tenant-scoped operations enforce authorization on the server. Shared recruitment state machine with separate open/campus quota buckets; lock quota rows and enforce uniqueness in transactions. Deadline processing is idempotent. Public portfolio uses explicit field allowlist and preview.

MVP: synthetic verification, open and campus campaigns, application and slot release, interview and offer. Defer pooled drives and automated GitHub Pages until core works. No Aadhaar, PAN, biometrics or opaque AI rejection.

Approval required: stack, pilot age, quota defaults and scope. Provider feasibility and legal research remain open.
