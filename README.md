
# Product Explorer

A Flutter app for browsing products and viewing their details using the [DummyJSON Products API](https://dummyjson.com/products).

The app includes loading, empty, and error states, retry support, and local caching for offline access to previously fetched data.

## Features

- Browse products with an image, title, price, category, and rating.
- View product details, including the image gallery, description, pricing, discount, brand, stock, and other available information.
- Retry after a failed request.
- Use cached product data when the API is unavailable.
- Display loading, empty, and error states.

## Technologies Used

- Flutter and Dart
- Provider for state management
- Dio for API requests
- Hive for local data caching
- DummyJSON Products API

## Requirements

- Flutter and Dart versions compatible with the constraints in `pubspec.yaml`.
- Android or iOS device/emulator (or another Flutter-supported target).
- Internet access for the initial API request.

## Setup and Run

From the project directory, execute:

```bash
flutter pub get
flutter run
```

## Running Tests

To execute all automated tests:

```bash
flutter test
```

To execute a specific test file:

```bash
flutter test test/product_provider_test.dart
```

## Architecture Overview

The application follows a layered architecture with Provider for state management.

### Project Structure

```text
lib/
├── main.dart
├── model/
│   ├── product_listing_model.dart
│   └── product_details_model.dart
├── provider/
│   └── product_provider.dart
├── services/
│   ├── api_services.dart
│   ├── product_service.dart
│   └── product_cache_service.dart
├── screens/
│   ├── product_list_screen.dart
│   └── product_details_screen.dart
└── widgets/
    ├── error_state.dart
    └── offline_banner.dart

test/
└── product_provider_test.dart
```

### Data Flow

1. The UI requests product data through `ProductProvider`.
2. `ProductProvider` calls `ProductService` to fetch data.
3. `ProductService` uses `ApiService` and Dio to communicate with the DummyJSON API.
4. Successful API responses are parsed into model classes and saved using `ProductCacheService`.
5. If the API request fails, the provider attempts to retrieve previously cached data from Hive.
6. The UI listens to Provider changes and displays the appropriate loading, success, empty, or error state.

### State Management

Provider with `ChangeNotifier` is used to manage application state and notify the UI when product data or loading/error states change.

### Offline Support

Hive stores previously fetched product listing and product details data locally. When the API is unavailable, the application attempts to display the saved data.

## API Reference

Products API: https://dummyjson.com/products

Product Details API: https://dummyjson.com/products/{id}
