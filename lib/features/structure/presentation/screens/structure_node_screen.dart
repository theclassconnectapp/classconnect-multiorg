import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/config/organization_terminology.dart';
import '../../domain/entities/structure_node.dart';
import '../../domain/repositories/structure_repository.dart';
import '../../domain/services/structure_permission_resolver.dart';
import '../cubit/structure_cubit.dart';
import '../cubit/structure_state.dart';

class StructureNodeScreen extends StatelessWidget {
  const StructureNodeScreen({
    super.key,
    required this.node,
    required this.terminology,
    required this.permissions,
  });

  final StructureNode node;
  final OrganizationTerminology terminology;
  final StructurePermissions permissions;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(node.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: <Widget>[
          if (permissions.canEditStructureNode)
            IconButton(
              tooltip: 'Edit ${terminology.labelForNodeType(node.type)}',
              icon: const Icon(Icons.edit_rounded),
              onPressed: () => showStructureNodeForm(
                context: context,
                terminology: terminology,
                permissions: permissions,
                existingNode: node,
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: BlocListener<StructureCubit, StructureState>(
          listenWhen: (StructureState previous, StructureState current) {
            return previous.mutationMessage != current.mutationMessage &&
                current.mutationMessage != null;
          },
          listener: (BuildContext context, StructureState state) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.mutationMessage!)));
          },
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: colorScheme.outline.withValues(alpha: 0.16),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      node.title,
                      style: textTheme.headlineSmall?.copyWith(
                        fontFamily: 'Podkova',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _InfoPill(
                      icon: Icons.account_tree_rounded,
                      label: terminology.labelForNodeType(node.type),
                    ),
                    if (node.description?.trim().isNotEmpty ==
                        true) ...<Widget>[
                      const SizedBox(height: 16),
                      Text(node.description!, style: textTheme.bodyMedium),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _DetailMetricRow(node: node, terminology: terminology),
              const SizedBox(height: 14),
              if (permissions.canArchiveStructureNode)
                OutlinedButton.icon(
                  icon: const Icon(Icons.archive_outlined),
                  label: Text(
                    'Archive ${terminology.labelForNodeType(node.type)}',
                  ),
                  onPressed: () => _confirmArchive(context),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmArchive(BuildContext context) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Archive node'),
          content: Text('Archive ${node.title}?'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Archive'),
            ),
          ],
        );
      },
    );
    if (confirmed == true && context.mounted) {
      await context.read<StructureCubit>().archiveNode(node.id);
    }
  }
}

class _DetailMetricRow extends StatelessWidget {
  const _DetailMetricRow({required this.node, required this.terminology});

  final StructureNode node;
  final OrganizationTerminology terminology;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: <Widget>[
        if (node.childCount != null)
          _InfoPill(
            icon: Icons.account_tree_outlined,
            label: '${node.childCount} child nodes',
          ),
        if (node.memberCount != null)
          _InfoPill(
            icon: Icons.groups_rounded,
            label: '${node.memberCount} ${terminology.membersHeading}',
          ),
        if (node.groupCount != null)
          _InfoPill(
            icon: Icons.forum_rounded,
            label: '${node.groupCount} linked groups',
          ),
      ],
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 16, color: colorScheme.primary),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

Future<void> showStructureNodeForm({
  required BuildContext context,
  required OrganizationTerminology terminology,
  required StructurePermissions permissions,
  StructureNode? parentNode,
  StructureNode? existingNode,
}) async {
  final StructureState state = context.read<StructureCubit>().state;
  final String? organizationId = state.organizationId;
  if (organizationId == null) return;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (BuildContext sheetContext) {
      return BlocProvider<StructureCubit>.value(
        value: context.read<StructureCubit>(),
        child: _StructureNodeForm(
          organizationId: organizationId,
          terminology: terminology,
          permissions: permissions,
          parentNode: parentNode,
          existingNode: existingNode,
        ),
      );
    },
  );
}

class _StructureNodeForm extends StatefulWidget {
  const _StructureNodeForm({
    required this.organizationId,
    required this.terminology,
    required this.permissions,
    this.parentNode,
    this.existingNode,
  });

  final String organizationId;
  final OrganizationTerminology terminology;
  final StructurePermissions permissions;
  final StructureNode? parentNode;
  final StructureNode? existingNode;

  @override
  State<_StructureNodeForm> createState() => _StructureNodeFormState();
}

class _StructureNodeFormState extends State<_StructureNodeForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;

  bool get _isEditing => widget.existingNode != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.existingNode?.name);
    _descriptionController = TextEditingController(
      text: widget.existingNode?.description,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final StructureNodeType nodeType = _isEditing
        ? widget.existingNode!.type
        : widget.terminology.childTypeForParent(widget.parentNode);
    final String typeLabel = widget.terminology.labelForNodeType(nodeType);

    return BlocBuilder<StructureCubit, StructureState>(
      builder: (BuildContext context, StructureState state) {
        final bool isSaving = state.status == StructureStatus.mutating;
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 18,
            bottom: MediaQuery.viewInsetsOf(context).bottom + 20,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  _isEditing ? 'Edit $typeLabel' : 'Create $typeLabel',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
                if (widget.parentNode != null) ...<Widget>[
                  const SizedBox(height: 6),
                  Text(
                    'Inside ${widget.parentNode!.title}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withValues(alpha: 0.66),
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                TextFormField(
                  controller: _nameController,
                  enabled: !isSaving,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(labelText: '$typeLabel name'),
                  validator: (String? value) {
                    final String trimmed = value?.trim() ?? '';
                    if (trimmed.isEmpty) return 'Enter a name.';
                    if (trimmed.length < 2) return 'Use at least 2 characters.';
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descriptionController,
                  enabled: !isSaving,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    alignLabelWithHint: true,
                  ),
                ),
                if (state.mutationMessage != null) ...<Widget>[
                  const SizedBox(height: 12),
                  Text(
                    state.mutationMessage!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                Row(
                  children: <Widget>[
                    TextButton(
                      onPressed: isSaving ? null : () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                    const Spacer(),
                    FilledButton.icon(
                      icon: isSaving
                          ? const SizedBox.square(
                              dimension: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.check_rounded),
                      label: Text(_isEditing ? 'Save' : 'Create'),
                      onPressed: isSaving ? null : () => _submit(nodeType),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _submit(StructureNodeType nodeType) async {
    if (!_formKey.currentState!.validate()) return;
    final StructureCubit cubit = context.read<StructureCubit>();
    final String name = _nameController.text.trim();
    final String description = _descriptionController.text.trim();

    final bool success;
    if (_isEditing) {
      success = await cubit.updateNode(
        nodeId: widget.existingNode!.id,
        update: StructureNodeUpdate(
          name: name,
          displayName: name,
          description: description.isEmpty ? null : description,
        ),
      );
    } else {
      success = await cubit.createNode(
        StructureNodeDraft(
          organizationId: widget.organizationId,
          parentId: widget.parentNode?.id,
          type: nodeType,
          name: name,
          displayName: name,
          description: description.isEmpty ? null : description,
        ),
      );
    }

    if (success && mounted) {
      Navigator.of(context).pop();
    }
  }
}
