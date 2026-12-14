import 'dart:async';

import 'package:coingecko_api/data/market.dart';
import 'package:crypto_buddy/utils/sorting_metrics.dart';
import 'package:material_ui/material_ui.dart';

import '../utils/coingecko_api.dart';
import '../utils/favorites.dart';

class CoinListingController {
  final CoingeckoApiService apiService;
  late Future<List<Market>> coinData;
  late DateTime lastRefreshTime;
  late int refreshWaitTime; // in seconds
  SortingMetric priceChangeInterval = SortingMetric.day;
  String? lastClickedSortingButton;
  String searchQuery = '';
  bool isMarketCapAscending = false;
  bool isPriceChangeAscending = false;
  bool lastPriceChangeSortOrder = false;
  bool isPriceAscending = false;
  bool isSortingBarVisible = false;
  Color refreshButtonColor = Colors.grey.shade800;
  bool isLoaded = false;
  Future<List<Market>>? _favoredCoins;
  bool showFavoredCoins = false;
  String currency;

  CoinListingController({required this.apiService, this.currency = 'usd'}) {
    coinData = apiService.getCoins(currency: currency);
    lastRefreshTime = DateTime.now();
    refreshWaitTime = 60;
  }

  void changeCurrency(String newCurrency) {
    currency = newCurrency;
    coinData = apiService.getCoins(currency: currency);
    invalidateFavoredCoins();
    lastRefreshTime = DateTime.now();
    lastClickedSortingButton = null;
  }

  Future<bool> reloadData() async {
    final timeOfRefresh = DateTime.now();
    final int timeDifference =
        timeOfRefresh.difference(lastRefreshTime).inSeconds;

    if (timeDifference > 60) {
      coinData = apiService.getCoins(currency: currency);
      invalidateFavoredCoins();
      lastRefreshTime = timeOfRefresh;
      return true;
    } else {
      refreshWaitTime = 60 - timeDifference;
      return false;
    }
  }

  List<Market> filterCoins(List<Market> coins) {
    return searchQuery == ''
        ? coins
        : coins
            .where((element) => element.name
                .toLowerCase()
                .startsWith(searchQuery.toLowerCase().trim()))
            .toList();
  }

  Future<List<Market>> get favoredCoins =>
      _favoredCoins ??= _loadFavoredCoins();

  Future<List<Market>> _loadFavoredCoins() async {
    List<String> favoredIds = await FavoritesService.getFavorites();
    return coinData.then((value) =>
        value.where((coin) => favoredIds.contains(coin.id)).toList());
  }

  void invalidateFavoredCoins() => this._favoredCoins = null;

  void sortCoins(List<Market> coinData, SortingMetric metric, bool ascending) {
    coinData.sort((a, b) {
      num? compareA;
      num? compareB;
      switch (metric) {
        case SortingMetric.marketCap:
          compareA = a.marketCap;
          compareB = b.marketCap;
          break;
        case SortingMetric.price:
          compareA = a.currentPrice;
          compareB = b.currentPrice;
          break;
        case SortingMetric.hour:
          compareA = a.priceChangePercentage1hInCurrency;
          compareB = b.priceChangePercentage1hInCurrency;
          break;
        case SortingMetric.day:
          compareA = a.priceChangePercentage24hInCurrency;
          compareB = b.priceChangePercentage24hInCurrency;
          break;
        case SortingMetric.week:
          compareA = a.priceChangePercentage7dInCurrency;
          compareB = b.priceChangePercentage7dInCurrency;
          break;
        case SortingMetric.month:
          compareA = a.priceChangePercentage30dInCurrency;
          compareB = b.priceChangePercentage30dInCurrency;
          break;
        case SortingMetric.sixMonths:
          compareA = a.priceChangePercentage200dInCurrency;
          compareB = b.priceChangePercentage200dInCurrency;
          break;
        case SortingMetric.year:
          compareA = a.priceChangePercentage1yInCurrency;
          compareB = b.priceChangePercentage1yInCurrency;
          break;
      }

      if (compareA == null || compareB == null) {
        compareA ??= 0;
        compareB ??= 0;
      }
      return ascending
          ? compareA.compareTo(compareB)
          : compareB.compareTo(compareA);
    });
  }

  Future<void> sortAndChangeOrder(SortingMetric metric) async {
    await coinData.then((dynamic data) {
      List<Market> coinData = data as List<Market>;
      if (metric == SortingMetric.marketCap) {
        sortCoins(coinData, metric, isMarketCapAscending);
        isMarketCapAscending = !isMarketCapAscending;
      } else if (metric == SortingMetric.price) {
        sortCoins(coinData, metric, isPriceAscending);
        isPriceAscending = !isPriceAscending;
      } else {
        sortCoins(coinData, metric, isPriceChangeAscending);
        isPriceChangeAscending = !isPriceChangeAscending;
      }
    });
  }

  Future<void> sortWithCurrentOrder(SortingMetric metric) async {
    coinData.then((dynamic data) {
      List<Market> coinData = data as List<Market>;
      sortCoins(coinData, metric, lastPriceChangeSortOrder);
    });
  }
}
