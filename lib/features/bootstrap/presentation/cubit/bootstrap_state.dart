import '../../domain/entities/app_bootstrap.dart';

abstract class BootstrapState {
  const BootstrapState();
}

class BootstrapInitial extends BootstrapState {
  const BootstrapInitial();
}

class BootstrapLoading extends BootstrapState {
  const BootstrapLoading();
}

class BootstrapLoaded extends BootstrapState {
  const BootstrapLoaded(this.bootstrap);

  final AppBootstrap bootstrap;
}

class BootstrapNoOrganization extends BootstrapState {
  const BootstrapNoOrganization(this.bootstrap);

  final AppBootstrap bootstrap;
}

class BootstrapFailure extends BootstrapState {
  const BootstrapFailure(this.message);

  final String message;
}
