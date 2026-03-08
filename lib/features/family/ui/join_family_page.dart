import 'package:famflow/app/providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum _FamilyFlowMode { create, join }

enum FamilyRelationship { mum, dad, guardian, parent, other }

extension FamilyRelationshipX on FamilyRelationship {
  String get label => switch (this) {
        FamilyRelationship.mum => 'Mum',
        FamilyRelationship.dad => 'Dad',
        FamilyRelationship.guardian => 'Guardian',
        FamilyRelationship.parent => 'Parent',
        FamilyRelationship.other => 'Other',
      };

  bool get isParent => switch (this) {
        FamilyRelationship.mum => true,
        FamilyRelationship.dad => true,
        FamilyRelationship.guardian => true,
        FamilyRelationship.parent => true,
        FamilyRelationship.other => false,
      };

  String get inferredRole => isParent ? 'parent' : 'member';
}

class JoinFamilyPage extends ConsumerStatefulWidget {
  const JoinFamilyPage({super.key});

  @override
  ConsumerState<JoinFamilyPage> createState() => _JoinFamilyPageState();
}

class _JoinFamilyPageState extends ConsumerState<JoinFamilyPage> {
  final _formKey = GlobalKey<FormState>();

  var _mode = _FamilyFlowMode.create;
  var _isSubmitting = false;
  FamilyRelationship? _relationship;

  final _familyNameController = TextEditingController();
  final _inviteCodeController = TextEditingController();

  final _familyNameFocus = FocusNode();
  final _inviteCodeFocus = FocusNode();

  @override
  void dispose() {
    _familyNameController.dispose();
    _inviteCodeController.dispose();
    _familyNameFocus.dispose();
    _inviteCodeFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusManager.instance.primaryFocus?.unfocus();

    if (!_formKey.currentState!.validate()) return;

    final relationship = _relationship;
    if (relationship == null) return;

    setState(() => _isSubmitting = true);
    try {
      var authRepository = ref.read(authRepositoryProvider);
      final familyRepository = ref.read(familyRepositoryProvider);
      
      if (_mode == _FamilyFlowMode.create) {
        await familyRepository.createFamily(
          name: _familyNameController.text.trim(),
          createdBy: authRepository.currentUser!.uid,
          role: relationship.inferredRole,
          relationshipLabel: relationship.label
        );
      } else {
        await familyRepository.joinFamily(
          inviteCode: _inviteCodeController.text.trim(),
          joinedBy: authRepository.currentUser!.uid,
          relationshipLabel: relationship.label,
          role: relationship.inferredRole,
        );
      }
      
      if (!mounted) return;

      final messenger = ScaffoldMessenger.of(context);
      messenger.clearSnackBars();

      switch (_mode) {
        case _FamilyFlowMode.create:
          messenger.showSnackBar(
            SnackBar(content: Text('Created "${_familyNameController.text.trim()}" (not yet wired).')),
          );
          break;
        case _FamilyFlowMode.join:
          messenger.showSnackBar(
            SnackBar(content: Text('Joining with code "${_inviteCodeController.text.trim()}" (not yet wired).')),
          );
          break;
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _setMode(_FamilyFlowMode mode) {
    if (_mode == mode) return;
    setState(() => _mode = mode);

    // Reset errors and move focus to the relevant input.
    _formKey.currentState?.reset();
    if (mode == _FamilyFlowMode.create) {
      _inviteCodeController.clear();
      _familyNameFocus.requestFocus();
    } else {
      _familyNameController.clear();
      _inviteCodeFocus.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Family'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Create or join your family',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              'Keep calendars, tasks, and plans in one shared space.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 18),
    
            SegmentedButton<_FamilyFlowMode>(
              segments: const [
                ButtonSegment(value: _FamilyFlowMode.create, label: Text('Create')),
                ButtonSegment(value: _FamilyFlowMode.join, label: Text('Join')),
              ],
              selected: {_mode},
              onSelectionChanged: (s) => _setMode(s.first),
            ),
            const SizedBox(height: 14),
    
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                      Text(
                        'How are you related?',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 55,
                        child: FormField<FamilyRelationship>(
                          initialValue: _relationship,
                          validator: (value) => value == null ? 'Please choose one.' : null,
                          builder: (state) {
                            return InputDecorator(
                              decoration: InputDecoration(
                                hintText: 'Select one',
                                errorText: state.errorText,
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<FamilyRelationship>(
                                  value: state.value,
                                  isExpanded: true,
                                  items: FamilyRelationship.values
                                      .map(
                                        (r) => DropdownMenuItem(
                                          value: r,
                                          child: Text(r.label),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: _isSubmitting
                                      ? null
                                      : (value) {
                                          state.didChange(value);
                                          setState(() => _relationship = value);
                                        },
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 14),

                    if (_mode == _FamilyFlowMode.create) ...[
                      Text(
                        'Family name',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _familyNameController,
                        focusNode: _familyNameFocus,
                        textInputAction: TextInputAction.done,
                        autofillHints: const [AutofillHints.organizationName],
                        decoration: const InputDecoration(
                          hintText: 'e.g. The Parkers',
                        ),
                        onFieldSubmitted: (_) => _submit(),
                        validator: (value) {
                          final v = value?.trim() ?? '';
                          if (v.isEmpty) return 'Please enter a family name.';
                          if (v.length < 2) return 'Family name is too short.';
                          if (v.length > 40) return 'Keep it under 40 characters.';
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'You can change this later.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    ] else ...[
                      Text(
                        'Invite code',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _inviteCodeController,
                        focusNode: _inviteCodeFocus,
                        textInputAction: TextInputAction.done,
                        textCapitalization: TextCapitalization.characters,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9-]')),
                          _UpperCaseTextFormatter(),
                          LengthLimitingTextInputFormatter(24),
                        ],
                        decoration: const InputDecoration(
                          hintText: 'e.g. FAM-7K2Q9',
                        ),
                        onFieldSubmitted: (_) => _submit(),
                        validator: (value) {
                          final v = (value ?? '').trim();
                          if (v.isEmpty) return 'Enter an invite code.';
                          if (v.length < 4) return 'That code looks too short.';
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Ask a family admin to share an invite code.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    ],
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: _isSubmitting ? null : _submit,
                        child: _isSubmitting
                            ? const SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : Text(_mode == _FamilyFlowMode.create ? 'Create family' : 'Join family'),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextButton(
                      onPressed: () {
                        showDialog<void>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Invite codes'),
                            content: const Text(
                              'Invite codes let someone join your family without sharing passwords.\n\n'
                              'Admins can generate and rotate codes at any time.',
                            ),
                            actions: [
                              TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Got it')),
                            ],
                          ),
                        );
                      },
                      child: const Text('How this works'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final upper = newValue.text.toUpperCase();
    if (upper == newValue.text) return newValue;
    return newValue.copyWith(
      text: upper,
      selection: newValue.selection,
      composing: TextRange.empty,
    );
  }
}
 