import 'package:barberpro/core/providers/user_data_provider.dart';
import 'package:barberpro/core/services/firestore_service.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class EditWorkHoursScreen extends ConsumerStatefulWidget {
  const EditWorkHoursScreen({super.key});

  @override
  ConsumerState<EditWorkHoursScreen> createState() =>
      _EditWorkHoursScreenState();
}

class _EditWorkHoursScreenState extends ConsumerState<EditWorkHoursScreen> {
  Map<String, bool> _workingDays = {
    "1": true, "2": true, "3": true, "4": true, "5": true, "6": false, "7": false,
  };
  TimeOfDay _startTime = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 18, minute: 0);
  bool _isLoading = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadInitialData();
  }

  void _loadInitialData() {
    final barber = ref.read(barberUserProvider);
    barber.whenData((user) {
      if (user != null && user.workHours != null) {
        final hours = user.workHours!;
        final days = hours['days'] as Map<String, dynamic>?;

        if (days != null) {
          _workingDays =
              days.map((key, value) => MapEntry(key, value as bool));
        }

        final startParts = (hours['startTime'] as String?)?.split(':');
        if (startParts != null && startParts.length == 2) {
          _startTime = TimeOfDay(
              hour: int.parse(startParts[0]), minute: int.parse(startParts[1]));
        }

        final endParts = (hours['endTime'] as String?)?.split(':');
        if (endParts != null && endParts.length == 2) {
          _endTime = TimeOfDay(
              hour: int.parse(endParts[0]), minute: int.parse(endParts[1]));
        }
      }
      if (mounted) {
        setState(() => _isLoading = false);
      }
    });
  }

  Future<void> _selectTime(BuildContext context, bool isStartTime) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: isStartTime ? _startTime : _endTime,
    );
    if (picked != null) {
      setState(() {
        if (isStartTime) {
          _startTime = picked;
        } else {
          _endTime = picked;
        }
      });
    }
  }

  Future<void> _saveWorkHours() async {
    setState(() => _isLoading = true);
    final barberId = ref.read(barberUserProvider).value?.uid;
    if (barberId == null) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text("common_error".tr())));
      }
      setState(() => _isLoading = false);
      return;
    }

    final workHoursData = {
      'days': _workingDays,
      'startTime':
      "${_startTime.hour.toString().padLeft(2, '0')}:${_startTime.minute.toString().padLeft(2, '0')}",
      'endTime':
      "${_endTime.hour.toString().padLeft(2, '0')}:${_endTime.minute.toString().padLeft(2, '0')}",
    };

    try {
      await ref
          .read(firestoreServiceProvider)
          .updateBarberWorkHours(barberId, workHoursData);
      ref.invalidate(barberUserProvider);
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text("common_success".tr())));
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text("common_error".tr())));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final daysOfWeek = {
      "1": "barberSetup_days_monday".tr(), "2": "barberSetup_days_tuesday".tr(),
      "3": "barberSetup_days_wednesday".tr(), "4": "barberSetup_days_thursday".tr(),
      "5": "barberSetup_days_friday".tr(), "6": "barberSetup_days_saturday".tr(),
      "7": "barberSetup_days_sunday".tr(),
    };

    return Scaffold(
      appBar: AppBar(title: Text("barberProfile_edit_workHours".tr())),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ...daysOfWeek.entries.map((entry) {
              return Card(
                margin: const EdgeInsets.only(bottom: 4),
                child: SwitchListTile(
                  title: Text(entry.value),
                  value: _workingDays[entry.key] ?? false,
                  onChanged: (bool value) {
                    setState(() {
                      _workingDays[entry.key] = value;
                    });
                  },
                ),
              );
            }).toList(),
            const Divider(height: 32),
            Text("barberSetup_workHours".tr(),
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _TimePickerChip(
                      label: _startTime.format(context),
                      onTap: () => _selectTime(context, true),
                    ),
                    const Text("-", style: TextStyle(fontSize: 24)),
                    _TimePickerChip(
                      label: _endTime.format(context),
                      onTap: () => _selectTime(context, false),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: ElevatedButton(
            onPressed: _isLoading ? null : _saveWorkHours,
            child: _isLoading
                ? const SizedBox(
                height: 24,
                width: 24,
                child: CircularProgressIndicator(color: Colors.black))
                : Text("common_save".tr()),
          ),
        ),
      ),
    );
  }
}

class _TimePickerChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _TimePickerChip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      onPressed: onTap,
      label: Text(label, style: Theme.of(context).textTheme.titleMedium),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      avatar: const Icon(Icons.access_time_rounded),
    );
  }
}