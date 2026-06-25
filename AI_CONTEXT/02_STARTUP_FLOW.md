# Startup Flow

## Intended Production Flow

main()
→ Firebase.initializeApp()
→ initDependencies()
→ AuthGate

AuthGate routing:

- AuthLoading → SplashScreen
- AuthUnauthenticated → sign-in screen
- AuthAuthenticated → BootstrapGate

Bootstrap flow:

BootstrapGate receives authenticated AppUser
→ BootstrapCubit.load(AppUser)
→ BootstrapRepository.loadBootstrap(AppUser)
→ load memberships and organization context

Decision:

- zero memberships → organization onboarding
- one active membership → workspace
- multiple active memberships → organization selection

## Important Changes Already Made

Removed legacy auth startup routing through:

- college picker
- tuition mode
- role picker
- role code
- legacy profile setup
- legacy welcome screen
- role-specific dashboard routing

Bootstrap no longer requires the legacy college-scoped UserRepository.

GroupRepository is no longer globally resolved during application startup.

## Current Known Runtime Concern

Google sign-in may return to the login screen or perform no visible navigation.

This must be diagnosed before additional feature development.
