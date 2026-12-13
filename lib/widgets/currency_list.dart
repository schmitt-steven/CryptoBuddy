import 'package:coingecko_api/data/exchange_rate.dart';
import 'package:crypto_buddy/main.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../utils/coingecko_api.dart';

/// Lists the available currencies. Tapping one only reports it through
/// [onSelected]; applying it is up to the parent.
class CurrencyList extends StatefulWidget {
  final String selectedCurrency;
  final void Function(String currency, Map<String, ExchangeRate> exchangeRates)
      onSelected;

  const CurrencyList(
      {super.key, required this.selectedCurrency, required this.onSelected});

  @override
  State<CurrencyList> createState() => _CurrencyListState();
}

class _CurrencyListState extends State<CurrencyList> {
  late Future<Map<String, ExchangeRate>> exchangeRatesFuture;

  @override
  void initState() {
    super.initState();
    exchangeRatesFuture = loadExchangeRates();
  }

  /// Loads the exchange rates once and caches them in the [CoinDataProvider].
  Future<Map<String, ExchangeRate>> loadExchangeRates() async {
    var coinDataProvider =
        Provider.of<CoinDataProvider>(context, listen: false);
    if (coinDataProvider.exchangeRates != null) {
      return coinDataProvider.exchangeRates!;
    }
    final rates = await Provider.of<CoingeckoApiService>(context, listen: false)
        .getExchangeRates();
    coinDataProvider.exchangeRates = rates;
    return rates;
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    String currentCurrency = widget.selectedCurrency;

    return FutureBuilder<Map<String, ExchangeRate>>(
      future: exchangeRatesFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError || !snapshot.hasData) {
          return Center(
            child: Text(
              'Could not load currencies.\nPlease try again later.',
              textAlign: TextAlign.center,
              style: TextStyle(color: theme.primaryColor),
            ),
          );
        }
        final exchangeRates = snapshot.data!;
        // Only offer regular currencies: the most common ones first (in
        // this order), then the rest sorted by name
        const pinned = [
          'usd', 'eur', 'jpy', 'gbp', 'cny', //
          'aud', 'cad', 'chf', 'hkd', 'sgd',
        ];
        int rank(String key) =>
            pinned.contains(key) ? pinned.indexOf(key) : pinned.length;
        final List<String> keys = exchangeRates.keys
            .where((key) => exchangeRates[key]!.type == 'fiat')
            .toList()
          ..sort((a, b) => rank(a) != rank(b)
              ? rank(a) - rank(b)
              : exchangeRates[a]!.name.compareTo(exchangeRates[b]!.name));
        return buildList(theme, currentCurrency, keys, exchangeRates);
      },
    );
  }

  Widget buildList(ThemeData theme, String currentCurrency, List<String> keys,
      Map<String, ExchangeRate> exchangeRates) {
    return ListView.builder(
        itemCount: keys.length,
        itemBuilder: (BuildContext context, int index) {
          String key = keys[index];
          ExchangeRate currency = exchangeRates[key]!;
          bool isSelected = currentCurrency == key;
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
            child: InkWell(
              onTap: () => widget.onSelected(key, exchangeRates),
              key: ValueKey('currency_$key'),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  border: Border.all(
                      color: theme.highlightColor.withValues(alpha: .42)),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    // Expanded so long names wrap instead of overflowing
                    Expanded(
                      child: Text(
                        '${currency.name} (${currency.unit})',
                        maxLines: 2,
                        softWrap: true,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: theme.primaryColor),
                      ),
                    ),
                    if (isSelected) ...[
                      const SizedBox(width: 12),
                      Icon(Icons.check, color: theme.highlightColor),
                    ],
                  ],
                ),
              ),
            ),
          );
        });
  }
}
