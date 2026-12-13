import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

// CoinGecko Attribution for the  coin list page.
class CoinGeckoChip extends StatelessWidget {
  const CoinGeckoChip({super.key});

  static final Uri _url = Uri.parse(
      'https://www.coingecko.com/?utm_source=cryptobuddy&utm_medium=referral');

  /// Opens coingecko.com in the browser.
  static void openWebsite() =>
      launchUrl(_url, mode: LaunchMode.externalApplication);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final radius = BorderRadius.circular(20);
    return GestureDetector(
      onTap: openWebsite,
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
            decoration: BoxDecoration(
              color: theme.cardColor.withValues(alpha: .7),
              borderRadius: radius,
            ),
            child: Text.rich(
              TextSpan(
                style: TextStyle(
                    fontSize: 11,
                    color: theme.primaryColor.withValues(alpha: .7)),
                children: [
                  const TextSpan(text: 'Powered by '),
                  TextSpan(
                    text: 'CoinGecko',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, color: theme.primaryColor),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
