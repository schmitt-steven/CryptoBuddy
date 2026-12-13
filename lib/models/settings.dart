import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Settings with ChangeNotifier {
  bool isDarkModeOn;
  String accentColor;
  String currency;
  String currencyUnit;

  Settings({
    this.isDarkModeOn = false,
    this.accentColor = 'Blue',
    this.currency = 'usd',
    this.currencyUnit = '\$',
  });

  void setDarkMode(bool value) {
    isDarkModeOn = value;
    notifyListeners();
  }

  void setAccentColor(String value) {
    accentColor = value;
    notifyListeners();
  }

  void setCurrency(String value) {
    currency = value;
    notifyListeners();
  }

  void setCurrencyUnit(String value) {
    currencyUnit = value;
    notifyListeners();
  }

  static Future<void> saveSettings(Settings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkModeOn', settings.isDarkModeOn);
    await prefs.setString('accentColor', settings.accentColor);
    await prefs.setString('currency', settings.currency);
    await prefs.setString('currencyUnit', settings.currencyUnit);
  }
}
