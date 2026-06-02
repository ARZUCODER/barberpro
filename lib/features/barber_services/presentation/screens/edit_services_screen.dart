import 'package:barberpro/core/services/money_service.dart';
import 'package:barberpro/features/barber_services/presentation/providers/barber_services_provider.dart';
import 'package:barberpro/features/barber_services/presentation/widgets/add_service_sheet.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class EditServicesScreen extends ConsumerWidget {
  const EditServicesScreen({super.key});

  void _showAddServiceDialog(BuildContext context, WidgetRef ref) {
    showAddServiceSheet(
      context,
      onAdd: (name, price, duration) {
        ref.read(barberServicesProvider.notifier).addService(name, price, duration);
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final servicesAsync = ref.watch(barberServicesProvider);

    return Scaffold(
      appBar: AppBar(title: Text("barberProfile_edit_services".tr())),
      body: servicesAsync.when(
        data: (services) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: OutlinedButton.icon(
                onPressed: () => _showAddServiceDialog(context, ref),
                icon: const Icon(Icons.add),
                label: Text("barberSetup_addService".tr()),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                ),
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: services.isEmpty
                  ? Center(child: Text("barberSetup_noServicesAdded".tr()))
                  : ListView.builder(
                itemCount: services.length,
                itemBuilder: (context, index) {
                  final service = services[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 4),
                    child: ListTile(
                      title: Text(service.name),
                      subtitle: Text(
                          "${service.durationInMinutes} ${'common_minutes'.tr()}"),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            Money.format(service.price),
                            style: const TextStyle(
                                fontWeight: FontWeight.bold),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline,
                                color: Colors.red),
                            onPressed: () => ref
                                .read(barberServicesProvider.notifier)
                                .deleteService(service.id),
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
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text("common_error".tr())),
      ),
    );
  }
}