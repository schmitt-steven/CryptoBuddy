import 'package:coingecko_api/coingecko_api.dart';
import 'package:coingecko_api/coingecko_result.dart';
import 'package:coingecko_api/data/enumerations.dart';
import 'package:coingecko_api/data/exchange_rate.dart';
import 'package:coingecko_api/data/market.dart';
import 'package:coingecko_api/data/market_chart_data.dart';

/* check https://pub.dev/packages/coingecko_api#usage for more info about the
 dart wrapper for the coingecko api
 All methods provided by the api wrapper are asynchronous and make use of Future
 */
class CoingeckoApiService {
  final CoinGeckoApi api = CoinGeckoApi();

  Future<List<Market>> getCoins(
      {String currency = "usd", int itemsPerPage = 250, int page = 1}) async {
    final CoinGeckoResult<List<Market>> coinList = await api.coins
        .listCoinMarkets(
            vsCurrency: currency,
            order: "gecko_desc",
            itemsPerPage: itemsPerPage,
            page: page,
            priceChangePercentageIntervals: [
          PriceChangeInterval.h1,
          PriceChangeInterval.h24,
          PriceChangeInterval.d7,
          PriceChangeInterval.d30,
          PriceChangeInterval.d200,
          PriceChangeInterval.y1
        ]);
    if (coinList.isError) {
      throw Exception('CoinGecko error ${coinList.errorCode}');
    }
    return coinList.data;
  }

  /// Exchange rates of all currencies supported by CoinGecko, relative to BTC
  /// (the value of 1 BTC in each currency), keyed by currency code.
  Future<Map<String, ExchangeRate>> getExchangeRates() async {
    final CoinGeckoResult<Map<String, ExchangeRate>> rates =
        await api.exchangeRates.getBtcExchangeRates();
    if (rates.isError) {
      throw Exception('CoinGecko error ${rates.errorCode}');
    }
    return rates.data;
  }

  Future<Map<String, List<MarketChartData>>> getLastYearToLastMonthData(
      {required String coinId, String currency = 'usd'}) async {
    try {
      CoinGeckoResult sparkLine = await api.coins
          .getCoinMarketChart(id: coinId, vsCurrency: currency, days: 365);
      DateTime now = DateTime.now();
      List<MarketChartData> lastYearData = sparkLine.data;
      List<MarketChartData> lastSixMonthsData = lastYearData
          .where((data) =>
              data.date.isAfter(now.subtract(const Duration(days: 181))))
          .toList();
      List<MarketChartData> lastMonthData = lastYearData
          .where((data) =>
              data.date.isAfter(now.subtract(const Duration(days: 31))))
          .toList();

      return {
        'lastYear': lastYearData,
        'lastSixMonths': lastSixMonthsData,
        'lastMonth': lastMonthData,
      };
    } catch (_) {
      return {'lastYear': [], 'lastSixMonths': [], 'lastMonth': []};
    }
  }

  Future<Map<String, List<MarketChartData>>> getLastWeekToLastDayData(
      {required String coinId, String currency = 'usd'}) async {
    try {
      CoinGeckoResult sparkLine = await api.coins
          .getCoinMarketChart(id: coinId, vsCurrency: currency, days: 7);
      DateTime now = DateTime.now();
      List<MarketChartData> lastWeekData = sparkLine.data;
      List<MarketChartData> lastDayData = lastWeekData
          .where((data) =>
              data.date.isAfter(now.subtract(const Duration(days: 1))))
          .toList();

      return {
        'lastWeek': lastWeekData,
        'lastDay': lastDayData,
      };
    } catch (_) {
      return {
        'lastWeek': [],
        'lastDay': [],
      };
    }
  }

  Future<Map<String, List<MarketChartData>>> getLastHourData(
      {required String coinId, String currency = 'usd'}) async {
    try {
      CoinGeckoResult sparkLine = await api.coins
          .getCoinMarketChart(id: coinId, vsCurrency: currency, days: 1);
      DateTime now = DateTime.now();
      List<MarketChartData> dayData = sparkLine.data;
      List<MarketChartData> lastHourData = dayData
          .where((data) =>
              data.date.isAfter(now.subtract(const Duration(hours: 1))))
          .toList();

      return {
        'lastHour': lastHourData,
      };
    } catch (_) {
      return {'lastHour': []};
    }
  }
}
