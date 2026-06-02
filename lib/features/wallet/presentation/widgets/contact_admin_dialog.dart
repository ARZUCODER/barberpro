import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

void showContactAdminDialog(BuildContext context) {
  const adminTelegramUsername = "barber_pro_admin";
  const adminPhoneNumber = "+998901234567";
  final theme = Theme.of(context);

  showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Center(child: Text("wallet_contact_title".tr())),
        content: Text(
          "wallet_contact_body".tr(),
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actionsPadding: const EdgeInsets.only(bottom: 24, left: 24, right: 24),
        actions: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ElevatedButton.icon(
                icon: const Icon(Icons.send_rounded),
                onPressed: () async {
                  final url = Uri.parse("https://t.me/$adminTelegramUsername");
                  if (await canLaunchUrl(url)) {
                    await launchUrl(url, mode: LaunchMode.externalApplication);
                  }
                },
                label: Text("wallet_contact_telegram".tr()),
                style: ButtonStyle(
                  foregroundColor: MaterialStateProperty.all(Colors.white),
                  backgroundColor: MaterialStateProperty.all(Colors.blue),
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                icon: const Icon(Icons.call),
                onPressed: () async {
                  final url = Uri.parse("tel:$adminPhoneNumber");
                  if (await canLaunchUrl(url)) {
                    await launchUrl(url);
                  }
                },
                label: Text("wallet_contact_call".tr()),
                style: ButtonStyle(
                  backgroundColor: MaterialStateProperty.all(theme.primaryColor),
                  foregroundColor: MaterialStateProperty.all(Colors.black),
                ),
              ),
            ],
          )
        ],
      );
    },
  );
}