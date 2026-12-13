import 'package:coingecko_api/data/exchange_rate.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/portfolio.dart';
import '../models/settings.dart';
import '../widgets/currency_list.dart';
import '../widgets/gradient_app_bar.dart';

// Lets the user pick a currency. The choice is only applied once the user
// leaves the page
class SetCurrency extends StatefulWidget {
  const SetCurrency({super.key});

  @override
  State<SetCurrency> createState() => _SetCurrencyState();
}

class _SetCurrencyState extends State<SetCurrency> {
  late final Settings settings;
  late final Portfolio portfolio;
  late String selectedCurrency;
  Map<String, ExchangeRate>? exchangeRates;

  @override
  void initState() {
    super.initState();
    settings = Provider.of<Settings>(context, listen: false);
    portfolio = Provider.of<Portfolio>(context, listen: false);
    selectedCurrency = settings.currency;
  }

  void selectCurrency(String currency, Map<String, ExchangeRate> rates) {
    setState(() {
      selectedCurrency = currency;
      exchangeRates = rates;
    });
  }

  Future<void> applySelection() async {
    final rates = exchangeRates;
    final String oldCurrency = settings.currency;
    if (rates == null || selectedCurrency == oldCurrency) return;
    // Rates are the value of 1 BTC in each currency, so their ratio converts
    // amounts from the old to the new currency
    final double? oldRate = rates[oldCurrency]?.value;
    final double? newRate = rates[selectedCurrency]?.value;
    if (oldRate != null && oldRate != 0 && newRate != null) {
      await portfolio.convertCurrency(newRate / oldRate);
    }
    settings.setCurrency(selectedCurrency);
    settings.setCurrencyUnit(rates[selectedCurrency]!.unit);
    Settings.saveSettings(settings);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) applySelection();
      },
      child: Scaffold(
        appBar: const PreferredSize(
          preferredSize: Size.fromHeight(kToolbarHeight),
          child: GradientAppBar(
            header: 'Select Currency',
          ),
        ),
        body: CurrencyList(
          selectedCurrency: selectedCurrency,
          onSelected: selectCurrency,
        ),
      ),
    );
  }
}
