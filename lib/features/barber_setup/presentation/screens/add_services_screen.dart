// lib/features/barber_setup/presentation/screens/add_services_screen.dart

import 'package:barberpro/core/services/money_service.dart';
import 'package:barberpro/data/models/service_model.dart';
import 'package:barberpro/features/barber_services/presentation/widgets/add_service_sheet.dart';
import 'package:barberpro/features/barber_setup/presentation/screens/set_work_hours_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

class AddServicesScreen extends StatefulWidget {
  final String name;
  final String shopName;
  final String experience;
  final String? salonId;
  final String? salonName;
  final bool isSalonOwner;

  const AddServicesScreen({
    super.key,
    required this.name,
    required this.shopName,
    required this.experience,
    this.salonId,
    this.salonName,
    this.isSalonOwner = false,
  });

  @override
  State<AddServicesScreen> createState() => _AddServicesScreenState();
}

class _AddServicesScreenState extends State<AddServicesScreen> {
  final List<ServiceModel> _services = [];

  void _showAddServiceDialog() {
    showAddServiceSheet(
      context,
      onAdd: (name, price, duration) {
        setState(() {
          _services.add(ServiceModel(
            id: const Uuid().v4(),
            name: name,
            price: price,
            durationInMinutes: duration,
          ));
        });
      },
    );
  }

  void _deleteService(String id) {
    setState(() => _services.removeWhere((s) => s.id == id));
  }

  void _goToNextStep() {
    if (_services.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("addService_atLeastOne".tr()),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        ),
      );
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SetWorkHoursScreen(
          name: widget.name,
          shopName: widget.shopName,
          experience: widget.experience,
          services: _services,
          salonId: widget.salonId,
          salonName: widget.salonName,
          isSalonOwner: widget.isSalonOwner,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).primaryColor;

    return Scaffold(
      appBar: AppBar(title: Text("barberSetup_step2Title".tr())),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              "barberSetup_step2Subtitle".tr(),
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 20),

            // Add service button
            ElevatedButton.icon(
              onPressed: _showAddServiceDialog,
              icon: const Icon(Icons.add_circle_outline_rounded),
              label: Text("barberSetup_addService".tr()),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                backgroundColor: primary,
                foregroundColor: Colors.white,
                elevation: 0,
              ),
            ),

            const Divider(height: 28),

            Expanded(
              child: _services.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.design_services_outlined,
                              size: 48, color: Colors.grey.shade400),
                          const SizedBox(height: 12),
                          Text(
                            "barberSetup_noServicesAdded".tr(),
                            style: TextStyle(color: Colors.grey.shade500),
                          ),
                        ],
                      ),
                    )
                  : ListView.separated(
                      itemCount: _services.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (ctx, i) {
                        final svc = _services[i];
                        return Container(
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF1C1C1E) : Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isDark
                                  ? const Color(0xFF38383A)
                                  : const Color(0xFFE5E5EA),
                              width: 0.5,
                            ),
                          ),
                          child: ListTile(
                            contentPadding:
                                const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                            leading: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: primary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(Icons.cut_rounded, color: primary, size: 20),
                            ),
                            title: Text(svc.name,
                                style: const TextStyle(fontWeight: FontWeight.w600)),
                            subtitle: Text(
                                '${svc.durationInMinutes} ${'common_minutes'.tr()}'),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  Money.format(svc.price),
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: primary,
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline_rounded,
                                      color: Colors.redAccent),
                                  onPressed: () => _deleteService(svc.id),
                                  tooltip: "barberSetup_delete".tr(),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: ElevatedButton(
            onPressed: _goToNextStep,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: Text("barberSetup_nextStep".tr()),
          ),
        ),
      ),
    );
  }
}
