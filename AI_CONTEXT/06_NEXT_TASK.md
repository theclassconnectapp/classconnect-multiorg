# Next Task

## Objective

Stabilize Firebase Google sign-in and authenticated routing using the new Firebase project.

## Expected Flow

Fresh installation
→ SplashScreen
→ sign-in screen
→ Google account selection
→ Firebase sign-in succeeds
→ AuthAuthenticated remains active
→ BootstrapGate opens

## Current Problem

Google account selection may finish but the app returns to login or performs no visible action.

## Read First

- lib/main.dart
- lib/core/di/injection_container.dart
- lib/features/auth/presentation/controllers/auth_controller.dart
- lib/features/auth/presentation/screens/auth_gate.dart
- lib/features/auth/data/repositories/auth_repository_impl.dart
- lib/features/auth/data/datasources/auth_remote_data_source.dart
- lib/features/bootstrap/presentation/screens/bootstrap_gate.dart
- android/app/google-services.json
- lib/firebase_options.dart, if present

## Scope

Only diagnose and stabilize:

- Firebase initialization
- Google Sign-In
- Firebase credential exchange
- auth state listener
- AuthCubit transitions
- AuthGate routing
- visible authentication errors

Do not work on:

- groups
- structure
- members
- AI
- attendance
- UI redesign
- full backend implementation

## Definition of Done

- Signed-out launch displays sign-in
- Google sign-in authenticates with Firebase
- Firebase UID is available
- AuthAuthenticated is emitted
- App does not return to login unexpectedly
- BootstrapGate opens
- failures display a real error
- flutter analyze passes
- flutter test passes
