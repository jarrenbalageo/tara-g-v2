# Crash reporting

Mobile and API should report unhandled crashes and critical errors so releases can be diagnosed without reproducing every device.

## Provider

Use **Sentry** or **Firebase Crashlytics**.

**Choice for taraG:** **Sentry** — no Firebase project exists in this monorepo yet. Revisit only if a Firebase project is added for other product reasons and Crashlytics is wired consistently across apps.

## Secrets

- The Sentry **DSN stays in environment configuration**, never in source control.
- Do not commit `.env`, CI secrets, or mobile build configs that embed the DSN in tracked files.
- Redact tokens, passwords, and GPS from crash breadcrumbs and attached context (aligned with platform foundation logging rules).

## Scope for Platform foundation

- Documenting the provider choice and secret handling is **in scope**.
- Installing the SDK, configuring release uploads, and a live DSN are **not required** in this slice.