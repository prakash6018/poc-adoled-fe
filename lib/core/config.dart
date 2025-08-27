// Centralized app configuration

// Overridable via: --dart-define=BACKEND_URL=...
const String baseUrl = String.fromEnvironment(
  'BACKEND_URL',
  defaultValue: 'http://localhost:1337',
);

/// API paths
class ApiPaths {
  static const String registerDevice = '/api/devices/actions/register';
  static const String mediasByLocation = '/api/medias/actions/by-location';
}


/// Default location used for device registration and location-based queries
/// Override via --dart-define=DEFAULT_COUNTRY=.. and DEFAULT_CITY=..
const String defaultCountry = String.fromEnvironment(
  'DEFAULT_COUNTRY',
  defaultValue: 'IN',
);

const String defaultCity = String.fromEnvironment(
  'DEFAULT_CITY',
  defaultValue: 'Shimla',
);


