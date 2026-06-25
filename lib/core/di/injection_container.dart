import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;

import '../../features/auth/data/datasources/auth_local_data_source.dart';
import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/data/repositories/user_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/repositories/user_repository.dart';
import '../../features/auth/domain/usecases/verify_role_code.dart';
import '../../features/auth/presentation/controllers/auth_controller.dart';
import '../../features/ai/data/repositories/ai_repository_impl.dart';
import '../../features/ai/domain/repositories/ai_repository.dart';
import '../../features/bootstrap/data/repositories/bootstrap_repository_impl.dart';
import '../../features/bootstrap/domain/repositories/bootstrap_repository.dart';
import '../../features/bootstrap/presentation/cubit/bootstrap_cubit.dart';
import '../../features/college/data/repositories/college_repository_impl.dart';
import '../../features/college/domain/repositories/college_repository.dart'
    as college_domain;
import '../../features/groups/data/repositories/group_repository_impl.dart';
import '../../features/groups/domain/repositories/group_repository.dart';
import '../../features/members/data/datasources/member_remote_data_source.dart';
import '../../features/members/data/repositories/member_repository_impl.dart';
import '../../features/members/domain/repositories/member_repository.dart';
import '../../features/organization/data/datasources/firebase_organization_remote_data_source.dart';
import '../../features/organization/data/datasources/organization_remote_data_source.dart';
import '../../features/organization/data/repositories/organization_repository_impl.dart';
import '../../features/organization/domain/repositories/organization_repository.dart';
import '../../features/structure/data/datasources/structure_remote_data_source.dart';
import '../../features/structure/data/repositories/structure_repository_impl.dart';
import '../../features/structure/domain/repositories/structure_repository.dart';
import '../context/active_organization_cubit.dart';
import '../network/api_client.dart';
import '../presentation/controllers/theme_cubit.dart';
import '../services/local_storage_service.dart';
import '../services/notification_service.dart';

final GetIt sl = GetIt.instance;

