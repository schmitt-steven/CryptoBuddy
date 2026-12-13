import 'package:coingecko_api/coingecko_api.dart';
import 'package:coingecko_api/coingecko_result.dart';
import 'package:coingecko_api/data/exchange_rate.dart';
import 'package:coingecko_api/sections/exchange_rates_section.dart';
import 'package:crypto_buddy/main.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/settings.dart';

class CurrencyList extends StatefulWidget {
  const CurrencyList({super.key});

  @override
  State<CurrencyList> createState() => _CurrencyListState();
}

class _CurrencyListState extends State<CurrencyList> {
  late Map<String, ExchangeRate> exchangeRates;

  @override
  Future<void> didChangeDependencies() async {
    super.didChangeDependencies();
    var coinDataProvider = Provider.of<CoinDataProvider>(context);
    if (coinDataProvider.exchangeRates == null) {
      exchangeRates = await CoinGeckoApi()
          .exchangeRates
          .getBtcExchangeRates()
          .then((value) => value.data);
      coinDataProvider.exchangeRates = exchangeRates;
    } else {
      exchangeRates = coinDataProvider.exchangeRates!;
    }
  }

  void changeCurrency(String currency, String currencyUnit) {
    Settings settings = Provider.of<Settings>(context, listen: false);
    setState(() {
      settings.setCurrency(currency);
      settings.setCurrencyUnit(currencyUnit);
      Settings.saveSettings(settings);
    });
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    Settings settings = Provider.of<Settings>(context);
    String currentCurrency = settings.currency;
    List<ExchangeRate> currencies = exchangeRates.values.toList();

    return ListView.builder(
        itemCount: currencies.length,
        itemBuilder: (BuildContext context, int index) {
          String key = exchangeRates.keys.elementAt(index);
          ExchangeRate currency = exchangeRates[key]!;
          bool isSelected = currentCurrency == key;
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
            child: InkWell(
              onTap: () => changeCurrency(key, currency.unit),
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
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${currency.name} (${currency.unit})',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: theme.primaryColor),
                    ),
                    if (isSelected)
                      Icon(Icons.check, color: theme.highlightColor),
                  ],
                ),
              ),
            ),
          );
        });
  }
}
