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
- Clone the repo: ```git clone https://github.com/schmitt-steven/CryptoBuddy.git```
- Go to the project folder: ```cd CryptoBuddy```
- Fetch dependencies: ```flutter pub get```
- To run the app, you can use: ```flutter run -d os```, where ```os``` &isin; {android, ios}

---

### Features

- Listing of the top 250 crypto currencies
- Portfolio building
- Coin search, favorites, sorting options, data refreshing
- Detail page for each coin
- Price development charts
- Currency selection
- Customizable UI (light/dark mode, accent colors)

---

### APIs

**CoinGecko**\
This app makes use of the free Demo(Beta) plan.<br>
No API key required.

Max Coins per API call: 250\
Max API calls per month: 10.000\
Max API calls per minute: 30\
Data freshness: 60 seconds

---

### Tests

To run all tests, run `flutter test [-r expanded]` from the root directory of your project.