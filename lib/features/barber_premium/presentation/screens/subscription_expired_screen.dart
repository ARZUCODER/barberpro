import 'package:barberpro/features/wallet/presentation/widgets/contact_admin_dialog.dart';
import 'package:barberpro/features/authentication/data/repositories/auth_repository.dart';
import 'package:barberpro/features/authentication/presentation/screens/auth_wrapper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:easy_localization/easy_localization.dart';

class SubscriptionExpiredScreen extends ConsumerWidget {
  const SubscriptionExpiredScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.lock_clock_outlined, size: 80, color: Colors.red),
              const SizedBox(height: 24),
              Text(
                "Obuna muddati tugadi",
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                "Bepul sinov muddati yakunlandi. Ilovadan to'liq foydalanishni davom ettirish uchun obunani uzaytirishingiz kerak.",
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => showContactAdminDialog(context),
                  icon: const Icon(Icons.payment),
                  label: const Text("Admin bilan bog'lanish (To'lov)"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () async {
                  // Tizimdan chiqish va AuthWrapper ga qaytish
                  await ref.read(authRepositoryProvider).signOut();
                  // Riverpod provayderlarini yangilash
                  ref.invalidate(authStateChangesProvider);
                },
                child: Text("common_cancel".tr()), // Yoki "Tizimdan chiqish"
              ),
            ],
          ),
        ),
      ),
    );
  }
}