Future<void> initDependencies() async {
  // Core services — registered once for the lifetime of the app.
  sl.registerLazySingleton<LocalStorageService>(() => LocalStorageService());
  sl.registerLazySingleton<http.Client>(() => http.Client());
  sl.registerLazySingleton<ApiClient>(
    () => ApiClient(httpClient: sl<http.Client>()),
  );
  sl.registerLazySingleton<AiRepository>(
    () => AiRepositoryImpl(apiClient: sl<ApiClient>()),
  );
  sl.registerLazySingleton<college_domain.CollegeRepository>(
    () => CollegeRepositoryImpl(apiClient: sl<ApiClient>()),
  );
  if (!sl.isRegistered<FirebaseFirestore>()) {
    sl.registerLazySingleton<FirebaseFirestore>(
      () => FirebaseFirestore.instance,
    );
  }
  if (!sl.isRegistered<FirebaseStorage>()) {
    sl.registerLazySingleton<FirebaseStorage>(() => FirebaseStorage.instance);
  }
  if (!sl.isRegistered<GroupRepositoryFactory>()) {
    sl.registerLazySingleton<GroupRepositoryFactory>(
      () => FirebaseGroupRepositoryFactory(
        firestore: sl<FirebaseFirestore>(),
        storage: sl<FirebaseStorage>(),
      ),
    );
  }
  if (!sl.isRegistered<OrganizationRemoteDataSource>()) {
    sl.registerLazySingleton<OrganizationRemoteDataSource>(
      () => FirebaseOrganizationRemoteDataSource(
        firestore: sl<FirebaseFirestore>(),
      ),
    );
  }
  if (!sl.isRegistered<OrganizationRepository>()) {
    sl.registerLazySingleton<OrganizationRepository>(
      () => OrganizationRepositoryImpl(
        remoteDataSource: sl<OrganizationRemoteDataSource>(),
      ),
    );
  }
  if (!sl.isRegistered<BootstrapRepository>()) {
    sl.registerLazySingleton<BootstrapRepository>(
      () => BootstrapRepositoryImpl(
        organizationRepository: sl<OrganizationRepository>(),
      ),
    );
  }
  if (!sl.isRegistered<BootstrapCubit>()) {
    sl.registerFactory<BootstrapCubit>(
      () => BootstrapCubit(bootstrapRepository: sl<BootstrapRepository>()),
    );
  }
  if (!sl.isRegistered<ActiveOrganizationCubit>()) {
    sl.registerLazySingleton<ActiveOrganizationCubit>(
      () => ActiveOrganizationCubit(storage: sl<LocalStorageService>()),
    );
  }
  if (!sl.isRegistered<StructureRemoteDataSource>()) {
    sl.registerLazySingleton<StructureRemoteDataSource>(
      () => ApiStructureRemoteDataSource(apiClient: sl<ApiClient>()),
    );
  }
  if (!sl.isRegistered<StructureRepository>()) {
    sl.registerLazySingleton<StructureRepository>(
      () => StructureRepositoryImpl(
        remoteDataSource: sl<StructureRemoteDataSource>(),
      ),
    );
  }
  if (!sl.isRegistered<MemberRemoteDataSource>()) {
    sl.registerLazySingleton<MemberRemoteDataSource>(
      () => ApiMemberRemoteDataSource(apiClient: sl<ApiClient>()),
    );
  }
  if (!sl.isRegistered<MemberRepository>()) {
    sl.registerLazySingleton<MemberRepository>(
      () =>
          MemberRepositoryImpl(remoteDataSource: sl<MemberRemoteDataSource>()),
    );
  }
  if (!sl.isRegistered<InvitationRemoteDataSource>()) {
    sl.registerLazySingleton<InvitationRemoteDataSource>(
      () => ApiInvitationRemoteDataSource(apiClient: sl<ApiClient>()),
    );
  }
  if (!sl.isRegistered<InvitationRepository>()) {
    sl.registerLazySingleton<InvitationRepository>(
      () => InvitationRepositoryImpl(
        remoteDataSource: sl<InvitationRemoteDataSource>(),
      ),
    );
  }
  // TODO: Register OrganizationCubit here when the organization presentation
  // layer is connected to the app flow.
  sl.registerLazySingleton<AuthRemoteDataSource>(() => AuthRemoteDataSource());
  sl.registerLazySingleton<AuthLocalDataSource>(() => AuthLocalDataSource());
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(dataSource: sl<AuthRemoteDataSource>()),
  );
  sl.registerLazySingleton<VerifyRoleCode>(
    () => VerifyRoleCode(apiClient: sl<ApiClient>()),
  );
  // Theme cubit — persisted theme mode
  sl.registerLazySingleton(
    () => ThemeCubit(storage: sl<LocalStorageService>()),
  );

  // Keep legacy college-scoped dependencies available for screens that still
  // need them, without making them part of authenticated startup routing.
  final String? savedCollegeId = await sl<LocalStorageService>().getCollegeId();
  if (savedCollegeId != null && savedCollegeId.isNotEmpty) {
    await initCollegeDependencies(savedCollegeId);
  }
  // If no college is saved, the legacy UserRepository remains unregistered.
  // AuthCubit still builds a minimal universal AppUser from Firebase and lets
  // BootstrapGate handle organization onboarding and workspace entry.

  // AuthCubit is a factory so each BlocProvider gets a fresh instance.
  sl.registerLazySingleton<AuthCubit>(
    () => AuthCubit(
      authRepository: sl<AuthRepository>(),
      userRepository: sl.isRegistered<UserRepository>()
          ? sl<UserRepository>()
          : null,
    ),
  );
}

Future<void> initCollegeDependencies(String collegeId) async {
  if (sl.isRegistered<UserRepository>()) {
    await sl.unregister<UserRepository>();
  }
  if (sl.isRegistered<GroupRepository>()) {
    await sl.unregister<GroupRepository>();
  }
  if (sl.isRegistered<NotificationService>()) {
    await sl.unregister<NotificationService>();
  }

  sl.registerLazySingleton<UserRepository>(
    () => UserRepositoryImpl(collegeId: collegeId),
  );
  sl.registerLazySingleton<GroupRepository>(
    () => GroupRepositoryImpl.legacyCollege(collegeId: collegeId),
  );
  sl.registerLazySingleton<NotificationService>(
    () => NotificationService(userRepository: sl<UserRepository>()),
  );
}
