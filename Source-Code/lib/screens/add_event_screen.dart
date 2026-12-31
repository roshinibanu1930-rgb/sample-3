import 'package:material_ui/material_ui.dart';

import '../models/event_item.dart';
import '../theme/app_theme.dart';

class AddEventScreen extends StatefulWidget {
  const AddEventScreen({super.key, this.initialEvent});

  final EventItem? initialEvent;

  @override
  State<AddEventScreen> createState() => _AddEventScreenState();
}

class _AddEventScreenState extends State<AddEventScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _customOccasionController = TextEditingController();
  final _notesController = TextEditingController();

  String _relationship = 'Family';
  OccasionType _occasionType = OccasionType.birthday;
  DateTime? _selectedDate;
  String? _dateError;

  static const _relationships = ['Family', 'Friend', 'Partner', 'Colleague', 'Other'];

  bool get _isEditing => widget.initialEvent != null;

  @override
  void initState() {
    super.initState();
    final e = widget.initialEvent;
    if (e != null) {
      _nameController.text = e.name;
      _customOccasionController.text = e.customOccasion ?? '';
      _notesController.text = e.notes ?? '';
      _relationship = _relationships.contains(e.relationship) ? e.relationship : 'Other';
      _occasionType = e.occasionType;
      _selectedDate = e.date;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _customOccasionController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: DateTime(1920),
      lastDate: DateTime(now.year + 10),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _dateError = null;
      });
    }
  }

  void _save() {
    final formValid = _formKey.currentState?.validate() ?? false;
    if (_selectedDate == null) {
      setState(() => _dateError = 'Please select a date');
    }
    if (!formValid || _selectedDate == null) return;

    final item = EventItem(
      name: _nameController.text.trim(),
      relationship: _relationship,
      occasionType: _occasionType,
      customOccasion: _occasionType == OccasionType.custom
          ? _customOccasionController.text.trim()
          : null,
      date: _selectedDate!,
      notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
    );

    Navigator.of(context).pop(item);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Special Date' : 'Add Special Date'),
        backgroundColor: AppTheme.backgroundTint,
      ),
      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            TextFormField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: "Person's Name",
                hintText: 'e.g. Maya',
                prefixIcon: Icon(Icons.person_outline),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                final trimmed = value?.trim() ?? '';
                if (trimmed.isEmpty) {
                  return 'Please enter the person\'s name';
                }
                if (trimmed.length < 2) {
                  return 'Name must be at least 2 characters';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _relationship,
              decoration: const InputDecoration(
                labelText: 'Relationship',
                prefixIcon: Icon(Icons.people_outline),
                border: OutlineInputBorder(),
              ),
              items: _relationships
                  .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _relationship = value);
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<OccasionType>(
              initialValue: _occasionType,
              decoration: const InputDecoration(
                labelText: 'Occasion Type',
                prefixIcon: Icon(Icons.celebration_outlined),
                border: OutlineInputBorder(),
              ),
              items: OccasionType.values
                  .map((t) => DropdownMenuItem(value: t, child: Text(t.label)))
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _occasionType = value);
              },
            ),
            if (_occasionType == OccasionType.custom) ...[
              const SizedBox(height: 16),
              TextFormField(
                controller: _customOccasionController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Custom Occasion Name',
                  hintText: 'e.g. Graduation, Housewarming',
                  prefixIcon: Icon(Icons.edit_calendar_outlined),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (_occasionType == OccasionType.custom &&
                      (value == null || value.trim().isEmpty)) {
                    return 'Please name the custom special day';
                  }
                  return null;
                },
              ),
            ],
            const SizedBox(height: 16),
            InkWell(
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(12),
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: 'Date',
                  prefixIcon: const Icon(Icons.calendar_today_outlined),
                  border: const OutlineInputBorder(),
                  errorText: _dateError,
                ),
                child: Text(
                  _selectedDate == null
                      ? 'Select date'
                      : '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: _selectedDate == null
                        ? colors.onSurfaceVariant
                        : colors.onSurface,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notesController,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Notes (Optional)',
                hintText: 'Gift ideas, favorite colors, or message notes',
                prefixIcon: Icon(Icons.notes_outlined),
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 52,
              child: FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.check),
                label: Text(_isEditing ? 'Update Event' : 'Save Event'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
