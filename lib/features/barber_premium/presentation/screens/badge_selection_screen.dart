import 'package:barberpro/core/providers/user_data_provider.dart';
import 'package:barberpro/core/services/firestore_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:easy_localization/easy_localization.dart';

class BadgeSelectionScreen extends ConsumerWidget {
  const BadgeSelectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final barberId = ref.watch(barberUserProvider).value?.uid;

    final badges = {
      'Verified': Icons.verified,
      'Premium': Icons.workspace_premium,
      'VIP': Icons.diamond_outlined,
      'Top Rated': Icons.military_tech,
    };

    return Scaffold(
      appBar: AppBar(title: Text("badge_title".tr())),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 1.2,
        ),
        itemCount: badges.length,
        itemBuilder: (context, index) {
          final title = badges.keys.elementAt(index);
          final icon = badges.values.elementAt(index);
          return Card(
            child: InkWell(
              onTap: () async {
                if (barberId != null) {
                  try {
                    await ref
                        .read(firestoreServiceProvider)
                        .updateUser(barberId, {'selectedBadge': title});
                    ref.invalidate(barberUserProvider);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text("common_success".tr())));
                      Navigator.of(context).pop();
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text("common_error".tr())));
                    }
                  }
                }
              },
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 48, color: Theme.of(context).primaryColor),
                  const SizedBox(height: 16),
                  Text(title, style: Theme.of(context).textTheme.titleMedium),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}