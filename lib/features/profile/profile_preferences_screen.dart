import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/neubrutalist.dart';
import '../discover/filtering/discover_filters.dart';
import 'profile_data.dart';
import 'profile_state.dart';

class ProfilePreferencesScreen extends ConsumerWidget {
  const ProfilePreferencesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileControllerProvider);
    return profile.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) =>
          Center(child: Text('Could not load profile: $error')),
      data: (data) => _PreferencesEditor(profile: data),
    );
  }
}

class _PreferencesEditor extends ConsumerStatefulWidget {
  const _PreferencesEditor({required this.profile});

  final ProfileData profile;

  @override
  ConsumerState<_PreferencesEditor> createState() => _PreferencesEditorState();
}

class _PreferencesEditorState extends ConsumerState<_PreferencesEditor> {
  late Map<FilterField, Set<String>> _lifestyle;
  late Map<ProfileExpectation, Set<String>> _expectations;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _lifestyle = {
      for (final entry in widget.profile.lifestyle.entries)
        entry.key: Set<String>.of(entry.value),
    };
    _expectations = {
      for (final entry in widget.profile.expectations.entries)
        entry.key: Set<String>.of(entry.value),
    };
  }

  void _toggleLifestyle(FilterField field, String option) {
    final values = Set<String>.of(_lifestyle[field] ?? const {});
    if (values.contains(option)) {
      values.remove(option);
    } else if (field.allowsMultipleProfileValues) {
      values.add(option);
    } else {
      values
        ..clear()
        ..add(option);
    }
    setState(() {
      if (values.isEmpty) {
        _lifestyle.remove(field);
      } else {
        _lifestyle[field] = values;
      }
    });
  }

  void _toggleExpectation(ProfileExpectation field, String option) {
    final values = Set<String>.of(_expectations[field] ?? const {});
    if (values.contains(option)) {
      values.remove(option);
    } else if (field.allowsMultipleValues) {
      values.add(option);
    } else {
      values
        ..clear()
        ..add(option);
    }
    setState(() {
      if (values.isEmpty) {
        _expectations.remove(field);
      } else {
        _expectations[field] = values;
      }
    });
  }

  Future<void> _save() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    try {
      await ref
          .read(profileControllerProvider.notifier)
          .save(
            widget.profile.copyWith(
              lifestyle: _lifestyle,
              expectations: _expectations,
            ),
          );
      if (mounted) context.pop();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not save your preferences: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('LIFESTYLE & EXPECTATIONS')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'LIFESTYLE',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          for (final category in FilterCategory.values) ...[
            _PreferenceSection(
              title: category.title,
              fields: category.fields,
              selectedValues: _lifestyle,
              onSelected: _toggleLifestyle,
            ),
            const SizedBox(height: 12),
          ],
          const Text(
            'FLATMATE EXPECTATIONS',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          for (final field in ProfileExpectation.values) ...[
            _ExpectationSection(
              field: field,
              selectedValues: _expectations[field] ?? const {},
              onSelected: (option) => _toggleExpectation(field, option),
            ),
            const SizedBox(height: 12),
          ],
          NBButton(
            label: _isSaving ? 'SAVING…' : 'SAVE PREFERENCES',
            onPressed: _save,
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: _isSaving ? null : () => context.pop(),
            child: const Text('CANCEL'),
          ),
        ],
      ),
    );
  }
}

class _PreferenceSection extends StatelessWidget {
  const _PreferenceSection({
    required this.title,
    required this.fields,
    required this.selectedValues,
    required this.onSelected,
  });

  final String title;
  final List<FilterField> fields;
  final Map<FilterField, Set<String>> selectedValues;
  final void Function(FilterField field, String option) onSelected;

  @override
  Widget build(BuildContext context) {
    return NBCard(
      color: AppColors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
          for (final field in fields) ...[
            const SizedBox(height: 12),
            Text(
              field.label,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final option in field.options)
                  _PreferenceOption(
                    label: option,
                    selected: selectedValues[field]?.contains(option) ?? false,
                    onPressed: () => onSelected(field, option),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _ExpectationSection extends StatelessWidget {
  const _ExpectationSection({
    required this.field,
    required this.selectedValues,
    required this.onSelected,
  });

  final ProfileExpectation field;
  final Set<String> selectedValues;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return NBCard(
      color: AppColors.orange,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            field.label,
            style: const TextStyle(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final option in field.options)
                _PreferenceOption(
                  label: option,
                  selected: selectedValues.contains(option),
                  onPressed: () => onSelected(option),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PreferenceOption extends StatelessWidget {
  const _PreferenceOption({
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: onPressed,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? AppColors.yellow : AppColors.white,
            border: Border.all(color: AppColors.black, width: 2),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
          ),
        ),
      ),
    );
  }
}
