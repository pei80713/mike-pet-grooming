# 麥克寵物美容精品 MIKE PET GROOMING

Cloudflare Workers + D1 + R2 starter project. This is a separate project and must not replace the existing personal-growth Worker.

## Scope of this first foundation
- Separate customer booking site and admin API surface.
- D1 schema for customers, pets, bookings, service duration rules, capacity, grooming records, payments, and notification logs.
- Server-side ownership checks are required before exposing any customer booking data.
- Admin Google sign-in must be restricted to an explicit allowlist of Google email addresses.
- LINE Messaging API and SMS are integration stages; do not put secrets in source code.

## Important implementation notes
1. A customer-entered phone number alone is not authentication. Customer booking lookup must use a high-entropy private access token or verified LINE identity. Store only a hash of access tokens.
2. LINE user IDs are not the same thing as a human-readable LINE ID. Use LINE Login / account linking to bind a stable LINE user ID where supported.
3. Booking requests hold a slot temporarily. A database transaction / atomic conditional update must prevent double booking.
4. Existing booking duration is snapshotted at booking time. Changing duration rules later must not rewrite old bookings.
5. Customer-entered weight and coat volume are unverified inputs. Admin-confirmed values determine final scheduling.
6. The 15-minute buffer is per booking and is included in reserved time.
7. SMS is intentionally not enabled in this initial stage.

## Local / Cloudflare setup (later deployment step)
- Create a NEW Cloudflare Worker project.
- Create a D1 database and bind it as `DB`.
- Create an R2 bucket and bind it as `PHOTOS`.
- Configure secrets for Google OAuth and LINE Messaging API only after the app code and callback URLs are ready.
- Never reuse the personal-growth Worker's database, bindings, or deployment.

## Current status
This is the initial project foundation and schema, not a deployed or production-ready booking system. Authentication, transactional booking logic, LINE notifications, photo upload, and production security review remain implementation tasks.
