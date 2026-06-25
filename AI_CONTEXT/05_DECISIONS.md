# Architecture Decisions

## Repository Separation

Active long-term repository:

`https://github.com/theclassconnectapp/classconnect-multiorg.git`

Old demo repository:

`https://github.com/theclassconnectapp/classconnect.git`

Never push MultiOrg changes to the old demo repository.

## Deployment Separation

- Railway remains the old demo backend.
- DigitalOcean is for the long-term MultiOrg backend.
- The new Firebase project belongs to the MultiOrg system.
- Do not replace Railway demo credentials.

## Authentication

Firebase Authentication remains the identity provider.

FastAPI must verify Firebase ID tokens.

## Roles

Organization role belongs to OrganizationMembership.

The legacy AppUser.role may remain temporarily for compatibility, but it must not control:

- startup routing
- workspace routing
- organization permissions

## Backend Ownership

PostgreSQL should own business data such as organizations and memberships.

Firestore should not become the primary source of truth for all MultiOrg business data.

## Development Method

Develop vertical slices.

Every real feature must pass through:

UI
→ state management
→ repository
→ backend/Firebase operation
→ persisted data
→ refreshed UI
→ restart test

## Current Freeze

Do not add:

- AI features
- attendance
- new dashboards
- major visual redesign
- advanced group features

until authentication, bootstrap, organization creation, and workspace restoration work.
