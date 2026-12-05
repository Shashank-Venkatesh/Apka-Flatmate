import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/neubrutalist.dart';
import 'profile_data.dart';
import 'profile_state.dart';

class ProfileEditScreen extends ConsumerWidget {
  const ProfileEditScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileControllerProvider);
    return profile.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) =>
          Center(child: Text('Could not load profile: $error')),
      data: (data) => _ProfileEditForm(profile: data),
    );
  }
}

class _ProfileEditForm extends ConsumerStatefulWidget {
  const _ProfileEditForm({required this.profile});

  final ProfileData profile;

  @override
  ConsumerState<_ProfileEditForm> createState() => _ProfileEditFormState();
}

class _ProfileEditFormState extends ConsumerState<_ProfileEditForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _ageController;
  late final TextEditingController _professionController;
  late final TextEditingController _locationController;
  late final TextEditingController _budgetController;
  late DateTime _moveInDate;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.profile.fullName);
    _ageController = TextEditingController(text: widget.profile.age.toString());
    _professionController = TextEditingController(
      text: widget.profile.profession,
    );
    _locationController = TextEditingController(
      text: widget.profile.preferredLocation,
    );
    _budgetController = TextEditingController(
      text: widget.profile.monthlyBudget.toString(),
    );
    _moveInDate = widget.profile.expectedMoveInDate;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _professionController.dispose();
    _locationController.dispose();
    _budgetController.dispose();
    super.dispose();
  }

  Future<void> _selectMoveInDate() async {
    final today = DateTime.now();
    final firstSelectableDate = DateTime(today.year, today.month, today.day);
    final initialDate = _moveInDate.isBefore(firstSelectableDate)
        ? firstSelectableDate
        : _moveInDate;
    final session = _MoveInDatePickerSession(initialDate);
    final result = await showDialog<_MoveInDatePickerResult>(
      context: context,
      builder: (context) => _MoveInDatePickerDialog(
        session: session,
        initialDate: initialDate,
        firstDate: firstSelectableDate,
        lastDate: firstSelectableDate.add(const Duration(days: 730)),
      ),
    );
    if (!mounted) return;
    if (result == null) {
      setState(() => _moveInDate = session.selectedDate);
    } else if (result.date != null) {
      setState(() => _moveInDate = result.date!);
    }
  }

  Future<void> _save() async {
    if (_isSaving) return;
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    final updated = widget.profile.copyWith(
      fullName: _nameController.text.trim(),
      age: int.parse(_ageController.text.trim()),
      profession: _professionController.text.trim(),
      preferredLocation: _locationController.text.trim(),
      monthlyBudget: int.parse(_budgetController.text.trim()),
      expectedMoveInDate: _moveInDate,
    );
    try {
      await ref.read(profileControllerProvider.notifier).save(updated);
      if (mounted) context.pop();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not save your profile: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  String? _requiredText(String? value, String label) {
    if (value == null || value.trim().isEmpty) return '$label is required.';
    return null;
  }

  String? _numberInRange(
    String? value, {
    required String label,
    required int minimum,
    required int maximum,
  }) {
    final number = int.tryParse(value?.trim() ?? '');
    if (number == null) return '$label must be a whole number.';
    if (number < minimum || number > maximum) {
      return '$label must be between $minimum and $maximum.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('EDIT PROFILE')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'YOUR DETAILS',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const ValueKey('profile-name'),
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Full name'),
              textCapitalization: TextCapitalization.words,
              validator: (value) => _requiredText(value, 'Full name'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const ValueKey('profile-age'),
              controller: _ageController,
              decoration: const InputDecoration(labelText: 'Age'),
              keyboardType: TextInputType.number,
              validator: (value) => _numberInRange(
                value,
                label: 'Age',
                minimum: 18,
                maximum: 100,
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const ValueKey('profile-profession'),
              controller: _professionController,
              decoration: const InputDecoration(labelText: 'Profession'),
              validator: (value) => _requiredText(value, 'Profession'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const ValueKey('profile-location'),
              controller: _locationController,
              decoration: const InputDecoration(
                labelText: 'Preferred location',
              ),
              validator: (value) => _requiredText(value, 'Location'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const ValueKey('profile-budget'),
              controller: _budgetController,
              decoration: const InputDecoration(
                labelText: 'Monthly budget (₹)',
              ),
              keyboardType: TextInputType.number,
              validator: (value) => _numberInRange(
                value,
                label: 'Monthly budget',
                minimum: 1000,
                maximum: 1000000,
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _selectMoveInDate,
              icon: const Icon(Icons.calendar_month),
              label: Text(
                'MOVE-IN DATE · ${widget.profile.copyWith(expectedMoveInDate: _moveInDate).expectedMoveInLabel}',
              ),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                foregroundColor: AppColors.black,
                side: const BorderSide(color: AppColors.black, width: 2),
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.zero,
                ),
              ),
            ),
            const SizedBox(height: 24),
            NBButton(
              label: _isSaving ? 'SAVING…' : 'SAVE CHANGES',
              onPressed: _save,
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: _isSaving ? null : () => context.pop(),
              child: const Text('CANCEL'),
            ),
          ],
        ),
      ),
    );
  }
}

class _MoveInDatePickerDialog extends StatefulWidget {
  const _MoveInDatePickerDialog({
    required this.session,
    required this.initialDate,
    required this.firstDate,
    required this.lastDate,
  });

  final _MoveInDatePickerSession session;
  final DateTime initialDate;
  final DateTime firstDate;
  final DateTime lastDate;

  @override
  State<_MoveInDatePickerDialog> createState() =>
      _MoveInDatePickerDialogState();
}

class _MoveInDatePickerDialogState extends State<_MoveInDatePickerDialog> {
  late DateTime _selectedDate = widget.session.selectedDate;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('SELECT MOVE-IN DATE'),
      contentPadding: const EdgeInsets.fromLTRB(8, 12, 8, 0),
      content: SizedBox(
        width: 320,
        height: 340,
        child: CalendarDatePicker(
          initialDate: widget.initialDate,
          firstDate: widget.firstDate,
          lastDate: widget.lastDate,
          onDateChanged: (date) => setState(() {
            _selectedDate = date;
            widget.session.selectedDate = date;
          }),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () =>
              Navigator.of(context).pop(const _MoveInDatePickerResult.cancel()),
          child: const Text('CANCEL'),
        ),
        TextButton(
          onPressed: () =>
              Navigator.of(context).pop(_MoveInDatePickerResult(_selectedDate)),
          child: const Text('OK'),
        ),
      ],
    );
  }
}

class _MoveInDatePickerSession {
  _MoveInDatePickerSession(this.selectedDate);

  DateTime selectedDate;
}

class _MoveInDatePickerResult {
  const _MoveInDatePickerResult(this.date);

  const _MoveInDatePickerResult.cancel() : date = null;

  final DateTime? date;
}
