import 'package:barberpro/core/services/money_service.dart';
import 'package:barberpro/core/providers/user_data_provider.dart';
import 'package:barberpro/core/services/currency_service.dart';
import 'package:barberpro/features/wallet/presentation/widgets/contact_admin_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:easy_localization/easy_localization.dart';

class MyWalletScreen extends ConsumerWidget {
  const MyWalletScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final barberAsync = ref.watch(barberUserProvider);
    final exchangeRateAsync = ref.watch(exchangeRateProvider);

    const proPriceUSD = 10.0;
    const goldPriceUSD = 100.0;

    return Scaffold(
      appBar: AppBar(title: Text("wallet_myAccount".tr())),
      body: barberAsync.when(
        data: (barber) {
          if (barber == null) return Center(child: Text("common_error".tr()));

          return exchangeRateAsync.when(
            data: (rate) {
              final locale = context.locale;
              const currencyFormat = Money.fmt;

              String proPriceDisplay;
              String goldPriceDisplay;

              if (locale.languageCode == 'uz') {
                proPriceDisplay =
                "${currencyFormat.format(proPriceUSD * rate)} / oyiga";
                goldPriceDisplay =
                "${currencyFormat.format(goldPriceUSD * rate)} / yiliga";
              } else if (locale.languageCode == 'ru') {
                proPriceDisplay =
                "${(proPriceUSD * rate / 150).round()} RUB / месяц";
                goldPriceDisplay =
                "${(goldPriceUSD * rate / 150).round()} RUB / год";
              } else {
                proPriceDisplay = "\$${proPriceUSD.toInt()} / month";
                goldPriceDisplay = "\$${goldPriceUSD.toInt()} / year";
              }

              return ListView(
                padding: const EdgeInsets.all(16.0),
                children: [
                  _BalanceCard(balance: barber.balance),
                  const SizedBox(height: 24),
                  Text("wallet_tariffs".tr(),
                      style: theme.textTheme.titleLarge),
                  const SizedBox(height: 8),
                  _TariffCard(
                    title: "wallet_tariffPro".tr(),
                    price: proPriceDisplay,
                    description: "wallet_tariffProDesc".tr(),
                    onPressed: () => showContactAdminDialog(context),
                  ),
                  _TariffCard(
                    title: "wallet_tariffGold".tr(),
                    price: goldPriceDisplay,
                    description: "wallet_tariffGoldDesc".tr(),
                    onPressed: () => showContactAdminDialog(context),
                    isGold: true,
                  ),
                ],
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, s) => Center(child: Text("common_error_currency".tr())),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text("common_error".tr())),
      ),
    );
  }
}

class _BalanceCard extends StatelessWidget {
  final int balance;
  const _BalanceCard({required this.balance});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final balanceInSum = balance;
    const currencyFormat = Money.fmt;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("wallet_yourBalance".tr(), style: theme.textTheme.bodyMedium),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(currencyFormat.format(balanceInSum),
                    style: theme.textTheme.headlineLarge),
                ElevatedButton(
                  onPressed: () => showContactAdminDialog(context),
                  child: Text("wallet_topUp".tr()),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TariffCard extends StatelessWidget {
  final String title;
  final String price;
  final String description;
  final VoidCallback onPressed;
  final bool isGold;

  const _TariffCard({
    required this.title,
    required this.price,
    required this.description,
    required this.onPressed,
    this.isGold = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(title,
                    style: theme.textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold)),
                if (isGold) ...[
                  const SizedBox(width: 8),
                  Icon(Icons.workspace_premium, color: theme.primaryColor)
                ]
              ],
            ),
            Text(description, style: theme.textTheme.bodySmall),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(price, style: theme.textTheme.titleMedium),
                ElevatedButton(
                  onPressed: onPressed,
                  child: Text("wallet_buy".tr()),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}