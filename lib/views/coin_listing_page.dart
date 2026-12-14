import 'package:coingecko_api/data/market.dart';
import 'package:crypto_buddy/main.dart';
import 'package:crypto_buddy/widgets/sorting_bar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:line_icons/line_icons.dart';
import 'package:provider/provider.dart';

import '../controllers/coin_listing_controller.dart';
import '../models/settings.dart';
import '../utils/coingecko_api.dart';
import '../widgets/coin_list.dart';
import '../widgets/coingecko_chip.dart';
import '../widgets/popup_message.dart';
import 'coin_info_page.dart';

class CoinListingPage extends StatefulWidget {
  const CoinListingPage({super.key});

  @override
  State<CoinListingPage> createState() => _CoinListingPageState();
}

class _CoinListingPageState extends State<CoinListingPage>
    with SingleTickerProviderStateMixin {
  late CoinListingController controller;

  /// Spins the refresh button once after a successful refresh
  late final AnimationController refreshSpin = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  );

  @override
  void initState() {
    super.initState();
    initializeData();
  }

  @override
  void dispose() {
    refreshSpin.dispose();
    super.dispose();
  }

  void initializeData() {
    controller = CoinListingController(
        apiService: Provider.of<CoingeckoApiService>(context, listen: false),
        currency: Provider.of<Settings>(context, listen: false).currency);
    publishCoinData();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Re-fetch the coin data when the currency is changed in the settings
    final String currency = Provider.of<Settings>(context).currency;
    if (currency != controller.currency) {
      controller.changeCurrency(currency);
      publishCoinData();
    }
  }

  /// Shares the controller's current coin data with the rest of the app
  /// (e.g. the portfolio), once it has loaded.
  Future<void> publishCoinData() async {
    final Future<List<Market>> request = controller.coinData;
    try {
      List<Market> coinData = await request;
      // Skip if a newer request (e.g. another currency change) was started
      if (mounted && identical(request, controller.coinData)) {
        Provider.of<CoinDataProvider>(context, listen: false).coinData =
            coinData;
      }
    } catch (_) {}
  }

  void navigateToCoinInfoPage(Market coin) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CoinInfoPage(coin: coin),
      ),
    ).then((_) {
      setState(() {
        controller.invalidateFavoredCoins();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: Container(
          decoration: BoxDecoration(
              gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              theme.highlightColor.withValues(alpha: .25),
              theme.highlightColor.withValues(alpha: .001),
            ],
          )),
          child: AppBar(
            backgroundColor: Colors.white.withValues(alpha: 0.001),
            surfaceTintColor: Colors.transparent,
            titleSpacing: 0,
            title: Padding(
              padding: const EdgeInsets.only(top: 1.0, left: 16, right: 6),
              child: Row(
                children: [
                  Flexible(
                    child: SizedBox(
                      height: 33,
                      child: TextField(
                        onChanged: (text) {
                          setState(() {
                            controller.searchQuery = text;
                          });
                        },
                        style: TextStyle(color: theme.primaryColor),
                        cursorColor: theme.highlightColor,
                        cursorRadius: const Radius.circular(20),
                        cursorHeight: 22,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: theme.cardColor.withValues(alpha: .6),
                          contentPadding:
                              const EdgeInsets.only(bottom: 11.5, left: 0),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: BorderSide(
                                color:
                                    theme.primaryColor), // Default Border Color
                          ),
                          focusedBorder: OutlineInputBorder(
                            // Border Color when TextField is focused
                            borderRadius: BorderRadius.circular(15),
                            borderSide: BorderSide(color: theme.highlightColor),
                          ),
                          disabledBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                  color: theme.highlightColor
                                      .withValues(alpha: .5))),
                          enabledBorder: OutlineInputBorder(
                            // Border Color when TextField is enabled but not focused
                            borderRadius: BorderRadius.circular(15),
                            borderSide: BorderSide(
                                color:
                                    theme.highlightColor.withValues(alpha: .5)),
                          ),
                          prefixIcon: Icon(
                            LineIcons.search,
                            color: theme.primaryColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(top: 3.5),
                child: IconButton(
                  visualDensity: const VisualDensity(horizontal: -4),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  color: controller.isSortingBarVisible
                      ? theme.highlightColor
                      : theme.primaryColor,
                  icon: const Icon(
                    LineIcons.sort,
                  ),
                  onPressed: () {
                    setState(() {
                      controller.isSortingBarVisible =
                          !controller.isSortingBarVisible;
                    });
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 3.5),
                child: IconButton(
                  visualDensity: const VisualDensity(horizontal: -4),
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  icon: Icon(
                    controller.showFavoredCoins
                        ? LineIcons.starAlt
                        : LineIcons.star,
                    color: controller.showFavoredCoins
                        ? theme.highlightColor
                        : theme.primaryColor,
                  ),
                  onPressed: () {
                    setState(() {
                      controller.showFavoredCoins =
                          !controller.showFavoredCoins;
                    });
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 3.5, right: 15),
                child: IconButton(
                  visualDensity: const VisualDensity(horizontal: -4),
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  icon: AnimatedBuilder(
                    animation: refreshSpin,
                    builder: (context, child) => RotationTransition(
                      turns: CurvedAnimation(
                          parent: refreshSpin, curve: Curves.easeInOut),
                      child: Icon(
                        LineIcons.syncIcon,
                        color: refreshSpin.isAnimating
                            ? theme.highlightColor
                            : theme.primaryColor,
                      ),
                    ),
                  ),
                  onPressed: () async {
                    bool reloaded = false;
                    if (mounted) {
                      reloaded = await controller.reloadData();
                      if (reloaded) {
                        refreshSpin.forward(from: 0);
                        setState(() {
                          controller.lastClickedSortingButton = null;
                        });
                        await publishCoinData();
                      }
                    }
                    if (!reloaded && context.mounted) {
                      showDialog(
                        builder: (BuildContext context) {
                          return PopupMessage(
                            message:
                                'Data is only refreshed every 60 seconds.\n'
                                'Try again in ${controller.refreshWaitTime} seconds.',
                          );
                        },
                        context: context,
                      );
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      body: Column(
        children: [
          if (controller.isSortingBarVisible)
            SortingBar(
              controller: controller,
              onChange: () {
                setState(() {});
              },
            ),
          Expanded(
            child: FutureBuilder(
              future: controller.showFavoredCoins
                  ? controller.favoredCoins
                  : controller.coinData,
              builder: (BuildContext context, AsyncSnapshot snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting &&
                    !snapshot.hasData) {
                  return const Center(
                    child: SizedBox(
                        height: 100,
                        width: 100,
                        child: Image(image: AssetImage("img/new_logo.png"))),
                  );
                } else if (snapshot.hasError) {
                  return Center(
                    child: Text(
                        'Yikes, something went wrong:\n ${snapshot.error}'),
                  );
                } else {
                  return Stack(
                    children: [
                      CoinList(
                        coinData: snapshot.data,
                        priceChangeInterval: controller.priceChangeInterval,
                        controller: controller,
                        onCoinTap: navigateToCoinInfoPage,
                      ),
                      const Positioned(
                          left: 12, bottom: 8, child: CoinGeckoChip()),
                    ],
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
