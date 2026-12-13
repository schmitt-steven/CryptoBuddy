import 'package:coingecko_api/data/market.dart';
import 'package:crypto_buddy/models/crypto_asset.dart';
import 'package:crypto_buddy/models/portfolio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});
  late Portfolio portfolio;
  late CryptoAsset asset1;
  late CryptoAsset asset2;

  CryptoAsset bitcoin({double quantity = 1}) => CryptoAsset(
        coin: Market.fromJson({
          'id': 'bitcoin',
          'symbol': 'btc',
          'name': 'Bitcoin',
          'current_price': 50000.0,
        }),
        quantity: quantity,
      );

  CryptoAsset ethereum({double quantity = 1}) => CryptoAsset(
        coin: Market.fromJson({
          'id': 'ethereum',
          'symbol': 'eth',
          'name': 'Ethereum',
          'current_price': 4000.0,
        }),
        quantity: quantity,
      );

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    asset1 = bitcoin();
    asset2 = ethereum();

    portfolio = Portfolio(assets: [], investment: 0, sales: 0);
  });

  group('Tests for portfolio:', () {
    test('Buying a new asset adds it to portfolio', () {
      portfolio.buyAsset(asset1);
      expect(portfolio.assets.contains(asset1), isTrue);
      expect(portfolio.assets.length, equals(1));
      expect(portfolio.investment, equals(50000));
    });

    test('Buying existing asset increases its quantity', () {
      portfolio.buyAsset(bitcoin());
      portfolio.buyAsset(bitcoin());
      CryptoAsset? existingAsset = portfolio.getAsset(asset1.coin);
      expect(portfolio.assets.length, equals(1));
      expect(existingAsset?.quantity, equals(2));
      expect(portfolio.investment, equals(100000));
    });

    test('Current value is correctly calculated', () {
      portfolio.buyAsset(asset1);
      portfolio.buyAsset(asset2);
      expect(portfolio.currentValue, equals(54000));
    });

    test('Profit/Loss is correctly calculated', () {
      portfolio.buyAsset(asset1);
      portfolio.buyAsset(asset2);

      // Simulate the growth in value of both assets by creating new market objects with updated prices
      var updatedAsset1 = CryptoAsset(
        coin: Market.fromJson({
          'id': 'bitcoin',
          'symbol': 'btc',
          'name': 'Bitcoin',
          'current_price': 60000.0, // New price for Bitcoin
        }),
        quantity: asset1.quantity,
      );

      var updatedAsset2 = CryptoAsset(
        coin: Market.fromJson({
          'id': 'ethereum',
          'symbol': 'eth',
          'name': 'Ethereum',
          'current_price': 5000.0, // New price for Ethereum
        }),
        quantity: asset2.quantity,
      );

      // Update the portfolio with the new assets to reflect the price change
      portfolio.setAssets = [updatedAsset1, updatedAsset2];

      // (60000 + 5000) - (50000 + 4000)
      expect(portfolio.investment, equals(54000));
      expect(portfolio.profitLoss, equals(11000));
    });

    test('Selling an asset updates sales and reduces quantity', () {
      portfolio.buyAsset(asset1);
      // sellAsset expects the holding stored in the portfolio
      portfolio.sellAsset(portfolio.getAsset(asset1.coin)!, 0.5, 25000);
      CryptoAsset? existingAsset = portfolio.getAsset(asset1.coin);
      expect(existingAsset?.quantity, equals(0.5));
      expect(portfolio.sales, equals(25000));
    });

    test('Selling the whole holding removes the asset', () {
      portfolio.buyAsset(asset1);
      portfolio.sellAsset(portfolio.getAsset(asset1.coin)!, 1, 50000);
      expect(portfolio.getAsset(asset1.coin), isNull);
      expect(portfolio.assets, isEmpty);
      expect(portfolio.sales, equals(50000));
    });
  });

  group('Tests for convertCurrency():', () {
    test('Invested and sold amounts are converted and saved', () async {
      portfolio = Portfolio(assets: [], investment: 1000, sales: 200);
      await portfolio.convertCurrency(0.9);
      expect(portfolio.investment, closeTo(900, 1e-9));
      expect(portfolio.sales, closeTo(180, 1e-9));

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getDouble('investment'), closeTo(900, 1e-9));
      expect(prefs.getDouble('sales'), closeTo(180, 1e-9));
    });
  });
}
