import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_theme.dart';
import '../providers/hangout_providers.dart';

class CreateHangoutSheet extends ConsumerStatefulWidget {
  const CreateHangoutSheet({super.key});

  @override
  ConsumerState<CreateHangoutSheet> createState() => _CreateHangoutSheetState();
}

class _CreateHangoutSheetState extends ConsumerState<CreateHangoutSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _placeController = TextEditingController();
  DateTime _startsAt = DateTime.now().add(const Duration(minutes: 30));
  int _capacity = 6;
  bool _saving = false;

  @override
  void dispose() {
    _titleController.dispose();
    _placeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Container(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 24 + bottomInset),
      decoration: const BoxDecoration(
        color: AppTheme.canvas,
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(color: Colors.black12, borderRadius: BorderRadius.circular(5)),
                ),
              ),
              const SizedBox(height: 20),
              const Text('Start something.', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
              const SizedBox(height: 5),
              Text('Good plans don’t need much planning.', style: TextStyle(color: Colors.grey.shade600)),
              const SizedBox(height: 22),
              _fieldLabel('WHAT ARE YOU DOING?'),
              TextFormField(
                controller: _titleController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(hintText: 'e.g. Chai break, anyone?'),
                validator: (value) => value == null || value.trim().isEmpty ? 'Add a hangout title' : null,
              ),
              const SizedBox(height: 15),
              _fieldLabel('WHERE ARE YOU MEETING?'),
              TextFormField(
                controller: _placeController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(hintText: 'e.g. Main canteen'),
                validator: (value) => value == null || value.trim().isEmpty ? 'Add a place' : null,
              ),
              const SizedBox(height: 15),
              _fieldLabel('WHEN?'),
              InkWell(
                onTap: _pickDateTime,
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
                  child: Row(
                    children: [
                      const Icon(Icons.schedule, color: AppTheme.green),
                      const SizedBox(width: 10),
                      Text(DateFormat('EEE, d MMM · h:mm a').format(_startsAt),
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      const Spacer(),
                      const Icon(Icons.edit_outlined, size: 18),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 15),
              _fieldLabel('HOW MANY PEOPLE IN TOTAL?'),
              Row(
                children: [
                  IconButton(
                    onPressed: _capacity > 2 ? () => setState(() => _capacity--) : null,
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  Text('$_capacity people', style: const TextStyle(fontWeight: FontWeight.w700)),
                  IconButton(
                    onPressed: _capacity < 30 ? () => setState(() => _capacity++) : null,
                    icon: const Icon(Icons.add_circle_outline, color: AppTheme.green),
                  ),
                  const Spacer(),
                  Text('Including you', style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                ],
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: _saving ? null : _submit,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.green,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: _saving
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Create hangout', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _fieldLabel(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 7),
        child: Text(text, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: .8)),
      );

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _startsAt,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_startsAt));
    if (time == null || !mounted) return;
    final chosen = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    if (chosen.isBefore(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Choose a future time.')));
      return;
    }
    setState(() => _startsAt = chosen);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_startsAt.isBefore(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Choose a future time.')));
      return;
    }
    setState(() => _saving = true);
    try {
      await ref.read(hangoutsProvider.notifier).create(
            title: _titleController.text,
            place: _placeController.text,
            startsAt: _startsAt,
            capacity: _capacity,
          );
      if (mounted) Navigator.pop(context);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not create hangout: $error')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}
