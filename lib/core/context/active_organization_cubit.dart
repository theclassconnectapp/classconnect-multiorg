import 'package:flutter_bloc/flutter_bloc.dart';

import '../services/local_storage_service.dart';
import 'active_organization_state.dart';
import 'organization_context.dart';

class ActiveOrganizationCubit extends Cubit<ActiveOrganizationState> {
  ActiveOrganizationCubit({required LocalStorageService storage})
    : _storage = storage,
      super(const ActiveOrganizationInitial());

  final LocalStorageService _storage;
  String? _userId;

  Future<void> initialize({
    required String userId,
    required List<OrganizationContext> availableContexts,
    OrganizationContext? explicitContext,
  }) async {
    emit(const ActiveOrganizationLoading());

    if (_userId != null && _userId != userId) {
      clear();
    }
    _userId = userId;

    final List<OrganizationContext> validContexts = availableContexts
        .where(_isValidContext)
        .toList(growable: false);

    if (validContexts.isEmpty) {
      emit(
        const ActiveOrganizationUnavailable(
          'No active organization membership is available.',
        ),
      );
      return;
    }

    if (validContexts.length == 1) {
      await activateContext(
        validContexts.first,
        availableContexts: validContexts,
      );
      return;
    }

    final OrganizationContext? current = _currentValidContext(validContexts);
    if (current != null) {
      emit(
        ActiveOrganizationReady(
          context: current,
          availableContexts: validContexts,
        ),
      );
      return;
    }

    final String? savedMembershipId = await _storage.getActiveMembershipId(
      userId,
    );
    final OrganizationContext? saved = _findByMembershipId(
      validContexts,
      savedMembershipId,
    );
    if (saved != null) {
      await activateContext(saved, availableContexts: validContexts);
      return;
    }

    final OrganizationContext? explicit = _findByMembershipId(
      validContexts,
      explicitContext?.membership.id,
    );
    if (explicit != null) {
      await activateContext(explicit, availableContexts: validContexts);
      return;
    }

    emit(ActiveOrganizationSelectionRequired(availableContexts: validContexts));
  }

  Future<void> switchContext(
    OrganizationContext context, {
    required List<OrganizationContext> availableContexts,
  }) {
    return activateContext(context, availableContexts: availableContexts);
  }

  Future<void> activateContext(
    OrganizationContext context, {
    required List<OrganizationContext> availableContexts,
  }) async {
    if (!_isValidContext(context)) {
      emit(
        const ActiveOrganizationFailure(
          'Selected organization membership is not available.',
        ),
      );
      return;
    }

    emit(const ActiveOrganizationLoading());
    if (_userId != null) {
      await _storage.saveActiveMembershipId(_userId!, context.membership.id);
    }
    emit(
      ActiveOrganizationReady(
        context: context,
        availableContexts: availableContexts,
      ),
    );
  }

  Future<void> requireSelection(List<OrganizationContext> contexts) async {
    emit(
      ActiveOrganizationSelectionRequired(
        availableContexts: contexts.where(_isValidContext).toList(),
        currentContext: state is ActiveOrganizationReady
            ? (state as ActiveOrganizationReady).context
            : null,
      ),
    );
  }

  void clear() {
    _userId = null;
    emit(const ActiveOrganizationInitial());
  }

  bool _isValidContext(OrganizationContext context) {
    return context.membership.canAccess &&
        context.organization.isActive &&
        context.membership.organizationId == context.organization.id &&
        context.config.organizationId == context.organization.id;
  }

  OrganizationContext? _currentValidContext(
    List<OrganizationContext> contexts,
  ) {
    final ActiveOrganizationState currentState = state;
    if (currentState is! ActiveOrganizationReady) {
      return null;
    }
    return _findByMembershipId(contexts, currentState.context.membership.id);
  }

  OrganizationContext? _findByMembershipId(
    List<OrganizationContext> contexts,
    String? membershipId,
  ) {
    if (membershipId == null || membershipId.isEmpty) {
      return null;
    }
    for (final OrganizationContext context in contexts) {
      if (context.membership.id == membershipId) {
        return context;
      }
    }
    return null;
  }
}
