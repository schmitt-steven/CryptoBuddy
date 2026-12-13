import 'package:coingecko_api/data/market.dart';
import 'package:crypto_buddy/main.dart';
import 'package:crypto_buddy/models/crypto_asset.dart';
import 'package:crypto_buddy/models/portfolio.dart';
import 'package:crypto_buddy/models/settings.dart';
import 'package:crypto_buddy/utils/coingecko_api.dart';
import 'package:crypto_buddy/views/coin_listing_page.dart';
import 'package:crypto_buddy/views/currency_setting_page.dart';
import 'package:crypto_buddy/views/manage_holdings_page.dart';
import 'package:crypto_buddy/views/portfolio_page.dart';
import 'package:crypto_buddy/views/settings_page.dart';
import 'package:crypto_buddy/widgets/custom_input_field.dart';
import 'package:crypto_buddy/widgets/popup_message.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import 'package:line_icons/line_icons.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'mock_api_service.dart';

void main() {
  SharedPreferences.setMockInitialValues({});
  testWidgets('Start app and switch pages', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<Settings>(
              create: (_) => Settings(
                  isDarkModeOn: false, accentColor: 'Blue', currency: 'usd')),
          ChangeNotifierProvider<CoinDataProvider>(
              create: (_) => CoinDataProvider()),
          ChangeNotifierProvider<Portfolio>(
              create: (_) => Portfolio(assets: [])),
          Provider<CoingeckoApiService>(create: (_) => MockApi()),
        ],
        child: const CryptoBuddy(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1000));
    await tester.pump(const Duration(milliseconds: 1000));

    expect(find.byType(CoinListingPage), findsOneWidget);
    // Coin rows are keyed by coin id; 'stellar' only exists in the mock data
    expect(find.byKey(const ValueKey('stellar')), findsOneWidget);
    final Finder portfolioIconFinder = find.byWidgetPredicate(
      (Widget widget) => widget is GButton && widget.text == 'Portfolio',
    );
    await tester.tap(portfolioIconFinder);
    await tester.pump(const Duration(milliseconds: 1000));
    await tester.pump(const Duration(milliseconds: 1000));

    expect(find.byType(PortfolioPage), findsOneWidget);

    final Finder settingsIconFinder = find.byWidgetPredicate(
      (Widget widget) => widget is GButton && widget.text == 'Settings',
    );
    await tester.tap(settingsIconFinder);
    await tester.pump(const Duration(milliseconds: 1000));
    await tester.pump(const Duration(milliseconds: 1000));

    expect(find.byType(SettingsPage), findsOneWidget);

    // Navigate back to CoinListingPage
    final Finder marketIconFinder = find.byWidgetPredicate(
      (Widget widget) => widget is GButton && widget.text == 'Market',
    );
    await tester.tap(marketIconFinder);
    await tester.pump(const Duration(milliseconds: 1000));
    await tester.pump(const Duration(milliseconds: 1000));

    expect(find.byType(CoinListingPage), findsOneWidget);

    final Finder searchFieldFinder = find.byType(TextField);
    await tester.enterText(searchFieldFinder, 'Bitcoin');
    await tester.pump(const Duration(milliseconds: 1000));
    expect(find.byKey(const ValueKey('bitcoin')), findsOneWidget);
    expect(find.byKey(const ValueKey('ethereum')), findsNothing);
    expect(find.byKey(const ValueKey('stellar')), findsNothing);

    await tester.enterText(searchFieldFinder, '');
    await tester.pump(const Duration(milliseconds: 1000));
    await tester.pump(const Duration(milliseconds: 1000));
    await tester.enterText(searchFieldFinder, 'Ethereum');
    await tester.pump(const Duration(milliseconds: 1000));
    await tester.pump(const Duration(milliseconds: 1000));
    expect(find.byKey(const ValueKey('ethereum')), findsOneWidget);
    expect(find.byKey(const ValueKey('bitcoin')), findsNothing);
  });
  // custom input field
  // manage holdings page

  SharedPreferences.setMockInitialValues({});

  CryptoAsset testAsset = CryptoAsset(
    coin: Market.fromJson({
      'id': 'bitcoin',
      'symbol': 'btc',
      'name': 'Bitcoin',
      'current_price': 40000.0,
    }),
    quantity: 1.0,
  );

  // Separate portfolios per test
  final Portfolio holdingsPortfolio = Portfolio(assets: [testAsset]);

  testWidgets('Test ManageHoldingsPage', (WidgetTester tester) async {
    final coinDataProvider = CoinDataProvider()..coinData = [testAsset.coin];
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<Portfolio>(create: (_) => holdingsPortfolio),
          ChangeNotifierProvider<Settings>(create: (_) => Settings()),
          ChangeNotifierProvider<CoinDataProvider>.value(
              value: coinDataProvider),
        ],
        child: MaterialApp(
          home: ManageHoldingsPage(
            asset: testAsset,
            portfolio: holdingsPortfolio,
          ),
        ),
      ),
    );
    expect(find.text('Manage Your BTC Holdings'), findsOneWidget);

    // Submitting without an amount shows an error and changes nothing
    await tester.tap(find.text('Add to Portfolio'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter a number first!'), findsOneWidget);
    expect(holdingsPortfolio.getAsset(testAsset.coin)?.quantity, equals(1.0));
    await tester.tap(find.text('OK Buddy'));
    await tester.pumpAndSettle();

    // Add 5000 worth of BTC at a price of 40000 -> 0.125 BTC
    for (final digit in ['5', '0', '0', '0']) {
      await tester.tap(find.text(digit));
    }
    await tester.pump();
    await tester.tap(find.text('Add to Portfolio'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Added'), findsOneWidget);
    expect(find.textContaining('worth \$5,000.00'), findsOneWidget);
    expect(holdingsPortfolio.getAsset(testAsset.coin)?.quantity, equals(1.125));
  });

  final testCoin = Market.fromJson({
    'id': 'bitcoin',
    'symbol': 'btc',
    'name': 'Bitcoin',
    'current_price': 40000.0,
  });
  final Portfolio inputFieldPortfolio = Portfolio(assets: [], investment: 0);
  String input = '';

  testWidgets('Test CustomInputField', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<Portfolio>.value(value: inputFieldPortfolio),
          ChangeNotifierProvider<Settings>(create: (_) => Settings()),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: CustomInputField(
              onValueChange: (value) {
                input = value;
              },
              isAdding: true,
              maxDollarAmount: 50000,
              coin: testCoin,
            ),
          ),
        ),
      ),
    );

    for (var i = 1; i <= 9; i++) {
      expect(find.text('$i'), findsOneWidget);
    }
    expect(find.text('.'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
    expect(find.byIcon(LineIcons.backspace), findsOneWidget);

    await tester.tap(find.text('1'));
    await tester.tap(find.text('2'));
    await tester.tap(find.text('3'));
    await tester.pumpAndSettle();
    expect(input, '123');
    await tester.tap(find.text('0'));
    await tester.tap(find.text('0'));
    await tester.tap(find.text('0'));
    await tester.pumpAndSettle();
    expect(find.byType(PopupMessage), findsOneWidget);
    await tester.tap(find.text('OK Buddy'));
    await tester.pumpAndSettle();

    for (var i = 0; i <= 6; i++) {
      await tester.tap(find.byIcon(LineIcons.backspace));
    }
    await tester.pumpAndSettle();
    expect(input, '');
    await tester.tap(find.text('1'));
    await tester.pumpAndSettle();
    expect(input, '1');
  });

  testWidgets(
      'Currency change is applied when leaving the page: re-fetches coins '
      'and converts the portfolio', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(
        {'investment': 1000.0, 'sales': 200.0});
    final api = MockApi();
    final settings = Settings(currency: 'usd', currencyUnit: '\$');
    final portfolio = Portfolio(assets: [], investment: 1000, sales: 200);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<Settings>.value(value: settings),
          ChangeNotifierProvider<CoinDataProvider>(
              create: (_) => CoinDataProvider()),
          ChangeNotifierProvider<Portfolio>.value(value: portfolio),
          Provider<CoingeckoApiService>.value(value: api),
        ],
        child: const CryptoBuddy(),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(api.requestedCurrencies, ['usd']);

    await tester.tap(find.byWidgetPredicate(
      (Widget widget) => widget is GButton && widget.text == 'Settings',
    ));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Currency'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));

    // Only regular currencies, pinned ones (USD before EUR) first
    expect(find.byType(SetCurrency), findsOneWidget);
    expect(find.text('Euro (€)'), findsOneWidget);
    expect(find.text('US Dollar (\$)'), findsOneWidget);
    expect(find.text('Bitcoin (BTC)'), findsNothing);
    expect(find.text('Gold (XAU)'), findsNothing);
    expect(tester.getTopLeft(find.text('US Dollar (\$)')).dy,
        lessThan(tester.getTopLeft(find.text('Euro (€)')).dy));

    // Selecting only marks the currency, nothing applies yet
    await tester.tap(find.text('Euro (€)'));
    await tester.pump(const Duration(seconds: 1));
    expect(
        find.descendant(
            of: find.byKey(const ValueKey('currency_eur')),
            matching: find.byIcon(Icons.check)),
        findsOneWidget);
    await tester.tap(find.text('US Dollar (\$)'));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Euro (€)'));
    await tester.pump(const Duration(seconds: 1));
    expect(settings.currency, 'usd');
    expect(portfolio.investment, 1000);
    expect(api.requestedCurrencies, ['usd']);

    // Leaving the page applies the last choice
    await tester.pageBack();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));

    expect(settings.currency, 'eur');
    expect(settings.currencyUnit, '€');
    // 1 BTC = 50000 USD = 45000 EUR, so USD to EUR is factor of 0.9
    expect(portfolio.investment, closeTo(900, 1e-9));
    expect(portfolio.sales, closeTo(180, 1e-9));
    // The coin listing page fetched the coins again, but now in EUR
    expect(api.requestedCurrencies, ['usd', 'eur']);
  });
}
