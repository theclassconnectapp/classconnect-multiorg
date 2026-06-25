# Backend Plan

## Source-of-Truth Decision

Firebase:

- authentication
- Firebase ID tokens
- FCM
- realtime chat/groups
- media storage where useful

FastAPI and PostgreSQL:

- users
- organizations
- memberships
- organization configuration
- invitations
- structure nodes
- permissions
- announcements
- attendance
- AI usage/history
- audit records

## First Backend Tables

- users
- organizations
- organization_memberships
- organization_configs
- invitations
- structure_nodes

## First Required Endpoints

- GET /v1/me
- GET /v1/bootstrap
- POST /v1/organizations
- POST /v1/invitations/redeem
- GET /v1/organizations/{organization_id}/members
- GET /v1/organizations/{organization_id}/structure

## First Vertical Backend Flow

Flutter signs in with Firebase
→ obtains Firebase ID token
→ sends Authorization: Bearer token
→ FastAPI verifies token using Firebase Admin
→ GET /v1/bootstrap
→ PostgreSQL returns user and memberships

For zero memberships:

→ Flutter shows organization onboarding
→ POST /v1/organizations
→ backend creates organization and owner membership atomically
→ bootstrap reloads
→ workspace opens

## Deployment

Long-term backend:

- DigitalOcean
- new Firebase Admin credentials
- new PostgreSQL database
- separate from Railway demo
