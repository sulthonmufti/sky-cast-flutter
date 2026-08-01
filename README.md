# SkyCast

A minimalist, dynamic weather application built with Flutter. SkyCast automatically detects the user's location and displays real-time weather conditions alongside a multi-day forecast, all wrapped in an adaptive UI that responds visually to current weather and time of day.

---

## Overview

SkyCast is designed around a single core principle: open the app, see the weather, done — in under 3 seconds. Unlike typical weather apps cluttered with advertisements or excessive menus, SkyCast prioritizes clarity, speed, and a living interface where colors, gradients, and visual cues shift in response to actual weather conditions (clear sky, overcast, rain) and the current time (day vs. night).

This project also serves as a structured learning exercise and portfolio piece covering Flutter architecture, state management, API integration, and secure environment configuration.

---

## Features

### Core (MVP)

| Feature | Description |
|---|---|
| Automatic Location Detection | Requests location permission, retrieves GPS coordinates, and resolves them to a city name via the OpenWeatherMap Geocoding API |
| Current Weather | Displays temperature, "feels like", weather description, humidity, and wind speed |
| 3-5 Day Forecast | Horizontal scrollable list showing daily icon, min/max temperature, and description |
| Manual City Search | Full-text search with graceful handling of invalid city names |
| Adaptive UI | Background gradient transitions smoothly based on weather condition and time of day using `AnimatedContainer` |
| Loading and Error States | Three distinct states on all data-driven screens: loading, success, and error — no blank screens |

### Additional (Implemented)

- Search history and previously visited cities via `shared_preferences`
- Lottie-based weather animations for an enhanced visual experience

---

## Tech Stack

| Category | Package / Tool | Notes |
|---|---|---|
| Framework | Flutter (stable channel) | Cross-platform; primary target is Android and iOS |
| Language | Dart | |
| State Management | `provider` ^6.1.5 | ChangeNotifier pattern |
| HTTP Client | `http` ^1.6.0 | All API calls, including reverse geocoding |
| Location | `geolocator` ^14.0.3 | GPS coordinates; also works on web via browser Geolocation API |
| Geocoding | OpenWeatherMap `/geo/1.0/reverse` | Coordinate-to-city-name via HTTP; chosen for full web platform compatibility |
| Date Formatting | `intl` ^0.20.3 | Localized date and time formatting |
| Typography | `google_fonts` ^8.2.0 | Modern font family across all screens |
| Environment Config | `flutter_dotenv` ^6.0.1 | Keeps API keys out of source control |
| Animations | `lottie` ^3.5.1 | Weather condition animations |
| Local Storage | `shared_preferences` ^2.5.5 | City search history |

> **Security note:** The API key is loaded exclusively from a `.env` file that is excluded from version control via `.gitignore`. It is never hardcoded in any `.dart` source file.

---

## Project Structure

```
lib/
├── main.dart
├── core/
│   ├── constants/          # API base URL, environment variable loader, theme colors
│   ├── theme/              # Adaptive UI logic: maps weather conditions to gradient schemes
│   └── utils/              # Date formatting helpers, icon code conversion
├── models/
│   ├── weather_model.dart      # Current weather data model
│   └── forecast_model.dart     # Daily forecast data model
├── services/
│   ├── weather_service.dart    # Fetches current weather and forecast from OpenWeatherMap
│   └── location_service.dart   # Handles GPS via geolocator; reverse geocoding via HTTP
├── providers/
│   └── weather_provider.dart   # ChangeNotifier managing app-wide weather state
├── screens/
│   ├── home_screen.dart
│   └── search_screen.dart
└── widgets/
    (weather cards, forecast list, loading indicator, error view)
```

---

## API Reference

All data is sourced from the [OpenWeatherMap API](https://openweathermap.org/api).

| Use Case | Endpoint |
|---|---|
| Current weather by coordinates | `/data/2.5/weather?lat={lat}&lon={lon}&appid={key}&units=metric` |
| Current weather by city name | `/data/2.5/weather?q={city}&appid={key}&units=metric` |
| 5-day / 3-hour forecast | `/data/2.5/forecast?lat={lat}&lon={lon}&appid={key}&units=metric` |
| Reverse geocoding | `/geo/1.0/reverse?lat={lat}&lon={lon}&limit=1&appid={key}` |

The forecast endpoint returns data in 3-hour intervals over 5 days. The app groups this data by day, selecting one representative entry per day (closest to noon) for display.

---

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (stable channel)
- Dart SDK ^3.12.2
- An API key from [OpenWeatherMap](https://openweathermap.org/appid) (free tier is sufficient)

### Installation

1. **Clone the repository**

   ```bash
   git clone <repository-url>
   cd sky_cast
   ```

2. **Install dependencies**

   ```bash
   flutter pub get
   ```

3. **Configure environment variables**

   Copy the example file and fill in your credentials:

   ```bash
   cp .env.example .env
   ```

   Then edit `.env`:

   ```env
   WEATHER_API_KEY=your_openweathermap_api_key_here
   WEATHER_BASE_URL=https://api.openweathermap.org/data/2.5
   ```

   > Do not commit the `.env` file. It is already listed in `.gitignore`.

4. **Run the application**

   On a connected Android/iOS device:

   ```bash
   flutter run
   ```

   On the web (Chrome) — note that location permission requires `localhost` or HTTPS:

   ```bash
   flutter run -d chrome
   ```

---

## Adaptive UI Color Scheme

The background gradient changes dynamically based on weather condition and time of day:

| Condition | Time | Gradient |
|---|---|---|
| Clear | Day | Light blue to orange/yellow |
| Clear | Night | Deep navy to near-black |
| Cloudy | Day | Light grey to light blue |
| Rain / Overcast | Day or Night | Grey to dark blue |
| Storm / Extreme | Any | Deep purple to near-black |

Transitions between themes use `AnimatedContainer` for a smooth, non-jarring experience.

---

## Navigation Flow

```
App Start
   |
Check location permission
   |-- Granted --> Fetch weather by GPS --> Home Screen (success state)
   |-- Denied  --> Home Screen (empty state) --> Search Screen
                                                     |
                                          Fetch weather by city name
                                                     |
                                          Home Screen (success state)
```

---

## Non-Functional Requirements

| Aspect | Requirement |
|---|---|
| Performance | All API calls are non-blocking; loading states prevent UI freezes |
| Security | API key stored in `.env`, excluded from Git history |
| Offline Handling | HTTP exceptions are caught; a user-friendly error message is shown with a retry option |
| Compatibility | Android (default Flutter stable minimum SDK) and iOS (default deployment target) |
| Readability | All business logic is separated from UI widgets following a clean-ish layered architecture |

---

## Platform Notes

This project was developed and tested primarily using **Flutter Web (`flutter run -d chrome`)** without an emulator or physical device during initial phases. Implications:

- `geolocator` is compatible with web via the browser Geolocation API, but requires `localhost` or an HTTPS context.
- The `geocoding` package was intentionally not used because it does not support web. Reverse geocoding is performed entirely via HTTP calls to OpenWeatherMap's own `/geo/1.0/reverse` endpoint.
- For a production Android or iOS build, it is recommended to test on a physical device (USB debugging) to validate native location behavior.

---

## License

This project is intended for personal learning and portfolio use. No license is applied by default. Contact the author before redistributing.
