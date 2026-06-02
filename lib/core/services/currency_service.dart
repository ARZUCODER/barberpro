import 'package:barberpro/core/services/money_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final currencyServiceProvider = Provider<CurrencyService>((ref) {
  return CurrencyService();
});

final exchangeRateProvider = FutureProvider<double>((ref) async {
  return ref.watch(currencyServiceProvider).getUsdToUzsRate();
});

class CurrencyService {
  final _dio = Dio();

  Future<double> getUsdToUzsRate() => _getRate('USD', 12600.0);

  Future<double> getRubToUzsRate() => _getRate('RUB', 135.0);

  Future<double> _getRate(String code, double fallback) async {
    try {
      final response =
          await _dio.get("https://cbu.uz/uz/arkhiv-kursov-valyut/json/$code/");
      if (response.statusCode == 200 &&
          response.data != null &&
          response.data.isNotEmpty) {
        final rateString = response.data[0]['Rate'] as String;
        return double.parse(rateString);
      }
      return fallback;
    } catch (e) {
      return fallback;
    }
  }

  /// Loads both rates and stores them in [Money] for synchronous formatting.
  Future<void> refreshRates() async {
    final results = await Future.wait([getUsdToUzsRate(), getRubToUzsRate()]);
    Money.usdRate = results[0];
    Money.rubRate = results[1];
  }
}
