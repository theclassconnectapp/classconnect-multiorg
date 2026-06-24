import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/context/active_organization_cubit.dart';
import '../../../../core/context/active_organization_state.dart';
import '../../../../core/context/organization_context.dart';
import '../../../../core/di/injection_container.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../../members/domain/repositories/member_repository.dart';
import '../../../organization/domain/entities/organization_membership.dart';
import '../../../organization/domain/entities/organization_type.dart';
import '../../../organization/presentation/screens/organization_onboarding_flow.dart';
import '../../../organization/presentation/screens/organization_selector_screen.dart';
import '../../../workspace/presentation/screens/workspace_screen.dart';
import '../../domain/entities/app_bootstrap.dart';
import '../cubit/bootstrap_cubit.dart';
import '../cubit/bootstrap_state.dart';

class BootstrapGate extends StatefulWidget {
  const BootstrapGate({
    super.key,
    required this.user,
    this.onInvitationSubmitted,
  });

  final AppUser user;
  final FutureOr<void> Function(OrganizationType type, String code)?
  onInvitationSubmitted;

  @override
  State<BootstrapGate> createState() => _BootstrapGateState();
}

class _BootstrapGateState extends State<BootstrapGate> {
  late final BootstrapCubit _cubit;
  late final ActiveOrganizationCubit _activeOrganizationCubit;
  String? _lastActivationKey;

  @override
  void initState() {
    super.initState();
    _cubit = sl<BootstrapCubit>()..load(widget.user.uid);
    _activeOrganizationCubit = sl<ActiveOrganizationCubit>();
  }

  @override
  void didUpdateWidget(covariant BootstrapGate oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.user.uid != widget.user.uid) {
      _activeOrganizationCubit.clear();
      _lastActivationKey = null;
      _cubit.load(widget.user.uid);
    }
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  void _retry() {
    _cubit.load(widget.user.uid);
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<BootstrapCubit>.value(value: _cubit),
        BlocProvider<ActiveOrganizationCubit>.value(
          value: _activeOrganizationCubit,
        ),
      ],
      child: BlocConsumer<BootstrapCubit, BootstrapState>(
        listener: (BuildContext context, BootstrapState state) {
          if (state is BootstrapLoaded) {
            _initializeActiveOrganization(state.bootstrap);
          }
        },
        builder: (BuildContext context, BootstrapState state) {
          if (state is BootstrapInitial || state is BootstrapLoading) {
            return const _BootstrapLoadingView();
          }

          if (state is BootstrapFailure) {
            return _BootstrapFailureView(
              message: state.message,
              onRetry: _retry,
            );
          }

          if (state is BootstrapNoOrganization) {
            if (state.bootstrap.memberships.isEmpty) {
              return OrganizationOnboardingFlow(
                onInvitationSubmitted: _submitInvitation,
              );
            }

            return _MembershipUnavailableView(
              memberships: state.bootstrap.memberships,
              onRetry: _retry,
            );
          }

          if (state is BootstrapLoaded) {
            final AppBootstrap bootstrap = state.bootstrap;
            if (bootstrap.availableContexts.isEmpty) {
              return _MembershipUnavailableView(
                memberships: bootstrap.memberships,
                onRetry: _retry,
              );
            }

            return BlocBuilder<
              ActiveOrganizationCubit,
              ActiveOrganizationState
            >(
              builder:
                  (BuildContext context, ActiveOrganizationState activeState) {
                    if (activeState is ActiveOrganizationReady) {
                      return const WorkspaceScreen();
                    }

                    if (activeState is ActiveOrganizationSelectionRequired) {
                      return OrganizationSelectorScreen(
                        contexts: activeState.availableContexts,
                        activeContext: activeState.currentContext,
                        onSelected: (OrganizationContext selectedContext) {
                          return context
                              .read<ActiveOrganizationCubit>()
                              .switchContext(
                                selectedContext,
                                availableContexts:
                                    activeState.availableContexts,
                              );
                        },
                      );
                    }

                    if (activeState is ActiveOrganizationFailure) {
                      return _BootstrapFailureView(
                        message: activeState.message,
                        onRetry: _retry,
                      );
                    }

                    if (activeState is ActiveOrganizationUnavailable) {
                      return _MembershipUnavailableView(
                        memberships: bootstrap.memberships,
                        onRetry: _retry,
                      );
                    }

                    return const _BootstrapLoadingView();
                  },
            );
          }

          return _BootstrapFailureView(
            message: 'Could not prepare your workspace.',
            onRetry: _retry,
          );
        },
      ),
    );
  }

  void _initializeActiveOrganization(AppBootstrap bootstrap) {
    final String activationKey = <String>[
      widget.user.uid,
      ...bootstrap.availableContexts.map(
        (OrganizationContext context) => context.membership.id,
      ),
    ].join('|');

    if (_lastActivationKey == activationKey) {
      return;
    }
    _lastActivationKey = activationKey;

    _activeOrganizationCubit.initialize(
      userId: widget.user.uid,
      availableContexts: bootstrap.availableContexts,
      explicitContext: bootstrap.context,
    );
  }

  Future<void> _submitInvitation(OrganizationType type, String code) async {
    if (widget.onInvitationSubmitted != null) {
      await widget.onInvitationSubmitted!(type, code);
      return;
    }

    final InvitationRepository repository = sl<InvitationRepository>();
    final MemberResult<InvitationValidation> validation = await repository
        .validateInvitationCode(code: code);
    if (!validation.isSuccess) {
      throw StateError(
        validation.failure?.message ?? 'Invitation is unavailable.',
      );
    }
    if (!validation.requireValue.canRedeem) {
      throw StateError(
        validation.requireValue.message ??
            'Invitation code cannot be redeemed.',
      );
    }

    final MemberResult<OrganizationMembership> accepted = await repository
        .acceptInvitation(userId: widget.user.uid, code: code);
    if (!accepted.isSuccess) {
      throw StateError(
        accepted.failure?.message ?? 'Could not accept invitation.',
      );
    }

    _lastActivationKey = null;
    await _cubit.load(widget.user.uid);
  }
}

class _BootstrapLoadingView extends StatelessWidget {
  const _BootstrapLoadingView();

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: const SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Preparing your workspace...'),
            ],
          ),
        ),
      ),
    );
  }
}

class _BootstrapFailureView extends StatelessWidget {
  const _BootstrapFailureView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return _CenteredStatusScaffold(
      icon: Icons.error_outline_rounded,
      title: 'Workspace unavailable',
      message: 'We could not load your organization workspace. $message',
      actionLabel: 'Retry',
      onAction: onRetry,
    );
  }
}

class _MembershipUnavailableView extends StatelessWidget {
  const _MembershipUnavailableView({
    required this.memberships,
    required this.onRetry,
  });

  final List<OrganizationMembership> memberships;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final String message = memberships.isEmpty
        ? 'You do not belong to an organization yet.'
        : 'Your organization membership is pending, blocked, or unavailable.';

    return _CenteredStatusScaffold(
      icon: Icons.lock_outline_rounded,
      title: 'Membership unavailable',
      message: message,
      actionLabel: 'Retry',
      onAction: onRetry,
    );
  }
}

class _CenteredStatusScaffold extends StatelessWidget {
  const _CenteredStatusScaffold({
    required this.icon,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Icon(icon, size: 56, color: colorScheme.primary),
                  const SizedBox(height: 20),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: textTheme.headlineSmall?.copyWith(
                      fontFamily: 'Podkova',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurface.withValues(alpha: 0.64),
                    ),
                  ),
                  const SizedBox(height: 24),
                  FilledButton(onPressed: onAction, child: Text(actionLabel)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
