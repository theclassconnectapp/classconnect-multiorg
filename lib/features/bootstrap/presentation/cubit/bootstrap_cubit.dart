import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/app_bootstrap.dart';
import '../../domain/repositories/bootstrap_repository.dart';
import 'bootstrap_state.dart';

class BootstrapCubit extends Cubit<BootstrapState> {
  BootstrapCubit({required BootstrapRepository bootstrapRepository})
    : _bootstrapRepository = bootstrapRepository,
      super(const BootstrapInitial());

  final BootstrapRepository _bootstrapRepository;

  Future<void> load(String userId) async {
    emit(const BootstrapLoading());
    try {
      final AppBootstrap bootstrap = await _bootstrapRepository.loadBootstrap(
        userId,
      );
      if (bootstrap.hasOrganization) {
        emit(BootstrapLoaded(bootstrap));
      } else {
        emit(BootstrapNoOrganization(bootstrap));
      }
    } catch (error) {
      emit(BootstrapFailure(error.toString()));
    }
  }
}
