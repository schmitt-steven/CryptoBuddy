import 'package:coingecko_api/data/market.dart';
import 'package:crypto_buddy/controllers/coin_listing_controller.dart';
import 'package:crypto_buddy/utils/format_number.dart';
import 'package:crypto_buddy/utils/sorting_metrics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/settings.dart';

class CoinList extends StatelessWidget {
  final List<Market> coinData;
  final SortingMetric priceChangeInterval;
  final CoinListingController controller;
  final void Function(Market) onCoinTap;

  const CoinList(
      {super.key,
      required this.coinData,
      required this.priceChangeInterval,
      required this.onCoinTap,
      required this.controller});

  @override
  Widget build(BuildContext context) {
    List<Market> filteredCoins = controller.filterCoins(coinData);
    ThemeData theme = Theme.of(context);
    String currencyUnit = Provider.of<Settings>(context).currencyUnit;
    Color primary = theme.primaryColor;
    Color highlight = theme.highlightColor;

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 40), // room for CoinGecko chip
      itemCount: filteredCoins.length,
      itemBuilder: (BuildContext context, int index) {
        var coin = filteredCoins[index];
        double? priceChange;
        switch (priceChangeInterval) {
          case SortingMetric.hour:
            priceChange = coin.priceChangePercentage1hInCurrency;
            break;
          case SortingMetric.day:
            priceChange = coin.priceChangePercentage24hInCurrency;
            break;
          case SortingMetric.week:
            priceChange = coin.priceChangePercentage7dInCurrency;
            break;
          case SortingMetric.month:
            priceChange = coin.priceChangePercentage30dInCurrency;
            break;
          case SortingMetric.sixMonths:
            priceChange = coin.priceChangePercentage200dInCurrency;
            break;
          case SortingMetric.year:
            priceChange = coin.priceChangePercentage1yInCurrency;
            break;
          default:
            throw Exception(
                "Yikes, $priceChangeInterval is not a valid interval!");
        }

        return Stack(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
              child: InkWell(
                key: ValueKey(coin.id),
                hoverColor: highlight.withValues(alpha: .2),
                focusColor: highlight.withValues(alpha: .8),
                highlightColor: highlight.withValues(alpha: .5),
                borderRadius: BorderRadius.circular(20),
                enableFeedback: true,
                onTap: () {
                  onCoinTap(coin);
                },
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [
                      theme.highlightColor.withValues(alpha: .07),
                      Colors.transparent,
                    ], begin: Alignment.topLeft, end: Alignment.bottomRight),
                    color: theme.cardColor.withValues(alpha: .8),
                    border: Border.all(color: highlight.withValues(alpha: .42)),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
                  child: Row(
                    children: [
                      // Left Section with Image, Name and Symbol.
                      Expanded(
                        child: Row(
                          children: [
                            SizedBox(
                              width: 34,
                              height: 34,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(18.0),
                                child: Image.network(
                                  coin.image ??
                                      'https://purepng.com/public/uploads/large/purepng.com-gold-coingoldatomic-number-79chemical-elementgroup-11-elementaurumgold-dustprecious-metalgold-coins-1701528977728s2dcq.png',
                                  loadingBuilder: (BuildContext context,
                                      Widget child,
                                      ImageChunkEvent? loadingProgress) {
                                    if (loadingProgress == null) {
                                      return child;
                                    } else {
                                      return Center(
                                        child: CircularProgressIndicator(
                                          color: highlight,
                                        ),
                                      );
                                    }
                                  },
                                  // Fallback when offline or the logo can't load
                                  errorBuilder: (context, error, stackTrace) =>
                                      Icon(Icons.monetization_on,
                                          color: highlight, size: 34),
                                ),
                              ),
                            ),
                            const SizedBox(width: 13),
                            // Coin Name and Symbol
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    coin.name,
                                    maxLines: 2,
                                    softWrap: true,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                        color: primary,
                                        fontWeight: FontWeight.bold),
                                  ),
                                  Text(
                                    coin.symbol.toUpperCase(),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(color: primary),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),

                      // Right Section with Price and Price Change
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '$currencyUnit${Formatter.formatNumber(coin.currentPrice)}',
                            style: TextStyle(
                                color: primary, fontWeight: FontWeight.bold),
                          ),
                          Text(
                            '${priceChange != null && priceChange >= 0 ? "+" : ""}'
                            '${priceChange?.toStringAsFixed(2) ?? "0"} %',
                            style: TextStyle(
                              color: priceChange != null && priceChange > 0
                                  ? Colors.green
                                  : Colors.red,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
