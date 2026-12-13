import 'package:coingecko_api/data/exchange_rate.dart';
import 'package:coingecko_api/data/market.dart';
import 'package:crypto_buddy/utils/coingecko_api.dart';
import 'package:mockito/mockito.dart';

class MockApi extends Mock implements CoingeckoApiService {
  static List<Market> mockData = [
    Market.fromJson({
      'id': 'stellar',
      'symbol': 'xlm',
      'name': 'Stellar',
      'current_price': 1500.0,
      'market_cap': 7.0
    }),
    Market.fromJson({
      'id': 'cardano',
      'symbol': 'ada',
      'name': 'Cardano',
      'current_price': 1000.0,
      'market_cap': 6.0
    }),
    Market.fromJson({
      'id': 'bitcoin',
      'symbol': 'btc',
      'name': 'Bitcoin',
      'current_price': 30000.0,
      'market_cap': 5.0
    }),
    Market.fromJson({
      'id': 'ethereum',
      'symbol': 'eth',
      'name': 'Ethereum',
      'current_price': 2000.0,
      'market_cap': 4.0
    }),
    Market.fromJson({
      'id': 'dogecoin',
      'symbol': 'doge',
      'name': 'Dogecoin',
      'current_price': 100.2,
      'market_cap': 1.1
    }),
    Market.fromJson({
      'id': 'litecoin',
      'symbol': 'ltc',
      'name': 'Litecoin',
      'market_cap': 3.0,
      'current_price': 500.0,
    }),
    Market.fromJson({
      'id': 'ripple',
      'symbol': 'xrp',
      'name': 'Ripple',
      'market_cap': 1.0,
      'current_price': 13.0
    }),
  ];

  static Map<String, ExchangeRate> mockExchangeRates = {
    'btc': ExchangeRate.fromJson(
        {'name': 'Bitcoin', 'unit': 'BTC', 'value': 1.0, 'type': 'crypto'}),
    'usd': ExchangeRate.fromJson(
        {'name': 'US Dollar', 'unit': '\$', 'value': 50000.0, 'type': 'fiat'}),
    'eur': ExchangeRate.fromJson(
        {'name': 'Euro', 'unit': '€', 'value': 45000.0, 'type': 'fiat'}),
    'xau': ExchangeRate.fromJson(
        {'name': 'Gold', 'unit': 'XAU', 'value': 20.0, 'type': 'commodity'}),
  };

  /// Currencies passed to getCoins(), in call order
  final List<String> requestedCurrencies = [];

  @override
  Future<List<Market>> getCoins(
      {currency = "usd", itemsPerPage = 250, page = 1}) async {
    requestedCurrencies.add(currency);
    return mockData;
  }

  @override
  Future<Map<String, ExchangeRate>> getExchangeRates() async {
    return mockExchangeRates;
  }
}
