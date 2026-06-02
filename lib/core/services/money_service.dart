// lib/core/services/money_service.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Currencies a user can display prices in. Prices are always *stored* in UZS;
/// USD / RUB are computed on the fly from the central-bank exchange rates.
enum AppCurrency { uzs, usd, rub }

extension AppCurrencyX on AppCurrency {
  String get code {
    switch (this) {
      case AppCurrency.uzs:
        return 'UZS';
      case AppCurrency.usd:
        return 'USD';
      case AppCurrency.rub:
        return 'RUB';
    }
  }

  String get symbol {
    switch (this) {
      case AppCurrency.uzs:
        return "so'm";
      case AppCurrency.usd:
        return '\$';
      case AppCurrency.rub:
        return '₽';
    }
  }
}

/// Global, synchronously-readable money formatter.
///
/// Many widgets format prices outside of a Riverpod scope, so the current
/// currency and exchange rates live here as static fields. They are kept in
/// sync by [CurrencyController]; widgets that need to *rebuild* on a change
/// should watch [currencyControllerProvider].
class Money {
  static AppCurrency currency = AppCurrency.uzs;

  /// How many UZS make up 1 unit of the foreign currency.
  static double usdRate = 12600;
  static double rubRate = 135;

  /// Formats an amount given in UZS into the currently selected currency.
  static String format(num uzsAmount) {
    switch (currency) {
      case AppCurrency.uzs:
        return '${_decimal(uzsAmount, 0)} ${AppCurrency.uzs.symbol}';
      case AppCurrency.usd:
        final v = usdRate > 0 ? uzsAmount / usdRate : 0;
        return '\$${_decimal(v, 2)}';
      case AppCurrency.rub:
        final v = rubRate > 0 ? uzsAmount / rubRate : 0;
        return '${_decimal(v, 0)} ${AppCurrency.rub.symbol}';
    }
  }

  static String _decimal(num value, int digits) {
    final f = NumberFormat.decimalPattern('uz_UZ')
      ..minimumFractionDigits = digits
      ..maximumFractionDigits = digits;
    return f.format(value);
  }

  /// Drop-in replacement for `NumberFormat.currency(...)`: exposes a `.format()`
  /// method so existing call sites only need the constructor swapped.
  static const MoneyFormatter fmt = MoneyFormatter();
}

class MoneyFormatter {
  const MoneyFormatter();
  String format(num uzsAmount) => Money.format(uzsAmount);
}

const _kCurrencyPrefKey = 'selected_currency';

final currencyControllerProvider =
    StateNotifierProvider<CurrencyController, AppCurrency>((ref) {
  return CurrencyController();
});

class CurrencyController extends StateNotifier<AppCurrency> {
  CurrencyController() : super(Money.currency) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_kCurrencyPrefKey);
    final cur = AppCurrency.values.firstWhere(
      (c) => c.name == saved,
      orElse: () => AppCurrency.uzs,
    );
    Money.currency = cur;
    state = cur;
  }

  Future<void> setCurrency(AppCurrency currency) async {
    Money.currency = currency;
    state = currency;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kCurrencyPrefKey, currency.name);
  }
}
