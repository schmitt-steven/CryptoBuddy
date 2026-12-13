import 'package:material_ui/material_ui.dart';
import 'package:crypto_buddy/models/settings.dart';
import '../widgets/currency_list.dart';
import '../widgets/gradient_app_bar.dart';

class SetCurrency extends StatefulWidget {
  const SetCurrency({super.key});

  @override
  State<SetCurrency> createState() => _SetCurrencyState();
}

class _SetCurrencyState extends State<SetCurrency> {
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(kToolbarHeight),
        child: GradientAppBar(
          header: 'Select Currency',
        ),
      ),
      body: CurrencyList(),
    );
  }
}
