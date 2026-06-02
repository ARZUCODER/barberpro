import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class SubscriptionAgreementScreen extends StatelessWidget {
  final VoidCallback onAgree;

  const SubscriptionAgreementScreen({super.key, required this.onAgree});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("subAgreement_title".tr()),
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.workspace_premium_outlined,
                size: 80, color: Colors.amber),
            const SizedBox(height: 24),
            Text("subAgreement_welcome".tr(),
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center),
            const SizedBox(height: 16),
            Text(
              "subAgreement_body".tr(),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: onAgree,
              child: Text("subAgreement_button".tr()),
            ),
          ],
        ),
      ),
    );
  }
}