import 'dart:async';

import 'package:flutter/material.dart';

import '../../domain/entities/organization_type.dart';
import 'organization_join_screen.dart';
import 'organization_type_picker_screen.dart';

class OrganizationOnboardingFlow extends StatefulWidget {
  const OrganizationOnboardingFlow({
    super.key,
    required this.onInvitationSubmitted,
  });

  final FutureOr<void> Function(OrganizationType type, String code)
  onInvitationSubmitted;

  @override
  State<OrganizationOnboardingFlow> createState() =>
      _OrganizationOnboardingFlowState();
}

class _OrganizationOnboardingFlowState
    extends State<OrganizationOnboardingFlow> {
  OrganizationType? _selectedType;
  bool _submitting = false;

  void _onTypeSelected(OrganizationType type) {
    setState(() => _selectedType = type);
  }

  void _backToTypePicker() {
    setState(() => _selectedType = null);
  }

  Future<void> _submitInvitation(String code) async {
    final OrganizationType? type = _selectedType;
    if (type == null || _submitting) {
      return;
    }

    _submitting = true;
    try {
      await widget.onInvitationSubmitted(type, code);
    } finally {
      _submitting = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final OrganizationType? selectedType = _selectedType;

    return PopScope(
      canPop: selectedType == null,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (!didPop && selectedType != null) {
          _backToTypePicker();
        }
      },
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 260),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (Widget child, Animation<double> animation) {
          final Animation<Offset> slide = Tween<Offset>(
            begin: const Offset(0.04, 0),
            end: Offset.zero,
          ).animate(animation);

          return FadeTransition(
            opacity: animation,
            child: SlideTransition(position: slide, child: child),
          );
        },
        child: selectedType == null
            ? OrganizationTypePickerScreen(
                key: const ValueKey<String>('organization-type-picker'),
                onTypeSelected: _onTypeSelected,
              )
            : OrganizationJoinScreen(
                key: ValueKey<String>('organization-join-${selectedType.id}'),
                organizationType: selectedType,
                onBack: _backToTypePicker,
                onCodeSubmitted: _submitInvitation,
              ),
      ),
    );
  }
}
