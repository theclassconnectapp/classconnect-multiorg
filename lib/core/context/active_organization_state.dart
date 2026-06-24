import 'organization_context.dart';

abstract class ActiveOrganizationState {
  const ActiveOrganizationState();
}

class ActiveOrganizationInitial extends ActiveOrganizationState {
  const ActiveOrganizationInitial();
}

class ActiveOrganizationLoading extends ActiveOrganizationState {
  const ActiveOrganizationLoading();
}

class ActiveOrganizationReady extends ActiveOrganizationState {
  const ActiveOrganizationReady({
    required this.context,
    required this.availableContexts,
  });

  final OrganizationContext context;
  final List<OrganizationContext> availableContexts;
}

class ActiveOrganizationSelectionRequired extends ActiveOrganizationState {
  const ActiveOrganizationSelectionRequired({
    required this.availableContexts,
    this.currentContext,
  });

  final List<OrganizationContext> availableContexts;
  final OrganizationContext? currentContext;
}

class ActiveOrganizationUnavailable extends ActiveOrganizationState {
  const ActiveOrganizationUnavailable(this.message);

  final String message;
}

class ActiveOrganizationFailure extends ActiveOrganizationState {
  const ActiveOrganizationFailure(this.message);

  final String message;
}
