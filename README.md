# 021 Trade

A Flutter paper-trading app for Indian equities. It uses a local mock market feed; there is no backend or real order execution.

## Run

```sh
flutter pub get
flutter run
```

The app supports Android, iOS, desktop, and web targets supported by Flutter. Watchlists, wallet balance, holdings, and order history are saved locally with `shared_preferences`.

## Features

- **Market:** continuously changing mock quotes for RELIANCE, TCS, INFY, HDFCBANK, ICICIBANK, SBIN, ITC, LT, BHARTIARTL, and AXISBANK. Tap a stock to open its ticket.
- **Watchlists:** create, rename, and delete lists; add/remove stocks and drag to reorder them.
- **Order ticket:** submit whole-share market buys and sells. Orders execute at the latest quote, validate wallet/holding limits, and update the portfolio.
- **Holdings:** live valuation and P&L, with sorting by P&L, symbol, or current value.
- **Orders:** persisted trade history with execution price and time.

The feed tick interval is configurable on `MarketDataService` (150 ms by default). Prices and trade calculations use integer paise to avoid floating-point rounding in money arithmetic.

## Project layout

```text
lib/
├── core/
│   ├── constants/
│   ├── services/
│   │   ├── market_data_service.dart
│   │   └── storage_service.dart
│   ├── theme/
│   ├── utils/
│   └── widgets/
├── data/
│   ├── models/
│   └── repositories/
├── features/
│   ├── holdings/
│   ├── market/
│   ├── orders/
│   ├── portfolio/
│   └── watchlist/
├── routing/
└── main.dart
```

`TradingRepository` coordinates the shared market-data service and persisted local state. Feature screens consume this repository rather than creating independent quote feeds.

## Verify

```sh
flutter analyze
flutter test
```
