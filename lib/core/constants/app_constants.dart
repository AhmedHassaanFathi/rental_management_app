class AppConstants {
  // Routes
  static const String routeDashboard = '/';
  static const String routeTenants = '/tenants';
  static const String routeTenantDetails = '/tenant-details';
  static const String routeMeters = '/meters';
  static const String routeReadings = '/readings';
  static const String routePrices = '/prices';
  static const String routeReports = '/reports';

  // Firebase Collections
  static const String collectionTenants = 'tenants';
  static const String collectionMeters = 'meters';
  static const String collectionMeterTenants = 'meterTenants';
  static const String collectionMeterReadings = 'meterReadings';
  static const String collectionUtilityPrices = 'utilityPrices';

  // Meter Types
  static const String meterTypeWater = 'water';
  static const String meterTypeElectricity = 'electricity';
  static const String meterTypeGas = 'gas';
}
