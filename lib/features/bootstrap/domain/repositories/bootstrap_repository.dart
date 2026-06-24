import '../entities/app_bootstrap.dart';

abstract class BootstrapRepository {
  Future<AppBootstrap> loadBootstrap(String userId);
}
