import 'package:crypto_buddy/controllers/coin_listing_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import 'mock_api_service.dart';

void main() {
  late CoinListingController controller;
  late MockApi mockApiService;

  setUp(() {
    mockApiService = MockApi();
    controller = CoinListingController(apiService: mockApiService);
  });

  // Data provided by the API only updates every 60 seconds, hence useless
  // API calls are prohibited
  group('Tests for reloadData():', () {
    test('Reload data if > 60 seconds have passed', () async {
      controller.lastRefreshTime =
          DateTime.now().subtract(const Duration(seconds: 61));

      expect(await controller.reloadData(), isTrue);
    });

    test('Do not reload data if < 60 seconds have passed', () async {
      controller.lastRefreshTime =
          DateTime.now().subtract(const Duration(seconds: 1));

      expect(await controller.reloadData(), isFalse);
    });
    test('Only reload once in case of multiple function calls ', () async {
      controller.lastRefreshTime =
          DateTime.now().subtract(const Duration(seconds: 61));
      expect(await controller.reloadData(), isTrue);
      expect(await controller.reloadData(), isFalse);
      expect(await controller.reloadData(), isFalse);
    });
  });

  group('Tests for the selected currency:', () {
    test('Coins are fetched in the given currency', () {
      final api = MockApi();
      CoinListingController(apiService: api, currency: 'eur');
      expect(api.requestedCurrencies, ['eur']);
    });

    test('Reloading keeps the selected currency', () async {
      final api = MockApi();
      final controller =
          CoinListingController(apiService: api, currency: 'eur');
      controller.lastRefreshTime =
          DateTime.now().subtract(const Duration(seconds: 61));
      expect(await controller.reloadData(), isTrue);
      expect(api.requestedCurrencies, ['eur', 'eur']);
    });

    test('Changing the currency fetches right away, despite the 60s limit',
        () async {
      controller.changeCurrency('eur');
      expect(controller.currency, 'eur');
      expect(mockApiService.requestedCurrencies, ['usd', 'eur']);
      // The change counts as a refresh
      expect(await controller.reloadData(), isFalse);
    });
  });
}
