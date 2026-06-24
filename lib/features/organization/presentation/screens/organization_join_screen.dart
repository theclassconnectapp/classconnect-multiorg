import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/animation/motion.dart';
import '../../domain/entities/organization_type.dart';

class OrganizationJoinScreen extends StatefulWidget {
  const OrganizationJoinScreen({
    super.key,
    required this.onCodeSubmitted,
    this.organizationType,
    this.onBack,
  });

  final FutureOr<void> Function(String code) onCodeSubmitted;
  final OrganizationType? organizationType;
  final VoidCallback? onBack;

  @override
  State<OrganizationJoinScreen> createState() => _OrganizationJoinScreenState();
}

class _OrganizationJoinScreenState extends State<OrganizationJoinScreen> {
  final TextEditingController _controller = TextEditingController();
  bool _submitting = false;
  String? _errorText;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final String code = _controller.text.trim();
    if (code.isEmpty) {
      setState(() => _errorText = 'Enter an invite code');
      return;
    }

    setState(() {
      _submitting = true;
      _errorText = null;
    });

    try {
      await widget.onCodeSubmitted(code);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final Size screenSize = MediaQuery.of(context).size;
    final bool isTablet = screenSize.width >= 600;
    final double horizontalPadding = isTablet ? screenSize.width * 0.12 : 24;
    final OrganizationType? organizationType = widget.organizationType;
    final String title = organizationType == null
        ? 'Join your organization'
        : 'Join ${organizationType.label}';

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: widget.onBack == null
            ? null
            : PressableScale(
                onTap: widget.onBack,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: widget.onBack,
                ),
              ),
      ),
      body: SafeArea(
        child: FadeSlideIn(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    const SizedBox(height: 20),
                    const _HeaderBanner(),
                    const SizedBox(height: 32),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Podkova',
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      organizationType == null
                          ? 'Enter the invite code shared by your organization admin.'
                          : 'Enter the invite code shared by your ${organizationType.label.toLowerCase()} admin.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: colorScheme.onSurface.withValues(alpha: 0.58),
                      ),
                    ),
                    const SizedBox(height: 28),
                    _JoinCard(
                      controller: _controller,
                      errorText: _errorText,
                      submitting: _submitting,
                      onSubmit: _submit,
                    ),
                    const Spacer(),
                    Divider(color: colorScheme.outlineVariant),
                    const SizedBox(height: 8),
                    Text(
                      'Ask your admin for an invite code if you do not have one',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Podkova',
                        fontSize: 12,
                        color: colorScheme.onSurface.withValues(alpha: 0.50),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HeaderBanner extends StatelessWidget {
  const _HeaderBanner();

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 20),
      decoration: BoxDecoration(
        color: colorScheme.primary,
        borderRadius: BorderRadius.circular(20),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: colorScheme.primary.withValues(alpha: 0.24),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Text(
        'Class Connect',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: 'Podkova',
          fontSize: 22,
          fontWeight: FontWeight.w600,
          color: colorScheme.onPrimary,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

class _JoinCard extends StatelessWidget {
  const _JoinCard({
    required this.controller,
    required this.errorText,
    required this.submitting,
    required this.onSubmit,
  });

  final TextEditingController controller;
  final String? errorText;
  final bool submitting;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colorScheme.outline.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          TextField(
            controller: controller,
            enabled: !submitting,
            textCapitalization: TextCapitalization.characters,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              labelText: 'Invite code',
              errorText: errorText,
              prefixIcon: const Icon(Icons.key_rounded),
              border: const OutlineInputBorder(),
            ),
            onSubmitted: submitting ? null : (_) => onSubmit(),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: submitting ? null : onSubmit,
              child: submitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Continue'),
            ),
          ),
        ],
      ),
    );
  }
}
