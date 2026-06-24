import '../../../../core/context/organization_context.dart';
import '../../../organization/domain/entities/invitation.dart';
import '../../domain/repositories/member_repository.dart';

enum InvitationsStatus {
  initial,
  loading,
  ready,
  empty,
  failure,
  mutating,
  validating,
  validated,
}

class InvitationsState {
  const InvitationsState({
    this.status = InvitationsStatus.initial,
    this.organizationContext,
    this.invitations = const <Invitation>[],
    this.validation,
    this.createdInvitation,
    this.message,
  });

  final InvitationsStatus status;
  final OrganizationContext? organizationContext;
  final List<Invitation> invitations;
  final InvitationValidation? validation;
  final Invitation? createdInvitation;
  final String? message;

  String? get organizationId => organizationContext?.organizationId;

  InvitationsState copyWith({
    InvitationsStatus? status,
    OrganizationContext? organizationContext,
    List<Invitation>? invitations,
    InvitationValidation? validation,
    Invitation? createdInvitation,
    String? message,
    bool clearValidation = false,
    bool clearCreatedInvitation = false,
    bool clearMessage = false,
  }) {
    return InvitationsState(
      status: status ?? this.status,
      organizationContext: organizationContext ?? this.organizationContext,
      invitations: invitations ?? this.invitations,
      validation: clearValidation ? null : validation ?? this.validation,
      createdInvitation: clearCreatedInvitation
          ? null
          : createdInvitation ?? this.createdInvitation,
      message: clearMessage ? null : message ?? this.message,
    );
  }

  static const InvitationsState initial = InvitationsState();
}
