# Known Issues

## Critical

1. Google sign-in may return to login or show no visible result.
2. Startup/auth behavior has not been fully validated on a clean installation.
3. The current Firestore membership collection-group query encountered permission-denied.
4. Backend contracts are not fully implemented.
5. Many screens are data-driven but do not yet have complete real actions.
6. Organization creation/join must be connected to a secure backend.
7. FastAPI bootstrap should replace Firestore membership discovery long-term.

## Architecture Debt

- Legacy dashboards remain in the repository.
- Some legacy screens still resolve college-scoped repositories.
- Deep group moderation still contains AppUser.role/dept/batch compatibility logic.
- Legacy department/batch/semester folder screens remain.
- Group-level MembersScreen and organization-level MembersScreen share confusing names.
- Global notification banner was removed because it depended on an unscoped GroupRepository.
- Notification handling must later be rebuilt with organization context.

## Development Risk

Too much horizontal frontend architecture was created before proving one complete end-to-end user journey.

No new feature should be marked complete based only on UI, models, Cubits, or repository interfaces.
