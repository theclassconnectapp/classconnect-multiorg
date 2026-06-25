# ClassConnect MultiOrg — Project Overview

## Project

ClassConnect MultiOrg is the long-term production version of ClassConnect.

Local project:

`/Users/kailasanadhg/Developer/ClassConnect-MultiOrg`

Active GitHub repository:

`https://github.com/theclassconnectapp/classconnect-multiorg.git`

Old demo repository — do not modify:

`https://github.com/theclassconnectapp/classconnect.git`

## Deployment Separation

Old demo:

- GitHub: classconnect
- Backend: Railway
- Existing Firebase project
- Must remain untouched

Long-term MultiOrg:

- GitHub: classconnect-multiorg
- Backend: DigitalOcean
- New Firebase project
- New PostgreSQL database

## Product Goal

One platform supporting:

- Colleges
- Schools
- Tuition centres
- Coaching institutes
- Companies
- Communities

One user may belong to multiple organizations and have a different role in each organization.

## Technology

Frontend:

- Flutter
- Dart
- BLoC/Cubit
- GetIt

Firebase responsibilities:

- Authentication
- Firebase ID tokens
- FCM
- Realtime groups/chat
- Storage where appropriate

Long-term backend:

- FastAPI
- PostgreSQL
- DigitalOcean

## Current Priority

Do not build more disconnected UI.

First complete this vertical flow:

Fresh installation
→ Splash
→ Google sign-in
→ Firebase authenticated
→ FastAPI bootstrap
→ zero memberships
→ create organization
→ owner membership created
→ workspace
→ restart
→ same workspace restored
