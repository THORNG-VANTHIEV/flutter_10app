import 'package:get/get.dart';

import '../services/device_location_service.dart';
import '../services/local_storage_service.dart';
import '../services/weather_api_service.dart';

class AppBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DeviceLocationService>(DeviceLocationService.new, fenix: true);
    Get.lazyPut<LocalStorageService>(LocalStorageService.new, fenix: true);
    Get.lazyPut<WeatherApiService>(WeatherApiService.new, fenix: true);
  }
}
