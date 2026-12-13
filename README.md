## CryptoBuddy

CryptoBuddy is a mobile app that tracks popular Crypto Currencies and allows you to build a portfolio without using real money, so you can simulate buying/selling, and check whether your decisions would generate a profit or loss.
It runs on Android and iOS.

<p>
  <img src="./img/coin_list_preview.png" alt="Coin list" width="200" />
  <img src="./img/detail_preview.png" alt="Coin detail" width="200" />
  <img src="./img/add_preview.png" alt="Add to portfolio" width="200" />
</p>

<p>
  <img src="./img/portfolio_preview.png" alt="Portfolio" width="200" />
  <img src="./img/settings_preview.png" alt="Settings" width="200" />
  <img src="./img/dark_mode_preview.png" alt="Dark mode" width="200" />
</p>

---

### Installation

- Install Flutter and Git
- Clone the repo: ```git clone ...```
- Fetch necessary dependencies inside the downloaded folder: ```flutter pub get```
- Run the app: ```flutter run -d os```, where ```os``` &isin; {android, ios}\
The UI is primarily designed for android. For android, use Android Studio and either connect a physical device or
set up an emulator.

---

### Features

- Listing of the top 250 crypto currencies
- Portfolio building
- Coin search, favorites, sorting options, data refreshing
- Detail page for each coin
- Price development charts
- Customizable UI (light/dark mode, accent colors)

---

### APIs

**CoinGecko**\
This app makes use of the free Demo(Beta) plan.<br>
No API key required.

Max Coins per API call: 200\
Max API calls per month: 10.000\
Max API calls per minute: 30\
Data freshness: 60 seconds

---

### Tests

To run all tests, run `flutter test [-r expanded]` from the root directory of your project.