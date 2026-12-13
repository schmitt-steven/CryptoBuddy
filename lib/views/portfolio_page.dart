import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/portfolio.dart';
import '../models/settings.dart';
import '../utils/format_number.dart';
import '../widgets/gradient_app_bar.dart';
import '../widgets/portfolio_coin_info.dart';
import 'coin_info_page.dart';

class PortfolioPage extends StatefulWidget {
  const PortfolioPage({super.key});

  @override
  State<PortfolioPage> createState() => _PortfolioPageState();
}

class _PortfolioPageState extends State<PortfolioPage> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final portfolio = Provider.of<Portfolio>(context);
    final String currencyUnit = Provider.of<Settings>(context).currencyUnit;
    double availableHeight = MediaQuery.of(context).size.height * 0.35;
    double buttonHeight = (availableHeight - (8 * 2)) / 4;
    double buttonWidth = MediaQuery.of(context).size.width / 3;

    return Scaffold(
      appBar: const PreferredSize(
        preferredSize: Size.fromHeight(kToolbarHeight),
        child: GradientAppBar(
          header: 'Portfolio',
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.3,
              child: Padding(
                padding: const EdgeInsets.only(
                    left: 12, right: 12, top: 24, bottom: 12),
                child: GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  childAspectRatio: buttonWidth / buttonHeight,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  children: <Widget>[
                    _buildInfoBox(
                        'Current Balance',
                        '$currencyUnit${Formatter.formatCurrency(portfolio.currentValue)}',
                        Alignment.topLeft,
                        Alignment.bottomRight),
                    _buildInfoBox(
                        'Investment',
                        '$currencyUnit${Formatter.formatCurrency(portfolio.investment)}',
                        Alignment.topRight,
                        Alignment.bottomLeft),
                    _buildInfoBox(
                        'Sales',
                        '$currencyUnit${Formatter.formatCurrency(portfolio.sales)}',
                        Alignment.bottomLeft,
                        Alignment.topRight),
                    _buildInfoBox(
                        'Profit / Loss',
                        '$currencyUnit${Formatter.formatCurrency(portfolio.profitLoss)}',
                        Alignment.bottomRight,
                        Alignment.topLeft),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 29.0, bottom: 6),
              child: Text(
                'Your Assets',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: theme.primaryColor),
              ),
            ),
            if (portfolio.assets.isEmpty)
              Padding(
                padding: const EdgeInsets.only(left: 29.0, right: 20, top: 4),
                child: Text(
                  'Nothing to show, you do not have any assets yet.\n\n'
                  'CryptoBuddy allows you to build a portfolio without using real money, so you can simulate buying/selling, and check whether your decisions would generate a profit or loss.',
                  style: TextStyle(color: theme.hintColor),
                ),
              ),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: portfolio.assets.length,
              itemBuilder: (context, index) {
                final asset = portfolio.assets[index];
                return PortfolioCoinInfo(
                  asset: asset,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CoinInfoPage(
                          coin: asset.coin,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoBox(String title, String value, Alignment startAlignment,
      Alignment endAlignment) {
    ThemeData theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
          color: theme.cardColor,
          border:
              Border.all(color: theme.highlightColor.withValues(alpha: .42)),
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(colors: [
            theme.highlightColor.withValues(alpha: .1),
            Colors.transparent,
          ], begin: startAlignment, end: endAlignment)),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: theme.primaryColor),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 5),
            Text(
              value,
              style: TextStyle(fontSize: 14, color: theme.primaryColor),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
