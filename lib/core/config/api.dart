class ApiEndpoints {
  ApiEndpoints._();

  static const fakeStoreBaseUrl = 'https://fakestoreapi.com';
  static const dummyJsonBaseUrl = 'https://dummyjson.com';
  static const geocodingBaseUrl =
      'https://geocoding-api.open-meteo.com';
  static const openMeteoBaseUrl = 'https://api.open-meteo.com';

  static const fakeStoreProducts = '$fakeStoreBaseUrl/products';

  static const dummyJsonProducts = '$dummyJsonBaseUrl/products';
  static const dummyJsonProductSearch =
      '$dummyJsonBaseUrl/products/search';
  static const dummyJsonUsers = '$dummyJsonBaseUrl/users';
  static const dummyJsonAuthLogin = '$dummyJsonBaseUrl/auth/login';
  static const dummyJsonAuthMe = '$dummyJsonBaseUrl/auth/me';
  static const dummyJsonAuthRefresh = '$dummyJsonBaseUrl/auth/refresh';

  static const geocodingSearch = '$geocodingBaseUrl/v1/search';
  static const openMeteoForecast = '$openMeteoBaseUrl/v1/forecast';

  static const dummyJsonHost = 'dummyjson.com';
  static const geocodingHost = 'geocoding-api.open-meteo.com';
  static const openMeteoHost = 'api.open-meteo.com';

  static Uri fakeStoreProductsUri() => Uri.parse(fakeStoreProducts);

  static Uri dummyJsonProductsUri({
    required int limit,
    required int skip,
  }) {
    return Uri.https(dummyJsonHost, '/products', {
      'limit': '$limit',
      'skip': '$skip',
    });
  }

  static Uri dummyJsonProductSearchUri(String query) {
    return Uri.https(
      dummyJsonHost,
      '/products/search',
      {'q': query},
    );
  }

  static Uri dummyJsonUsersUri({int limit = 100}) {
    return Uri.https(dummyJsonHost, '/users', {'limit': '$limit'});
  }

  static Uri dummyJsonAuthLoginUri() =>
      Uri.https(dummyJsonHost, '/auth/login');

  static Uri dummyJsonAuthMeUri() =>
      Uri.https(dummyJsonHost, '/auth/me');

  static Uri dummyJsonAuthRefreshUri() =>
      Uri.https(dummyJsonHost, '/auth/refresh');

  static Uri geocodingSearchUri({
    required String query,
    int count = 5,
  }) {
    return Uri.https(geocodingHost, '/v1/search', {
      'name': query,
      'count': '$count',
      'language': 'en',
      'format': 'json',
    });
  }

  static Uri openMeteoForecastUri({
    required double latitude,
    required double longitude,
  }) {
    return Uri.https(openMeteoHost, '/v1/forecast', {
      'latitude': '$latitude',
      'longitude': '$longitude',
      'current': 'temperature_2m,weather_code,is_day',
      'daily': 'weather_code,temperature_2m_max,temperature_2m_min',
      'forecast_days': '5',
      'temperature_unit': 'celsius',
      'timezone': 'auto',
    });
  }
}