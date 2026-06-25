# Current Architecture

## Old Architecture

Firebase user
→ global AppUser role
→ collegeId
→ role-specific dashboard

Legacy roles included:

- Student
- Advisor
- HOD
- Subject teacher

Legacy dashboards and screens remain in the repository but must not control the production startup flow.

## New Architecture

Firebase authentication
→ universal AppUser
→ AuthGate
→ BootstrapGate
→ memberships
→ active organization
→ OrganizationContext
→ permission-driven Workspace

## Universal User

The universal user contains:

- Firebase UID
- display name
- email
- photo URL

The universal user must not own the organization role.

## Organization Membership

Organization-specific information belongs to membership:

- organizationId
- role
- status
- permissions
- structure associations

## Groups

New organization-scoped groups use:

`organizations/{organizationId}/groups/{groupId}`

A `GroupRepositoryFactory` creates a repository for a specific organization.

The old college-scoped group repository remains only as a legacy compatibility path.

## Workspace

The workspace is intended to replace separate role dashboards.

Navigation is resolved using:

- OrganizationContext
- OrganizationConfig
- membership role
- permission resolvers
