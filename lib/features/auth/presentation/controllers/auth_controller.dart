import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/services/local_storage_service.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/entities/user_role.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/user_repository.dart';

// ─────────────────────────────────────────────────────────────────────────────
// States
// ─────────────────────────────────────────────────────────────────────────────

abstract class AuthState {}

class AuthLoading extends AuthState {}

class AuthUnauthenticated extends AuthState {}

class AuthAuthenticated extends AuthState {
  AuthAuthenticated(this.user, {this.isNewUser = false});
  final AppUser user;
  final bool isNewUser;
}

// ─────────────────────────────────────────────────────────────────────────────
// Cubit
// ─────────────────────────────────────────────────────────────────────────────

class AuthCubit extends Cubit<AuthState> {
  AuthCubit({
    required AuthRepository authRepository,
    UserRepository? userRepository,
  }) : _authRepository = authRepository,
       _userRepository = userRepository,
       super(AuthLoading()) {
    _init();
  }

  final AuthRepository _authRepository;
  UserRepository? _userRepository;
  final LocalStorageService _storage = LocalStorageService();
  User? _pendingFirebaseUser;

  // Track if splash animation has finished
  bool _isSplashFinished = false;

  void _init() {
    _authRepository.authStateChanges.listen((User? firebaseUser) async {
      if (firebaseUser == null) {
        _pendingFirebaseUser = null;
        emit(AuthUnauthenticated());
      } else if (!_isSplashFinished) {
        _pendingFirebaseUser = firebaseUser;
        emit(AuthLoading());
      } else {
        await _handleLoggedInUser(firebaseUser);
      }
    });
  }

  /// Called by SplashScreen when animation finishes.
  void splashComplete() {
    _isSplashFinished = true;
    final pending = _pendingFirebaseUser;
    if (pending != null) {
      _pendingFirebaseUser = null;
      _handleLoggedInUser(pending);
    }
  }

  /// Central routing logic for any logged-in Firebase user.
  Future<void> _handleLoggedInUser(User firebaseUser) async {
    final AppUser? existingProfile = await _tryLoadLegacyProfile(
      firebaseUser.uid,
    );
    final AppUser user = _universalProfileFromFirebase(
      firebaseUser,
      existingProfile,
    );
    await _trySaveLegacyProfile(user, existingProfile: existingProfile);
    emit(AuthAuthenticated(user));
  }

  // ── Public actions ─────────────────────────────────────────────────────────

  Future<void> signInWithGoogle() async {
    emit(AuthLoading());
    try {
      await _authRepository.signInWithGoogle();
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        emit(AuthUnauthenticated());
        return;
      }
      rethrow;
    } catch (_) {
      emit(AuthUnauthenticated());
    }
  }

  Future<void> onCollegePicked(String collegeId) async {
    emit(AuthLoading());
    await _storage.saveCollegeId(collegeId);
    final User? firebaseUser = _authRepository.currentUser;
    if (firebaseUser != null) {
      await _handleLoggedInUser(firebaseUser);
    } else {
      emit(AuthUnauthenticated());
    }
  }

  void onProfileSaved(AppUser user) {
    emit(AuthAuthenticated(user, isNewUser: true));
  }

  void updateCurrentUser(AppUser updatedUser) {
    final AuthState current = state;
    if (current is AuthAuthenticated) {
      emit(AuthAuthenticated(updatedUser, isNewUser: false));
    }
  }

  void welcomeSeen() {
    final current = state;
    if (current is AuthAuthenticated) {
      emit(AuthAuthenticated(current.user, isNewUser: false));
    }
  }

  void welcomeBackSeen() {
    final current = state;
    if (current is AuthAuthenticated) {
      emit(AuthAuthenticated(current.user, isNewUser: false));
    }
  }

  Future<void> onTuitionPicked() async {
    final User? firebaseUser = _authRepository.currentUser;
    if (firebaseUser != null) {
      await _handleLoggedInUser(firebaseUser);
    }
  }

  Future<void> signOut() async {
    _pendingFirebaseUser = null;
    await _storage.clearAll();
    await _authRepository.signOut();
    emit(AuthUnauthenticated());
  }

  Future<void> clearCollege() async {
    await _storage.saveCollegeId('');
    final User? firebaseUser = _authRepository.currentUser;
    if (firebaseUser != null) {
      await _handleLoggedInUser(firebaseUser);
    }
  }

  AppUser? get currentUser =>
      state is AuthAuthenticated ? (state as AuthAuthenticated).user : null;

  Future<AppUser?> _tryLoadLegacyProfile(String uid) async {
    final UserRepository? repository = _availableUserRepository();
    if (repository == null) {
      return null;
    }
    try {
      return await repository.getUser(uid);
    } catch (_) {
      return null;
    }
  }

  Future<void> _trySaveLegacyProfile(
    AppUser user, {
    required AppUser? existingProfile,
  }) async {
    if (existingProfile != null) {
      return;
    }
    final UserRepository? repository = _availableUserRepository();
    if (repository == null) {
      return;
    }
    try {
      await repository.saveUser(user);
    } catch (_) {}
  }

  UserRepository? _availableUserRepository() {
    if (_userRepository != null) {
      return _userRepository;
    }
    if (sl.isRegistered<UserRepository>()) {
      _userRepository = sl<UserRepository>();
      return _userRepository;
    }
    return null;
  }

  AppUser _universalProfileFromFirebase(
    User firebaseUser,
    AppUser? existingProfile,
  ) {
    return AppUser(
      uid: firebaseUser.uid,
      name: _firstNonEmpty(<String?>[
        existingProfile?.name,
        firebaseUser.displayName,
        firebaseUser.email,
      ]),
      email: _firstNonEmpty(<String?>[
        existingProfile?.email,
        firebaseUser.email,
      ]),
      // Legacy AppUser still requires a role. Startup navigation must not use
      // this field; organization roles come from OrganizationMembership.
      role: existingProfile?.role ?? UserRole.student,
      photoUrl: existingProfile?.photoUrl ?? firebaseUser.photoURL,
    );
  }

  String _firstNonEmpty(List<String?> values) {
    for (final String? value in values) {
      final String trimmed = value?.trim() ?? '';
      if (trimmed.isNotEmpty) {
        return trimmed;
      }
    }
    return '';
  }
}
