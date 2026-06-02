// lib/features/barber_setup/presentation/screens/set_work_hours_screen.dart

import 'package:barberpro/data/models/service_model.dart';
import 'package:barberpro/features/barber_setup/presentation/screens/set_location_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class SetWorkHoursScreen extends StatefulWidget {
  final String name;
  final String shopName;
  final String experience;
  final List<ServiceModel> services;
  final String? salonId;
  final String? salonName;
  final bool isSalonOwner;

  const SetWorkHoursScreen({
    super.key,
    required this.name,
    required this.shopName,
    required this.experience,
    required this.services,
    this.salonId,
    this.salonName,
    required this.isSalonOwner,
  });

  @override
  State<SetWorkHoursScreen> createState() => _SetWorkHoursScreenState();
}

class _SetWorkHoursScreenState extends State<SetWorkHoursScreen> {
  final Map<String, bool> _workingDays = {
    "1": true, "2": true, "3": true, "4": true, "5": true, "6": false, "7": false,
  };
  TimeOfDay _startTime = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 18, minute: 0);

  Future<void> _selectTime(BuildContext context, bool isStartTime) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: isStartTime ? _startTime : _endTime,
    );
    if (picked != null) {
      setState(() {
        if (isStartTime) _startTime = picked;
        else _endTime = picked;
      });
    }
  }

  void _goToNextStep() {
    final workHoursData = {
      'days': _workingDays,
      'startTime': "${_startTime.hour.toString().padLeft(2, '0')}:${_startTime.minute.toString().padLeft(2, '0')}",
      'endTime': "${_endTime.hour.toString().padLeft(2, '0')}:${_endTime.minute.toString().padLeft(2, '0')}",
    };

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SetLocationScreen(
          name: widget.name,
          shopName: widget.shopName,
          experience: widget.experience,
          services: widget.services,
          workHours: workHoursData,
          salonId: widget.salonId,
          salonName: widget.salonName,
          isSalonOwner: widget.isSalonOwner,
        ),
      ),
    );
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
      appBar: AppBar(title: Text("barberSetup_step3Title".tr())),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text("barberSetup_step3Subtitle".tr(),
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 24),
            ...daysOfWeek.entries.map((entry) {
              return Card(
                margin: const EdgeInsets.only(bottom: 4),
                child: SwitchListTile(
                  title: Text(entry.value),
                  value: _workingDays[entry.key] ?? false,
                  onChanged: (bool value) => setState(() => _workingDays[entry.key] = value),
                ),
              );
            }).toList(),
            const Divider(height: 32),
            Text("barberSetup_workHours".tr(), style: Theme.of(context).textTheme.titleLarge),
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
            onPressed: _goToNextStep,
            child: Text("barberSetup_nextStep".tr()),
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