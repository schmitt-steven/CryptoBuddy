import 'package:coingecko_api/data/market.dart';
import 'package:crypto_buddy/controllers/coin_listing_controller.dart';
import 'package:crypto_buddy/utils/sorting_metrics.dart';
import 'package:flutter_test/flutter_test.dart';

import 'mock_api_service.dart';

void main() {
  late CoinListingController controller;
  late MockApi mockApiService;
  late List<Market> mockData;

  // Using a copy so sorting/adding doesnt change shared MockApi.mockData
  setUp(() {
    mockApiService = MockApi();
    controller = CoinListingController(apiService: mockApiService);
    mockData = List.of(MockApi.mockData);
  });

  // Checks that every coin is ordered correctly and
  // sorting didnt add or remove coins
  void expectSorted(
      List<Market> coins, num? Function(Market) value, bool ascending) {
    expect(coins, unorderedEquals(MockApi.mockData));
    for (var i = 0; i < coins.length - 1; i++) {
      final current = value(coins[i])!;
      final next = value(coins[i + 1])!;
      expect(current,
          ascending ? lessThanOrEqualTo(next) : greaterThanOrEqualTo(next),
          reason: '${coins[i].id} vs ${coins[i + 1].id}');
    }
  }

  group('Tests for sortCoins():', () {
    test('Sort by price ascending', () {
      controller.sortCoins(mockData, SortingMetric.price, true);
      expectSorted(mockData, (coin) => coin.currentPrice, true);
    });

    test('Sort by price descending', () {
      controller.sortCoins(mockData, SortingMetric.price, false);
      expectSorted(mockData, (coin) => coin.currentPrice, false);
    });

    test('Sort by market cap descending', () {
      controller.sortCoins(mockData, SortingMetric.marketCap, false);
      expectSorted(mockData, (coin) => coin.marketCap, false);
    });

    test('Sort by price with incomplete data (ascending)', () {
      mockData.add(
          Market.fromJson({'id': 'incompleteCoin', 'current_price': null}));
      controller.sortCoins(mockData, SortingMetric.price, true);
      expect(mockData.first.currentPrice, isNull);
      // null value is treated as 0.0
      expect(mockData.first.id, equals('incompleteCoin'));
    });
  });
}
