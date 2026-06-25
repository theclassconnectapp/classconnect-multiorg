import '../entities/app_bootstrap.dart';
import '../../../auth/domain/entities/app_user.dart';

abstract class BootstrapRepository {
  Future<AppBootstrap> loadBootstrap(AppUser user);
}
